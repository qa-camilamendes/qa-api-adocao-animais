# Executar a suíte automatizada

## Pré-requisitos

Windows PowerShell 5.1, Docker Desktop em modo Linux usando o daemon local e JDK 17 ou superior. Configure JAVA_HOME para um JDK ou disponibilize Java e javac no PATH. Validação com JDK 21.0.11, PostgreSQL 17.11 e Maven 3.9.11 ou Wrapper 3.9.16. Plataformas fora de Windows ainda não foram validadas.

## Comando

Da raiz do projeto:

    powershell.exe -NoProfile -File .\qa\Run-Tests.ps1

De outro diretório, forneça o caminho do script. O roteiro encontra a raiz sem depender do diretório atual. A primeira execução precisa do Maven Central para distribuição e dependências ausentes. Docker baixa a imagem se necessário. A imagem padrão é postgres:17.11-alpine. É possível fornecer -PostgresImage postgres:17-alpine; o roteiro continua exigindo servidor 17.11.

Para modo offline, use Maven instalado e confiável, imagem local e cache previamente preenchido. O Wrapper é evitado nesse modo para impedir download implícito da distribuição.

    powershell.exe -NoProfile -File .\qa\Run-Tests.ps1 -Offline -MavenCommand mvn

O cache padrão fica em LocalApplicationData/qa-adocao-animais/maven. Use -CacheDirectory para um cache dedicado fora do projeto e de .m2. Rode primeiro sem -Offline para preencher repository. O Wrapper usa wrapper no cache dedicado. O diretório reports guarda JSONs sanitizados. -MavenCommand também aceita caminho de um Maven confiável.

## Isolamento e resultado

Cada execução cria banco sintético em tmpfs, credenciais temporárias e porta loopback dinâmica. Sobrescritas herdadas não são reutilizadas. O guardião no classpath de teste impede contextos sem comprovação do ambiente antes da inicialização do datasource. Use o roteiro para provisionar o ambiente, inclusive em uma tarefa externa da IDE. Maven, Wrapper e IDE diretamente não fazem o provisionamento.

Resultado esperado: 17/17, sendo contextLoads 1/1 e filtros 16/16. Exit 0 indica sucesso. Uma falha Maven conserva seu código. Pré-condição ou falha de limpeza após Maven bem-sucedido retorna 1. A saída resume os números e o código Maven. Os XMLs brutos e logs temporários são descartados; o JSON em reports preserva as contagens por suíte.

## Solução de problemas

- Docker indisponível: inicie o daemon Linux local, selecione seu contexto e remova DOCKER_HOST e DOCKER_CONTEXT da sessão usada pelo roteiro.
- JDK ausente: valide JAVA_HOME e javac -version. O Java alvo do projeto é 17.
- Cache incompleto ou imagem ausente: execute uma vez com rede autorizada; para repetir em modo offline, use o mesmo cache dedicado e imagem local. Timeout de prontidão pode ser ajustado com -ReadyTimeoutSeconds.
- Se houver encerramento forçado, use docker ps -a --filter "label=qa.ado.run=<sessão>" e confira ID, nome e rótulo antes de docker rm -f <ID>. Remova só a pasta qa-ado-auto-<sessão> da pasta temporária do sistema após verificar o caminho. Preserve o cache e os relatórios.

[Validação e limites](../evidence/AUTO-ADO-001/RELATORIO-AUTO.md).


As 16 variantes são descobertas em AnimalFiltrosIntegrationTest. O Surefire carrega o Mockito a partir do cache Maven dedicado. A orientação de usar a entrada permanente também se aplica a quem deseja reproduzir uma execução de classe isolada. [Manutenibilidade](../evidence/MAINT-ADO-001/RELATORIO-MAINT.md).
