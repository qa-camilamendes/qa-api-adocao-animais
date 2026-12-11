# RED-ADO-001 — Reprodução automatizada

Baseline funcional a03a81ade30ef3201bb24060185139e187a04e46, branch feat/qa-adocao-animais. JDK 21.0.11, Maven 3.9.11, Spring Boot 4.1.1, alvo Java 17, Surefire 3.5.6. Testes em cópia limpa com cache Maven exclusivo offline. PostgreSQL 17.11 em container exclusivo com tmpfs. Bind TCP 127.0.0.1:porta-12, perfil qa e configuração externa obrigatória verificados. Banco/usuário/sessão sintéticos autenticados antes de qualquer Maven. Nenhum valor de senha em evidência.

## Comandos e resultados

Maven em cópia temporária: mvn -o -B -ntp -s <settings-exclusivo> -gs <settings-exclusivo> -Dmaven.repo.local=<cache-dedicado> -Dspring.config.location=<URI-qa> -Dspring.profiles.active=qa -Dtest=ApiAdocaoAnimaisApplicationTests test. Repetido com -Dtest=FiltrosRedTest para separar o contexto original da seleção RED.

| Seleção | Exit | Duração Maven | Descobertos / executados | Aprovados | Falhas | Erros / ignorados |
|---|---:|---:|---|---:|---:|---|
| contextLoads | 0 | 52.996 s | 1 / 1 | 1 | 0 | 0 / 0 |
| RED | 1 | 20.660 s | 16 / 16 | 5 | 11 | 0 / 0 |

Os 11 casos falharam no oráculo HTTP 200 e registraram HTTP 500, SQLSTATE 42883 e lower(bytea). Integridade de todas as linhas conferida antes/depois em todas as variantes. Os 5 controles cumpriram o oráculo integral. São 16 invocações parametrizadas de dois casos formais, separadas das caracterizações e do EXEC-ADO-001.

| Caso | Variante | Query | Esperado HTTP / IDs | Observado HTTP / IDs | Resultado |
|---|---|---|---|---|---|
| CT-ADO-016 | F01 | /animais/filtro | 200 / [1, 2, 3, 4, 5, 6, 7, 8] | 500 / sem lista | FAIL |
| CT-ADO-016 | F02 | /animais/filtro?especie=Cachorro | 200 / [9, 10, 11, 12] | 500 / sem lista | FAIL |
| CT-ADO-016 | F03 | /animais/filtro?porte=Medio | 200 / [17, 18, 21, 22] | 500 / sem lista | FAIL |
| CT-ADO-016 | F04-true | /animais/filtro?adotado=true | 200 / [25, 27, 29, 31] | 500 / sem lista | FAIL |
| CT-ADO-016 | F04-false | /animais/filtro?adotado=false | 200 / [34, 36, 38, 40] | 500 / sem lista | FAIL |
| CT-ADO-016 | F05 | /animais/filtro?especie=Cachorro&porte=Medio | 200 / [41, 42] | 200 / [41, 42] | PASS |
| CT-ADO-016 | F06-true | /animais/filtro?especie=Cachorro&adotado=true | 200 / [49, 51] | 500 / sem lista | FAIL |
| CT-ADO-016 | F06-false | /animais/filtro?especie=Cachorro&adotado=false | 200 / [58, 60] | 500 / sem lista | FAIL |
| CT-ADO-016 | F07-true | /animais/filtro?porte=Medio&adotado=true | 200 / [65, 69] | 500 / sem lista | FAIL |
| CT-ADO-016 | F07-false | /animais/filtro?porte=Medio&adotado=false | 200 / [74, 78] | 500 / sem lista | FAIL |
| CT-ADO-016 | F08-true | /animais/filtro?especie=Cachorro&porte=Medio&adotado=true | 200 / [81] | 200 / [81] | PASS |
| CT-ADO-016 | F08-false | /animais/filtro?especie=Cachorro&porte=Medio&adotado=false | 200 / [90] | 200 / [90] | PASS |
| CT-ADO-017 | N01 | /animais/filtro?especie=Inexistente | 200 / [] | 500 / sem lista | FAIL |
| CT-ADO-017 | N02 | /animais/filtro?porte=Inexistente | 200 / [] | 500 / sem lista | FAIL |
| CT-ADO-017 | N03 | /animais/filtro?especie=Inexistente&porte=Medio&adotado=false | 200 / [] | 200 / [] | PASS |
| CT-ADO-017 | N04 | /animais/filtro?especie=Cachorro&porte=Inexistente&adotado=true | 200 / [] | 200 / [] | PASS |

## Revisão de automação

Fixtures A–H preparadas por JDBC com IDs coletados do PostgreSQL. Os conjuntos esperados são literais por alias, separados da lógica do repository. A lista deve ser JSON e conter IDs numéricos únicos, sem extras, com quantidade e conjunto exatos. Comparação ignora a ordenação. Snapshot JDBC completo antes e depois detecta alterações mesmo nos retornos 500. Truncamento antes e após cada invocação, sequência sem paralelismo e validação da identidade antes de mutações. O teste inicia Spring com porta efêmera no loopback e usa HTTP real. Não substitui a validação geral de CRUD ou caracterizações de domínio; a seleção cobre a topologia PostgreSQL validada.

GO para etapa GREEN mediante autorização explícita. Produto permanece NO-GO. POM, produção, configuração padrão e teste original intactos. Container removido e processos de teste terminados. A ambiguidade de domínio e as caracterizações permanecem separadas.

SHA-256 do teste FiltrosRedTest.java: db385d7db9f83f29dda7e16f3986aeabdd06f570b7ff06883769269b02afaeea.

SHA-256 histórico do original da [evidência](resultados-sanitizados.json): 38e4c0123035025d207911729d4fd1b8bf799cf55c762309b62366c6a6bf40a7.
