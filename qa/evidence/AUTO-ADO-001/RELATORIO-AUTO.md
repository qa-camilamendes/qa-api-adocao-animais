# AUTO-ADO-001 — Entrada segura e reproduzível para a automação

**GO para a próxima etapa de consolidação, mediante autorização. Publicação permanece NO-GO.**

O roteiro detecta a raiz e copia POM, fontes, recursos de teste e Wrapper para uma árvore limpa, sem Git, IDE ou target. Valida daemon local, ID, nome, rótulo, imagem, tmpfs, loopback, disponibilidade e autenticação TCP antes de iniciar Maven. Nome do banco, usuário sintético, schema public, UTF8 e PostgreSQL 17.11 são conferidos. Um marcador no banco vincula sua identidade à execução. As configurações Spring, Maven e JVM herdadas são neutralizadas no processo de execução.

O EnvironmentPostProcessor, carregado somente pelo classpath de teste, verifica a configuração efetiva antes de criar o contexto ou datasource. Uma consulta JDBC curta confirma a identidade pelo endereço publicado. O teste RED e contextLoads foram preservados byte a byte. O roteiro usa settings temporários com Maven Central e cache dedicado. Limpa apenas recursos próprios e conserva resumos sanitizados.

## Resultados da suíte

Windows PowerShell 5.1, Docker Desktop em modo Linux, JDK Microsoft 21.0.11, alvo Java 17, Maven instalado 3.9.11 e Maven Wrapper 3.9.16, Spring Boot 4.1.1. PostgreSQL 17.11 validado com a imagem local postgres:17-alpine resolvida por ID. Nenhum histórico Git foi transportado.

| Execução | Variação | Sessão | Endereço | Resultado Maven |
|---|---|---|---|---|
| 1 | Offline, variáveis conflitantes sintéticas | sessao-8 | 127.0.0.1:porta-14 | 17/17, exit 0,  |
| 2 | Offline, normal, concorrente com 1 | sessao-9 | 127.0.0.1:porta-15 | 17/17, exit 0,  |
| 3 | Offline, após descarte da execução anterior | sessao-10 | 127.0.0.1:porta-16 | 17/17, exit 0,  |
| 4 | Wrapper, cache Maven inicialmente vazio | sessao-11 | 127.0.0.1:porta-17 | 17/17, exit 0,  |

Cada rodada descobriu e executou contextLoads 1/1 e filtros 16/16, com zero falhas, erros e ignorados. Os filtros registraram HTTP 200, conjuntos corretos, integridade dos dados e zero SQLSTATE 42883. O Wrapper obteve a distribuição e as dependências em cache inicialmente vazio. A imagem já estava no daemon, portanto seu download inicial não foi exercitado. As rodadas repetem o mesmo inventário.

## Matriz de infraestrutura

| ID | Precondição e objetivo | Esperado | Obtido | Limpeza |
|---|---|---|---|---|
| AUTO-INF-01 | Execução normal offline | Suíte 17/17 | Execução 2, exit 0 | Container e cópia removidos |
| AUTO-INF-02 | Daemon indisponível simulado em docker info | Bloquear antes do Maven | Exit 1 na precondição | Nenhum container criado |
| AUTO-INF-03 | Maven direto com configuração externa e ddl-auto incompatível | Bloquear antes do pool | Exit 1 para as duas classes, effective schema mode, zero Hikari | Nenhum container criado |
| AUTO-INF-04 | Datasource, Spring JSON, config adicional e Maven opts conflitantes | Neutralizar valores herdados | Execução 1, exit 0 no banco próprio | Container e cópia removidos |
| AUTO-INF-05 | Identidade SQL divergente simulada | Bloquear antes do Maven | Exit 1 por identidade rejeitada | Container e cópia removidos |
| AUTO-INF-06 | Readiness indisponível simulado | Bloquear por timeout | Exit 1 e timeout em precondição | Container e cópia removidos |
| AUTO-INF-07 | Maven sintético retorna 27 | Falha explícita | Maven exit 27 | Container e cópia removidos |
| AUTO-INF-08 | Descarte após falha | Remover apenas recurso próprio | IDs e mensagens de remoção das falhas pós-criação conferidos | Ausência conferida |
| AUTO-INF-09 | Propagação do código Maven | Processo pai recebe 27 | Exit 27 observado | Container e cópia removidos |
| AUTO-INF-10 | Nova execução após descarte | Outro banco, suíte aprovada | Execução 3, exit 0 | Container e cópia removidos |
| AUTO-INF-11 | Duas execuções simultâneas | Portas e instalações de teste distintas | Execuções 1 e 2, dois exits 0 | Cada sessão removeu seus recursos |

A matriz usa simulações locais de falha do CLI Docker e um executável Maven sintético. O relatório em JSON associa cada sessão e seus resultados. O desenvolvimento detectou incompatibilidade na leitura de rótulo Docker e na extração do grupo de porta em PowerShell 5.1. A primeira tentativa foi limpa por ID e rótulo e os cenários foram reexecutados após a correção. O guardião bloqueou as tentativas com endpoint interno incorreto.

## Execução direta e limites

Maven direto foi exercitado para contextLoads e FiltrosRedTest separadamente. O Wrapper direto e a IDE, usando o classpath de teste padrão, carregam os mesmos recursos; a execução pela interface da IDE não foi ensaiada. A proteção depende da inclusão de src/test/resources. A validação de configuração e cache limpo ocorreu em cópia temporária, sem equivaler a clone público. Windows é a única plataforma validada. O timeout de prontidão pressupõe comandos Docker responsivos. Interrupção forçada ou perda do daemon pode exigir limpeza manual por sessão.

SHA-256 histórico do original da [evidência](resultados-sanitizados.json): f89b82257878745ae4d76a9085dc7c9710b0da139929bd124f18bae62c45cee5.
