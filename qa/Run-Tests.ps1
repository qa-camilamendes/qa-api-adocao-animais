#Requires -Version 5.1
[CmdletBinding()]
param(
    [switch]$Offline,
    [string]$MavenCommand,
    [string]$CacheDirectory,
    [ValidatePattern('^postgres:(17\.11-alpine|17-alpine)$')]
    [string]$PostgresImage = 'postgres:17.11-alpine',
    [ValidateRange(1, 300)][int]$ReadyTimeoutSeconds = 45
)

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
if (!$CacheDirectory) {
    $CacheDirectory = Join-Path ([Environment]::GetFolderPath('LocalApplicationData')) 'qa-adocao-animais/maven'
}
$CacheDirectory = [IO.Path]::GetFullPath($CacheDirectory)
$run = [guid]::NewGuid().ToString('N').Substring(0, 10)
$name = "qa-ado-auto-$run"
$db = "qa_ado_red_$run"
$tempRoot = (Resolve-Path -LiteralPath ([IO.Path]::GetTempPath())).Path.TrimEnd([char]92)
$temp = Join-Path $tempRoot $name
$docker = $null
$cid = $null
$exitCode = 1
$oldEnv = @{}
$pushed = $false
$created = $false
$environmentIsolated = $false

function Docker-Checked {
    $output = & $docker @args
    if ($LASTEXITCODE -ne 0) { throw "Docker falhou na operação $($args[0])." }
    return $output
}

function Assert-Owner {
    $identity = Docker-Checked inspect --format '{{.Id}}|{{.Name}}|{{.Image}}' $cid
    $labels = (Docker-Checked inspect --format '{{json .Config.Labels}}' $cid) | ConvertFrom-Json
    if ($identity -cne "$cid|/$name|$imageId" -or $labels.'qa.ado.run' -cne $run) { throw 'Identidade do container divergente.' }
}

