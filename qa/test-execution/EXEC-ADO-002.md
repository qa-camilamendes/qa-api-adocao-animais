# EXEC-ADO-002 — Reteste e regressão geral

**Parecer técnico para auditoria final: GO.** Qualidade global: aprovação irrestrita pendente de decisões de negócio e auditoria final.

## Ambiente e baseline

Windows, JDK Microsoft 21.0.11, Maven 3.9.11, Java alvo 17, Spring Boot 4.1.1. PostgreSQL 17.11 em contêineres exclusivos com tmpfs, TCP autenticado em loopback, banco e usuário sintéticos, schema public e UTF8. Build offline em duas cópias sem target com cache exclusivo. Perfil qa e configuração externa obrigatória. JAR executado em loopback com porta efêmera.

Build: mvn -o -B -ntp -s <settings-exclusivo> -gs <settings-exclusivo> -Dmaven.repo.local=<cache-exclusivo> -Dspring.config.location=<URI-qa> -Dspring.profiles.active=qa -Dproject.build.outputTimestamp=2026-10-06T00:00:00Z package.

| Build | Saída Maven | Duração | Descobertos | Executados | Aprovados | Falhas/erros/ignorados |
|---|---:|---|---:|---:|---:|---|
| 1 | 0 | 35.123 s | 17 | 17 | 17 | 0/0/0 |
| 2 | 0 | 28.248 s | 17 | 17 | 17 | 0/0/0 |

SHA-256 do JAR: 6083ab208cb668ed7e179df05a8e1a1959582d003031e8148d02a300af1ead48. Segundo build produziu o mesmo SHA-256: True. São duas execuções do mesmo inventário, cada uma com contextLoads e 16 variantes.

Execução funcional: java -jar <JAR corrigido> --spring.jpa.hibernate.ddl-auto=create, seguido de validate para CT-ADO-021. HTTP real via HttpClient e snapshots via psql -X -At -v ON_ERROR_STOP=1 no mesmo banco sintético. As duas prontidões HTTP 200 ficam fora dos casos. O primeiro roteiro devolveu falsos negativos por encapsular arrays JSON como um objeto no PowerShell. A leitura JSON foi corrigida somente no roteiro temporário, e todos os casos foram repetidos em banco novo com o mesmo JAR. A evidência distingue as duas tentativas. O invólucro PowerShell retornou 1; os códigos Maven, o marcador funcional e a confirmação de desligamento foram registrados separadamente.

## Casos formais

| Caso | Requisito | EXEC-ADO-001 | EXEC-ADO-002 | Oráculo ou condição de desbloqueio |
|---|---|---|---|---|
| CT-ADO-001 | REQ-ADO-001 | PASS | PASS | Lista vazia e A–H com mesmos IDs e campos no PostgreSQL. |
| CT-ADO-002 | REQ-ADO-001 | PASS | PASS | GET existente e 404 sem corpo para ausente. |
| CT-ADO-004 | REQ-ADO-002 | PASS | PASS | POST com ID gerado; GET e PostgreSQL com campos esperados. |
| CT-ADO-005 | REQ-ADO-002 | PASS | PASS | ID de entrada descartado; controle e novo registro conferidos. |
| CT-ADO-008 | REQ-ADO-002 | BLOCKED | BLOCKED | Obrigatoriedade, idade e domínios pendem de definição. |
| CT-ADO-009 | REQ-ADO-003 | PASS | PASS | PUT preserva ID da rota e confirma cinco campos e controle. |
| CT-ADO-010 | REQ-ADO-003 | PASS | PASS | PUT ausente retorna 404 vazio; snapshot íntegro. |
| CT-ADO-013 | REQ-ADO-003 | BLOCKED | BLOCKED | Transições de adoção, omissão e null pendem de decisão. |
| CT-ADO-014 | REQ-ADO-004 | PASS | PASS | 204 vazio, ausências 404, linha removida e controle íntegro. |
| CT-ADO-015 | REQ-ADO-004 | BLOCKED | BLOCKED | Retenção e concorrência de exclusão pendem de política. |
| CT-ADO-016 | REQ-ADO-005 | FAIL | PASS | 12 variantes formais de combinação dos filtros. |
| CT-ADO-017 | REQ-ADO-005 | FAIL | PASS | 4 variantes formais sem correspondência. |
| CT-ADO-021 | REQ-ADO-006 | PASS | PASS | POST, GET e snapshot preservados entre create e validate no mesmo banco. |

