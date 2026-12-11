# EXEC-ADO-001 — Execução funcional planejada

Aguardando autorização da fase 03.5.2.3 e atendimento dos critérios de entrada do QA-ADO-001. Não houve execução formal nesta etapa. Build, teste de contexto e leitura mínima de prontidão são evidências de infraestrutura e têm contagem própria.

- [Catálogo](../test-cases/CATALOGO-ADO.md)
- [Dados](../test-cases/DADOS-TESTE-ADO.md) e [combinações dos filtros](../test-cases/TABELA-DECISAO-FILTROS.md)
- [Rastreabilidade](../traceability/MATRIZ-ADO.md)
- [Guia vigente de execução segura](../test-plan/EXECUCAO-AUTOMATIZADA-ADO.md)

## Execução funcional em 11/12/2026

Status desta rodada: **executada, com reprovações e bloqueios. NO-GO de qualidade até tratar BUG-ADO-001.** O planejamento acima foi preservado. As anotações de caso incluem ações e oráculos no [catálogo](../test-cases/CATALOGO-ADO.md). Cada requisição e estado persistido sintético está no [JSON por ID](../evidence/EXEC-ADO-001/resultados-sanitizados.json), SHA-256 hist?rico do original 540c4a551ee91f9d52474be81f2f242cab77d1a6d896720fe2c63ccdfac00838.

### Ambiente, procedimentos e comandos

Branch feat/qa-adocao-animais e baseline a03a81a. Reutilizado JAR aprovado na baseline com hash verificado e fontes/POM idênticos. O cache Maven exclusivo foi preservado. Sem novo build. Docker local postgres:17-alpine, execução com --pull=never, --tmpfs e porta dinâmica 127.0.0.1. Bancos e credenciais sintéticos e distintos por rodada. psql -X -At confirmou autenticação TCP, identidade, schema public e UTF8. Java 21.0.11 com -jar, perfil qa, configuração externa obrigatória, server.address=127.0.0.1, server.port=0 e inicialização SQL desativada. Usado create apenas para criar a tabela no primeiro processo. CT-ADO-021 reiniciou o Java em validate mantendo o mesmo banco de QA. As duas prontidões GET 200 com [] ficam fora da contagem formal.

Operações HTTP foram enviadas com HttpClient em loopback e cruzadas com consultas ao PostgreSQL via psql. O runner temporário preparou e limpou apenas as fixtures sintéticas e guardou os IDs gerados. A tabela de decisão usa conjuntos. A primeira reprovação em cada caso de filtro foi preservada; somente CT-ADO-016/017 foram repetidos em ambiente distinto para completar todas as variantes. A rodada principal registrou 138 chamadas incluindo preparação e prontidão; a confirmação registrou 33, também com preparação e prontidão. O wrapper PowerShell retornou 1 na checagem de ausência após a remoção, pois as duas consultas docker inspect responderam No such container em stderr. A checagem independente por docker ps -a e PIDs confirmou a limpeza de ambos os ambientes. Os resultados funcionais e o marcador de conclusão foram escritos antes da checagem de teardown.

### Resultados individuais

