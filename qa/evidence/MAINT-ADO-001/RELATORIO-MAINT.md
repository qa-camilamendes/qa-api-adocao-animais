# MAINT-ADO-001 — Manutenibilidade técnica

**GO para consolidar a apresentação profissional mediante autorização. Publicação e qualidade global permanecem NO-GO.**

## PostgreSQL — AUD-ADO-A08

As duas declarações org.postgresql:postgresql tinham escopo runtime e delegavam a versão ao BOM Spring Boot, sem exclusões ou marca opcional. Foi removida apenas a segunda declaração e seu comentário. Maven help:effective-pom e dependency:tree foram executados em cópias isoladas do POM, com settings exclusivos. POM efetivo e árvore confirmaram 42.7.13/runtime antes e depois. As árvores completas antes, após a remoção e no estado final foram idênticas por SHA-256. O aviso de declaração duplicada passou de um para zero. A suíte intermediária aprovou 17/17 antes da alteração do Mockito.

## Mockito — AUD-ADO-A09

Com JDK 21.0.11, Mockito 5.23.0 e Byte Buddy 1.18.11, o trace anterior mostrou o inline mock maker tentando anexar dinamicamente byte-buddy-agent. A suíte não declara mocks. Inspeção do Spring Test 7.0.9 mostrou MockitoResetTestExecutionListener inicializando detalhes do Mockito mesmo sem mocks declarados. O aviso é de compatibilidade futura do JDK. Nenhuma falha funcional foi atribuída a ele.

A seleção experimental de mock-maker-subclass manteve o aviso neste ambiente e foi removida após 17/17. A configuração final adiciona -javaagent no Surefire apontando para o Mockito já resolvido, com versão do BOM e caminho do repositório efetivo do Maven, testado no cache dedicado. A avaliação do POM confirmou que settings.localRepository corresponde ao cache informado com maven.repo.local. O argLine existente pode ser composto pela avaliação tardia. Não houve nova dependência nem mudança de versão. O aviso de anexação dinâmica desapareceu. Os avisos de CDS e open-in-view continuaram presentes e ficaram fora do escopo.

Plugins efetivos preservaram Maven Compiler 3.15.0 com alvo Java 17, Maven Surefire 3.5.6 com JUnit Platform e Spring Boot Maven Plugin 4.1.1. A única nova configuração de plugin é argLine do Surefire. Hibernate ORM 7.4.5.Final permanece na árvore.

## Nomenclatura — AUD-ADO-A11

FiltrosRedTest.java agora usa AnimalFiltrosIntegrationTest.java. Apenas o nome do arquivo e o identificador da classe foram alterados. Reconstruir o nome histórico em memória retornou os bytes originais e seu SHA-256. Cenários, parametrização, massa, asserções, métodos e cobertura seguem equivalentes. O nome continua compatível com a descoberta do Surefire. A execução direta pelo nome novo foi descoberta e bloqueada pelo guardião. O roteiro agrega nomes das classes a partir do Surefire e reconhece o marcador ADO-RED preservado, portanto não precisou ser alterado.

- SHA-256 histórico e normalizado: db385d7db9f83f29dda7e16f3986aeabdd06f570b7ff06883769269b02afaeea.
- SHA-256 permanente: 9cc9d6cedb62c174761b18796354b5dc8b296a7457551103ee718a432084b805.
- SHA-256 do POM antes: 9529f7ad737e487a7af8ed21cb9f31ac0d3407dd0f089d961cef4176ce13645d. Depois: 13b1a03681c576ee8d4a11daf1a4b6198c6c2c1c59924e16ee80b4d25bdb4ac4.
- SHA-256 da árvore Maven integral: 2db08ad5a78e5c38d21a28d29415450f8c968ae79654b969bcd855fa4b1440d7.

## Validação por etapa

| Etapa | Suíte | Exit | Duração Maven | Avisos duplicidade / attach dinâmico |
|---|---|---:|---|---|
| baseline | 17/17 | 0 |  | 1 / 3 |
| postgres | 17/17 | 0 |  | 0 / 3 |
| mockito | 17/17 | 0 |  | 0 / 3 |
| agent | 17/17 | 0 |  | 0 / 0 |
| final com nome permanente | 17/17 | 0 |  | confirmação no ensaio imediatamente anterior |

Cada rodada usou o roteiro permanente em PostgreSQL 17.11 descartável com cache offline, porta dinâmica em loopback e limpeza confirmada. A captura intermediária por CMD não reproduziu a contagem de linhas do runner; os 16 oráculos foram verificados diretamente no log Maven temporário. A rodada final chamou o Maven diretamente pelo roteiro e confirmou as 16 linhas no resumo nativo. Houve zero falhas, erros, ignorados e SQLSTATE 42883. São repetições do mesmo inventário de 17 verificações.

## Segurança e smoke proporcional

Maven direto com contextLoads e AnimalFiltrosIntegrationTest retornou 1 em cada seleção. A configuração externa sintética exigia ddl-auto=update em endereço de teste sem serviço; o guardião rejeitou o modo efetivo antes do Hikari ou de qualquer conexão. Wrapper, roteiro, guardião e configuração externalizada foram preservados. O agente só é aplicado ao JVM de testes do Surefire e não altera as verificações de identidade.

Dois builds offline em cópias limpas com package -DskipTests -Dproject.build.outputTimestamp=2026-10-06T00:00:00Z retornaram 0 (32.441 s e 7.880 s). SHA-256 dos dois JARs: 30bf453a13e7073fcfb05672cbf6f1611ce97ae111f3d2511171130c00aac0ca. As verificações automatizadas foram realizadas separadamente via roteiro.

O JAR corrigido iniciou com PostgreSQL descartável, bind loopback, prontidão GET 200 com lista vazia. POST e GET por ID retornaram 200 e preservaram o payload. O filtro false retornou o ID criado e true retornou lista vazia. A linha foi confirmada por psql independente. O processo e o contêiner foram encerrados. O invólucro PowerShell terminou em 1; os dois códigos Maven 0, o resultado HTTP/JDBC e a ausência do contêiner foram verificados separadamente. O escopo concentrou-se em resolução, partida, JDBC, escrita/leitura mínima e filtro; o código funcional intacto e a regressão histórica permitem evitar repetição indiscriminada do catálogo.

Persistem as limitações de plataforma e do contrato. A avaliação de governança da publicação é uma etapa separada. Evidências anteriores mantêm nomes e hashes históricos. Sem alterações no código funcional, no README principal ou na configuração padrão.

SHA-256 histórico do original da [evidência](resultados-sanitizados.json): 92456817f2a053c936b2d2e64959cc5cd016b95205cbd94f4d1099ba7c26c2a1.