try {
    $globalCache = Join-Path ([Environment]::GetFolderPath('UserProfile')) '.m2'
    foreach ($restricted in @($root, $globalCache)) {
        $prefix = $restricted.TrimEnd('\') + '\'
        if ($CacheDirectory.TrimEnd('\') -ieq $restricted.TrimEnd('\') -or
            $CacheDirectory.StartsWith($prefix, [StringComparison]::OrdinalIgnoreCase)) {
            throw 'O cache dedicado precisa ficar fora do projeto e do cache Maven global.'
        }
    }
    if ($env:DOCKER_HOST -or $env:DOCKER_CONTEXT) { throw 'Remova DOCKER_HOST e DOCKER_CONTEXT para usar o daemon local.' }
    $docker = (Get-Command docker -CommandType Application | Select-Object -First 1).Source
    $endpoint = Docker-Checked context inspect --format '{{.Endpoints.docker.Host}}'
    if ($endpoint -notmatch '^npipe:////\./pipe/(docker_engine|dockerDesktopLinuxEngine)$') {
        throw 'É necessário o daemon local do Docker Desktop em modo Linux.'
    }
    if ((Docker-Checked info --format '{{.OSType}}') -ne 'linux') { throw 'Daemon Docker Linux indisponível.' }

    if (!$MavenCommand) { $MavenCommand = Join-Path $root 'mvnw.cmd' }
    $maven = (Get-Command $MavenCommand -CommandType Application | Select-Object -First 1).Source
    $java = if ($env:JAVA_HOME) { Join-Path $env:JAVA_HOME 'bin/java.exe' } else { (Get-Command java -CommandType Application | Select-Object -First 1).Source }
    if (!(Test-Path -LiteralPath $java -PathType Leaf)) { throw 'Configure JAVA_HOME para um JDK 17 ou superior.' }
    if (!$env:JAVA_HOME) {
        $compiler = (Get-Command javac -CommandType Application | Select-Object -First 1).Source
        $jdk = Split-Path -Parent (Split-Path -Parent $compiler)
        if (!(Test-Path -LiteralPath (Join-Path $jdk 'bin/javac.exe'))) { throw 'Configure JAVA_HOME para um JDK 17 ou superior.' }
    } else {
        $jdk = $env:JAVA_HOME
    }
    if (!(Test-Path -LiteralPath (Join-Path $jdk 'bin/javac.exe'))) { throw 'JAVA_HOME precisa apontar para um JDK.' }

    $wanted = '^(SPRING_|SERVER_|PG|JDBC_|DB_|ADO_QA_|MAVEN_|MVNW_)|^(JAVA_HOME|JAVA_TOOL_OPTIONS|JDK_JAVA_OPTIONS|_JAVA_OPTIONS|POSTGRES_PASSWORD)$'
    Get-ChildItem Env: | Where-Object Name -Match $wanted | ForEach-Object {
        $oldEnv[$_.Name] = $_.Value
        Remove-Item -LiteralPath "Env:$($_.Name)"
    }
    $environmentIsolated = $true
    $env:JAVA_HOME = $jdk
    $env:MAVEN_SKIP_RC = 'true'
    $env:MAVEN_USER_HOME = $CacheDirectory
    $javaVersion = & (Join-Path $jdk 'bin/javac.exe') -version
    if ($LASTEXITCODE -or $javaVersion -notmatch '^javac (1[7-9]|[2-9][0-9])(?:[.\s]|$)') { throw 'É necessário JDK 17 ou superior.' }

    New-Item -ItemType Directory -Path $temp | Out-Null
    $created = $true
    $source = New-Item -ItemType Directory -Path (Join-Path $temp 'source')
    Copy-Item -LiteralPath @("$root/pom.xml", "$root/src", "$root/mvnw.cmd") -Destination $source.FullName -Recurse
    New-Item -ItemType Directory -Path "$source/.mvn/wrapper" -Force | Out-Null
    Copy-Item -LiteralPath "$root/.mvn/wrapper/maven-wrapper.properties" -Destination "$source/.mvn/wrapper"
    if ($maven -eq (Join-Path $root 'mvnw.cmd')) { $maven = Join-Path $source.FullName 'mvnw.cmd' }
    $settings = Join-Path $temp 'settings.xml'
    @'
<settings xmlns="http://maven.apache.org/SETTINGS/1.0.0">
  <mirrors>
    <mirror>
      <id>central</id>
      <mirrorOf>*</mirrorOf>
      <url>https://repo.maven.apache.org/maven2</url>
    </mirror>
  </mirrors>
</settings>
'@ | Set-Content -LiteralPath $settings -Encoding ASCII

    $probe = & $docker image inspect --format '{{.Id}}' $PostgresImage 2>$null
    if ($LASTEXITCODE -ne 0) {
        if ($Offline) { throw 'Imagem PostgreSQL ausente no modo offline.' }
        Docker-Checked pull $PostgresImage | Out-Null
        $probe = Docker-Checked image inspect --format '{{.Id}}' $PostgresImage
    }
    $imageId = $probe
    if ($imageId -notmatch '^sha256:[a-f0-9]{64}$') { throw 'Imagem PostgreSQL inválida.' }
    $secret = [guid]::NewGuid().ToString('N') + [guid]::NewGuid().ToString('N')
    $env:POSTGRES_PASSWORD = $secret
    $cid = Docker-Checked run --pull=never -d --name $name --label "qa.ado.run=$run" --tmpfs /var/lib/postgresql/data --publish 127.0.0.1::5432 -e "POSTGRES_DB=$db" -e "POSTGRES_USER=$db" -e POSTGRES_PASSWORD $imageId
    Remove-Item Env:POSTGRES_PASSWORD
    if ($cid -notmatch '^[a-f0-9]{64}$') { throw 'ID de container inválido.' }
    Assert-Owner
    $binding = Docker-Checked port $cid 5432/tcp
    $mounts = (Docker-Checked inspect --format '{{json .Mounts}}' $cid) | ConvertFrom-Json
    $tmpfs = Docker-Checked inspect --format '{{json .HostConfig.Tmpfs}}' $cid
    $loopback = [regex]::Match($binding, '^127\.0\.0\.1:([1-9][0-9]{0,4})$')
    if (!$loopback.Success -or $tmpfs -notmatch '/var/lib/postgresql/data' -or ($mounts | Where-Object Type -In 'bind','volume')) {
        throw 'Binding ou armazenamento divergente.'
    }
    $port = [int]$loopback.Groups[1].Value
    $deadline = [Diagnostics.Stopwatch]::StartNew()
    do {
        & $docker exec $cid pg_isready -q -t 1 -h 127.0.0.1 -U $db -d $db | Out-Null
        $ready = $LASTEXITCODE -eq 0
        if (!$ready) { Start-Sleep -Milliseconds 250 }
    } while (!$ready -and $deadline.Elapsed.TotalSeconds -lt $ReadyTimeoutSeconds)
    if (!$ready) { throw 'Timeout de disponibilidade do PostgreSQL.' }

    $query = "select current_database(),current_user,current_schema(),current_setting('server_version_num'),current_setting('server_encoding');"
    $psql = 'PGPASSWORD=$POSTGRES_PASSWORD exec psql -X -At -v ON_ERROR_STOP=1 -h 127.0.0.1 -U $POSTGRES_USER -d $POSTGRES_DB'
    $proof = $query | & $docker exec -i $cid sh -c $psql
    if ($LASTEXITCODE) { throw 'Falha na autenticação TCP sintética.' }
    if ($proof -cne "$db|$db|public|170011|UTF8") { throw 'Identidade SQL divergente.' }
    "comment on database $db is '$run';" | & $docker exec -i $cid sh -c $psql | Out-Null
    if ($LASTEXITCODE) { throw 'Falha ao registrar a identidade SQL.' }
    Assert-Owner

    $config = Join-Path $temp 'qa-only.properties'
    @('spring.profiles.active=qa', 'spring.jpa.hibernate.ddl-auto=create-drop', 'spring.sql.init.mode=never',
      'server.address=127.0.0.1', 'server.port=0', 'logging.level.org.hibernate.orm.jdbc.error=WARN') |
        Set-Content -LiteralPath $config -Encoding ASCII
    $env:ADO_QA_RUN = $run
    $env:SPRING_CONFIG_LOCATION = ([uri]$config).AbsoluteUri
    $env:SPRING_DATASOURCE_URL = "jdbc:postgresql://127.0.0.1:$port/$db"
    $env:SPRING_DATASOURCE_USERNAME = $db
    $env:SPRING_DATASOURCE_PASSWORD = $secret
    $env:SPRING_PROFILES_ACTIVE = 'qa'
    Write-Host "QA $run | PostgreSQL 17.11 UTF8/public | $binding | $imageId | $javaVersion"

    $flags = @('-B', '-ntp', '-s', $settings, '-gs', $settings, "-Dmaven.repo.local=$CacheDirectory/repository")
    if ($Offline) {
        if (!(Test-Path -LiteralPath "$CacheDirectory/repository" -PathType Container)) { throw 'Cache dedicado ausente no modo offline.' }
        if ($maven -eq (Join-Path $source.FullName 'mvnw.cmd')) {
            throw 'No modo offline, informe -MavenCommand com Maven já instalado. O Wrapper pode baixar sua distribuição.'
        }
        $flags = @('-o') + $flags
    }
    Push-Location $source.FullName
    $pushed = $true
    $log = Join-Path $temp 'maven.log'
    $ErrorActionPreference = 'Continue'
    & $maven @flags test *> $log
    $exitCode = $LASTEXITCODE
    $ErrorActionPreference = 'Stop'
    $reports = @(Get-ChildItem target/surefire-reports -Filter 'TEST-*.xml' -ErrorAction SilentlyContinue |
        ForEach-Object { ([xml](Get-Content -LiteralPath $_.FullName -Raw)).testsuite })
    foreach ($report in $reports) {
        $class = ($report.name -split '\.')[-1]
        Write-Host "$class | total=$($report.tests) falhas=$($report.failures) erros=$($report.errors) ignorados=$($report.skipped)"
    }
    $time = Select-String -LiteralPath $log -Pattern 'Total time:\s+([0-9.:]+ (s|min))' | Select-Object -Last 1
    if ($time) { Write-Host "Duração Maven: $($time.Matches[0].Groups[1].Value)" }
    $integrity = @(Select-String -LiteralPath $log -Pattern '^ADO-RED variante=\S+ .* HTTP=200 esperados=(\[[^]]*\]) observados=\1 integridade=true$').Count
    $sqlErrors = @(Select-String -LiteralPath $log -Pattern '\b42883\b').Count
    Write-Host "Filtros com HTTP, IDs e integridade confirmados: $integrity | SQLSTATE 42883: $sqlErrors"
    if ($exitCode -eq 0 -and ($reports.Count -eq 0 -or !($reports | Where-Object { [int]$_.tests -gt [int]$_.skipped }))) {
        throw 'Maven terminou sem executar testes.'
    }
    $reportDir = Join-Path $CacheDirectory 'reports'
    New-Item -ItemType Directory -Path $reportDir -Force | Out-Null
    $summary = [ordered]@{
        run = $run; image = $imageId; postgresql = '17.11'; binding = $binding; java = $javaVersion
        mavenExit = $exitCode; filtersVerified = $integrity; sqlstate42883 = $sqlErrors
        suites = @($reports | ForEach-Object {
            [ordered]@{ class = ($_.name -split '\.')[-1]; tests = [int]$_.tests
                        failures = [int]$_.failures; errors = [int]$_.errors; skipped = [int]$_.skipped }
        })
    }
    $summary | ConvertTo-Json -Depth 4 | Set-Content -LiteralPath (Join-Path $reportDir "$name.json") -Encoding UTF8
    Write-Host "Relatório sanitizado: reports/$name.json no cache dedicado."
    if ($exitCode -ne 0) {
        $guardReasons = @(Select-String -LiteralPath $log -Pattern 'ADO-QA-GUARD: ambiente de teste rejeitado \(([a-z /]+)\)' |
            ForEach-Object { $_.Matches[0].Groups[1].Value } | Sort-Object -Unique)
        if ($guardReasons.Count) { Write-Host "Validação Spring rejeitada: $($guardReasons -join ', ')." }
        elseif (Select-String -LiteralPath $log -Pattern 'APPLICATION FAILED TO START' -Quiet) {
            Write-Host 'O contexto Spring falhou. Consulte os resultados por suíte.'
        }
    }
    Write-Host "Maven exit $exitCode"
} catch {
    if ($exitCode -eq 0) { $exitCode = 1 }
    [Console]::Error.WriteLine("ADO-QA: " + $_.Exception.Message)
} finally {
    if ($pushed) { Pop-Location }
    $cleanupFailed = $false
    if ($cid -match '^[a-f0-9]{64}$') {
        try {
            Assert-Owner
            Docker-Checked rm -f $cid | Out-Null
            if (Docker-Checked ps -a --filter "id=$cid" --format '{{.ID}}') { throw 'Container remanescente.' }
            Write-Host "Container $name removido."
        } catch {
            $cleanupFailed = $true
            [Console]::Error.WriteLine("Limpeza Docker pendente para $name. Confira o rótulo qa.ado.run=$run antes de remover.")
        }
    }
    if ($created) {
        try {
            $resolved = Get-Item -LiteralPath $temp
            if ($resolved.Parent.FullName -ne $tempRoot -or $resolved.Name -ne $name -or
                ($resolved.Attributes -band [IO.FileAttributes]::ReparsePoint) -or
                (Get-ChildItem -LiteralPath $temp -Recurse -Force -Attributes ReparsePoint | Select-Object -First 1)) {
                throw 'Identidade temporária divergente.'
            }
            Remove-Item -LiteralPath $temp -Recurse -Force
            Write-Host "Cópia e logs temporários de $name removidos."
        } catch {
            $cleanupFailed = $true
            [Console]::Error.WriteLine("Limpeza de arquivos pendente para $name na pasta temporária.")
        }
    }
    if ($environmentIsolated) {
        Get-ChildItem Env: | Where-Object Name -Match $wanted | ForEach-Object { Remove-Item -LiteralPath "Env:$($_.Name)" }
        foreach ($key in $oldEnv.Keys) { Set-Item -LiteralPath "Env:$key" -Value $oldEnv[$key] }
    }
    if ($cleanupFailed -and $exitCode -eq 0) { $exitCode = 1 }
}
exit $exitCode