| Caso | Requisito | Resultado | Observação | Evidência | Defeito |
|---|---|---|---|---|---|
| CT-ADO-001 | REQ-ADO-001 | PASS | 200 com lista vazia e com A–H; conjunto e tipos confrontados com PostgreSQL. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-002 | REQ-ADO-001 | PASS | 200 para ID existente, 404 vazio para ausente e registro JDBC coerente. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-003 | REQ-ADO-001 | PASS (coleta) | ID textual e acima de Long: 400. ID negativo bem tipado: 404. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-004 | REQ-ADO-002 | PASS | 200 JSON, novo ID e correspondência entre POST, GET e linha persistida. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-005 | REQ-ADO-002 | PASS | 200, ID de entrada descartado e registro de controle preservado. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-006 | REQ-ADO-002 | PASS (coleta) | 15/15 variantes com 200. Omitidos/nulos persistiram como null; vazio virou string vazia em texto e null em idade/adotado. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-007 | REQ-ADO-002 | PASS (coleta) | Cinco entradas incompatíveis retornaram 400 sem linha; Integer mínimo, máximo e idade -1 retornaram 200 e persistiram. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-008 | REQ-ADO-002 | BLOCKED | Oráculo de domínio, obrigatoriedade e idade pendente. | Decisão pendente | — |
| CT-ADO-009 | REQ-ADO-003 | PASS | 200, ID da rota preservado e cinco campos conferidos. Controle intacto. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-010 | REQ-ADO-003 | PASS | 404 vazio, sem alteração no registro de controle. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-011 | REQ-ADO-003 | PASS (coleta) | PUT de omissão e de null zerou porte para null; variante de adotado persistiu true. Coerência GET/JDBC registrada. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-012 | REQ-ADO-003 | PASS (coleta) | 400 para JSON malformado e comparação integral do registro pré/pós confirmou preservação. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-013 | REQ-ADO-003 | BLOCKED | Transições, omissão, null e semântica de atualização pendentes. | Decisão pendente | — |
| CT-ADO-014 | REQ-ADO-004 | PASS | 204 sem corpo, 404 após repetir e para outro ID ausente; GET 404, linha removida, controle intacto. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-015 | REQ-ADO-004 | BLOCKED | Política de retenção e concorrência indefinida. | Decisão pendente | — |
| CT-ADO-016 | REQ-ADO-005 | FAIL | Na confirmação, 9/12 retornaram 500. Três retornaram 200 e exibiram os conjuntos corretos. | HTTP/JDBC no JSON por ID | BUG-ADO-001 |
| CT-ADO-017 | REQ-ADO-005 | FAIL | Na confirmação, as duas buscas isoladas retornaram 500; as duas combinações com ambos os textos retornaram 200 e lista vazia. | HTTP/JDBC no JSON por ID | BUG-ADO-001 |
| CT-ADO-018 | REQ-ADO-005 | PASS (coleta) | Oito variações de texto resultaram em 500. Sem conclusão sobre acento, caixa ou espaços enquanto o defeito impedir os retornos. | HTTP/JDBC no JSON por ID | BUG-ADO-001 |
| CT-ADO-019 | REQ-ADO-005 | PASS (coleta) | Ausência, espécie vazia e repetição de espécie retornaram 500. Porte vazio e porte repetido retornaram 200; conjuntos e sequência constam na evidência. | HTTP/JDBC no JSON por ID | BUG-ADO-001 |
| CT-ADO-020 | REQ-ADO-005 | PASS (coleta) | Oito variantes chegaram a HTTP 500. Valor literal incerto retornou 400; os 500 não estabelecem o contrato definitivo de binding. | HTTP/JDBC no JSON por ID | BUG-ADO-001 |
| CT-ADO-021 | REQ-ADO-006 | PASS | POST confirmado. Após reiniciar em validate no mesmo banco, GET 200 e JDBC preservaram ID e todos os campos. | HTTP/JDBC no JSON por ID | — |
| CT-ADO-022 | REQ-ADO-002 | PASS (coleta) | Método não suportado 405, tipo de corpo 415, JSON inválido 400 e Accept incompatível 406; zero linhas após a sequência. | HTTP/JDBC no JSON por ID | — |

### Indicadores e conclusão

- 22 entradas planejadas: 13 formais e nove caracterizações. Casos formais: dez executados, oito PASS, dois FAIL, três BLOCKED e zero NOT RUN. Execução formal sobre o catálogo: 10/13 (76,92%). Entre os elegíveis: 10/10 (100%). Aprovação conclusiva formal: 8/10 (80%).
- Nove de nove caracterizações executadas. PASS de coleta não entra na taxa de aprovação funcional. No conjunto das entradas, 19/22 (86,36%) executadas; entre as elegíveis, 19/19.
- Todos os seis requisitos e as seis operações foram exercitados por casos formais. Cinco requisitos tiveram seus casos elegíveis aprovados; REQ-ADO-005 reprovou. Bloqueios de contrato continuam em requisitos de domínio, estados e exclusão.
- Um defeito confirmado, severidade alta. [BUG-ADO-001](../defects/BUG-ADO-001.md). Credencial literal, duplicidade da dependência PostgreSQL e aviso do Mockito permanecem achados separados da baseline.
- Preservação validada para os demais projetos. Os testes caracterizam o PostgreSQL 17.11 na topologia de QA. A falha de filtro limita conclusões sobre normalização e binding. Decisões de domínio, acesso, formato de erro e OpenAPI ainda pendentes. A recomendação é corrigir e retestar os filtros mediante aprovação, preservando os oráculos CRUD, de reinício e integridade. Sem correção, commit ou avanço nesta fase.
