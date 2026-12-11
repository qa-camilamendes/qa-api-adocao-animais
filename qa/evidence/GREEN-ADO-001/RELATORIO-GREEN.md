# GREEN-ADO-001 — Confirmação da correção

Fase 03.5.2.4.3. Branch feat/qa-adocao-animais, referência a03a81a. BUG-ADO-001 corrigido e aguardando regressão geral. GO técnico para a regressão geral após autorização. Produto NO-GO.

## Execução

Cópia limpa de POM e fontes, JDK 21.0.11, Java alvo 17, Maven 3.9.11, Spring Boot 4.1.1 e cache exclusivo offline. PostgreSQL 17.11 em tmpfs, schema public, UTF8, sessão TCP autenticada em 127.0.0.1:porta-13, perfil qa, propriedades externas obrigatórias e servidor HTTP em loopback.

Comando: mvn -o -B -ntp -s <settings-exclusivo> -gs <settings-exclusivo> -Dmaven.repo.local=<cache-exclusivo> -Dspring.config.location=<URI-qa> -Dspring.profiles.active=qa test. Sem seleção por classe. Trace SQL e bind ativados somente no arquivo temporário.

Maven exit 0 em 27.834 s. Surefire: contextLoads 1/1 em 11.839 s e FiltrosRedTest 16/16 em 4.932 s. Total 17 descobertos, 17 executados, 17 aprovados, zero falhas, erros e ignorados. PostgreSQL descartável removido e processo de testes encerrado.

## RED versus GREEN

| Caso | Variante | Esperado HTTP / IDs | RED HTTP / resultado | GREEN HTTP / IDs | Confirmação |
|---|---|---|---|---|---|
| CT-ADO-016 | F01 | 200 / [1, 2, 3, 4, 5, 6, 7, 8] | 500 / FAIL | 200 / [1, 2, 3, 4, 5, 6, 7, 8] | PASS |
| CT-ADO-016 | F02 | 200 / [9, 10, 11, 12] | 500 / FAIL | 200 / [9, 10, 11, 12] | PASS |
| CT-ADO-016 | F03 | 200 / [17, 18, 21, 22] | 500 / FAIL | 200 / [17, 18, 21, 22] | PASS |
| CT-ADO-016 | F04-true | 200 / [25, 27, 29, 31] | 500 / FAIL | 200 / [25, 27, 29, 31] | PASS |
| CT-ADO-016 | F04-false | 200 / [34, 36, 38, 40] | 500 / FAIL | 200 / [34, 36, 38, 40] | PASS |
| CT-ADO-016 | F05 | 200 / [41, 42] | 200 / PASS | 200 / [41, 42] | PASS |
| CT-ADO-016 | F06-true | 200 / [49, 51] | 500 / FAIL | 200 / [49, 51] | PASS |
| CT-ADO-016 | F06-false | 200 / [58, 60] | 500 / FAIL | 200 / [58, 60] | PASS |
| CT-ADO-016 | F07-true | 200 / [65, 69] | 500 / FAIL | 200 / [65, 69] | PASS |
| CT-ADO-016 | F07-false | 200 / [74, 78] | 500 / FAIL | 200 / [74, 78] | PASS |
| CT-ADO-016 | F08-true | 200 / [81] | 200 / PASS | 200 / [81] | PASS |
| CT-ADO-016 | F08-false | 200 / [90] | 200 / PASS | 200 / [90] | PASS |
| CT-ADO-017 | N01 | 200 / [] | 500 / FAIL | 200 / [] | PASS |
| CT-ADO-017 | N02 | 200 / [] | 500 / FAIL | 200 / [] | PASS |
| CT-ADO-017 | N03 | 200 / [] | 200 / PASS | 200 / [] | PASS |
| CT-ADO-017 | N04 | 200 / [] | 200 / PASS | 200 / [] | PASS |

Os IDs são de massa sintética preparada por invocação. A comparação usa o conjunto esperado da própria execução. São dois casos formais com 16 invocações. A [evidência sanitizada](resultados-sanitizados.json) contém o SQL e os vínculos por variante, além dos resultados HTTP e de integridade. A [evidência RED](../RED-ADO-001/RELATORIO-RED.md) e o EXEC-ADO-001 permanecem históricos.

## Eliminação da causa e revisão do diff

AnimalRepository.java:12–32 estende JpaSpecificationExecutor e troca a consulta JPQL fixa pelo método default filtrar com Specification. Cada argumento não nulo adiciona um predicado. Os predicados são combinados por AND. HibernateCriteriaBuilder.value mantém ambas as comparações LOWER no PostgreSQL com parâmetros VARCHAR. A igualdade booleana preserva false; uma string vazia continua sendo encaminhada como texto se recebida pelo método. Controller, validação HTTP, entidade, POM, configuração padrão e CRUD existentes permanecem intactos.

F01 gerou WHERE 1=1 sem parâmetros. F02 e F03 geraram apenas o LOWER do campo fornecido com um VARCHAR. As variantes com apenas adotado geraram apenas igualdade e BOOLEAN. Todas as demais combinações registraram exatamente os predicados e tipos esperados. Uma consulta de filtro por requisição, zero Java Object/VARBINARY/BYTEA nos binds e zero SQLSTATE 42883. A camada HTTP devolveu o JSON efetivo comparado pelo teste. Todos os snapshots JDBC conservaram os registros.

A escolha de HibernateCriteriaBuilder vincula esta implementação ao provedor já usado. O teste cobre PostgreSQL 17.11 e os 16 oráculos aprovados. Espaços, acentos, string vazia e validações HTTP adicionais não foram exercitados nessa seleção. A revisão do diff confirma ausência de normalização ou mudanças no controller. Dependência PostgreSQL duplicada e aviso do Mockito permanecem como achados anteriores. A regressão funcional geral e a avaliação final seguem pendentes.

SHA-256 do repositório funcional antes: bbac30c6741e7a7f5d325d025551273b001d2257d0abe7acef3b8e989bf68611.
SHA-256 do repositório funcional depois: 0113d2309cb3ff4231bec9f85ccae41a2bc1d989ebfbcaf923c0dcf61c5d5d29.
SHA-256 do teste RED preservado: db385d7db9f83f29dda7e16f3986aeabdd06f570b7ff06883769269b02afaeea.
SHA-256 hist?rico do JSON RED original: 38e4c0123035025d207911729d4fd1b8bf799cf55c762309b62366c6a6bf40a7.
SHA-256 histórico da evidência GREEN original: 4db2e46d1a88adaa839777d4248bb614ee9a8e9103c73d2b95fbfafb9b0abb88.