| Indicador | EXEC-ADO-001 | EXEC-ADO-002 |
|---|---:|---:|
| Planejados / elegíveis | 13 / 10 | 13 / 10 |
| Executados / aprovados / reprovados | 10 / 8 / 2 | 10 / 10 / 0 |
| Bloqueados / NOT RUN | 3 / 0 | 3 / 0 |
| Execução sobre planejados | 10/13 (76,92%) | 10/13 (76.92%) |
| Execução sobre elegíveis | 10/10 (100%) | 10/10 (100%) |
| Aprovação conclusiva | 8/10 (80%) | 10/10 (100%) |
| Cobertura de requisitos por execução | 6/6 | 6/6 |
| Requisitos aprovados integralmente no escopo planejado | 2/6 | 3/6 |
| Requisitos parcialmente validados por bloqueios | 3/6 | 3/6 |
| Caracterizações históricas executadas | 9/9 | 9/9 |
| Suíte automatizada atribuída a esta execução | Não executada nesta rodada | 17/17 por build |
| Defeitos confirmados em aberto / corrigidos e validados / novos / reabertos | 1 / 0 / 0 / 0 | 0 / 1 / 0 / 0 |

Integrais no escopo dos oráculos planejados: REQ-ADO-001, 005 e 006. Parciais: REQ-ADO-002, 003 e 004, por CT-ADO-008, 013 e 015. Os bloqueios deixam descoberta a rejeição de dados fora do domínio, o tratamento de transições e campos omitidos e a retenção/exclusão concorrente. As decisões correspondentes precisam ser aprovadas antes de definir oráculos.

## Reteste do defeito e persistência

16/16 variantes HTTP aprovadas, com lista JSON, IDs exatos, cardinalidade, ausência de duplicidades e snapshots íntegros. SQLSTATE 42883: 0. Binds binários: 0. A consulta sem filtros usa WHERE 1=1, filtros textuais usam VARCHAR e booleanos presentes usam BOOLEAN. CT-ADO-021 confirmou a persistência do identificador e dos campos do animal sintético e do registro de controle após encerrar um PID e iniciar outro em validate no mesmo banco.

## Caracterizações

| Caso | Chamadas de entrada incluindo preparação | Novas observações após HTTP 500 histórico | Divergências de status comparável | Estado |
|---|---:|---:|---:|---|
| CT-ADO-003 | 3 | 0 | 0 | COLETADO |
| CT-ADO-006 | 15 | 0 | 0 | COLETADO |
| CT-ADO-007 | 8 | 0 | 0 | COLETADO |
| CT-ADO-011 | 9 | 0 | 0 | COLETADO |
| CT-ADO-012 | 3 | 0 | 0 | COLETADO |
| CT-ADO-018 | 13 | 8 | 0 | COLETADO |
| CT-ADO-019 | 15 | 3 | 0 | COLETADO |
| CT-ADO-020 | 18 | 8 | 0 | COLETADO |
| CT-ADO-022 | 4 | 0 | 0 | COLETADO |

Os resultados de coleta ficam fora das taxas formais. As entradas com HTTP 500 histórico têm resultado atual registrado como nova observação. Em CT-ADO-018, caixa coincidiu; acentos e espaços continuaram significativos na massa testada. CT-ADO-019 registrou ausência, vazio e repetição. CT-ADO-020 registrou booleanos aceitos, vazio como ausência e o literal incerto rejeitado com 400. Em casos com erro HTTP, o JSON sanitizado contém apenas status, erro e rota. O complemento verificou percentagem, sublinhado, apóstrofo e sua combinação como literais de igualdade. Nenhuma dessas observações formaliza regra de domínio.

## Riscos e integridade

Escopo validado com PostgreSQL 17.11 e Hibernate atual. Permanecem as decisões de domínio, retenção, autenticação, autorização, formato de erro e OpenAPI, além de achados de configuração e manutenibilidade registrados naquela rodada. A primeira tentativa funcional foi invalidada por problema localizado no runner descartável; o código do produto e o teste RED permaneceram byte a byte íntegros.

SHA-256 funcional antes e após execução: 0113d2309cb3ff4231bec9f85ccae41a2bc1d989ebfbcaf923c0dcf61c5d5d29.
SHA-256 teste RED: db385d7db9f83f29dda7e16f3986aeabdd06f570b7ff06883769269b02afaeea.
SHA-256 histórico da evidência EXEC-ADO-002 original: a9a28601ee56bded478f511ab00028077444d81e8fb6d2f4b0d9f891b7e7df06. [Evidências HTTP, PostgreSQL, builds e variantes](../evidence/EXEC-ADO-002/resultados-sanitizados.json).
