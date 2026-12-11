# BUG-ADO-001 — Filtros opcionais retornam HTTP 500

**Estado:** confirmado, aberto. **Severidade:** alta. **Prioridade:** P0, pois compromete uma operação central em usos simples documentados. **Vínculos:** REQ-ADO-005, OP-ADO-06, CT-ADO-016, CT-ADO-017; impacto observado nas caracterizações CT-ADO-018 a 020.

No PostgreSQL 17.11 com a massa sintética A–H, consultar GET /animais/filtro sem parâmetros ou com somente especie=Cachorro. Esperado: HTTP 200 com lista e IDs da tabela de decisão. Obtido: HTTP 500 com corpo JSON de erro. A primeira rodada registrou o desvio e o reproduziu em novo banco, container e processo. A confirmação percorreu 16 consultas de filtro: 11 respostas 500 e cinco respostas 200 consistentes com os conjuntos previstos. GET /animais, CRUD e as combinações com ambos os textos serviram de controles. A consulta não alterou os IDs persistidos.

O servidor registrou SQLSTATE 42883, function lower(bytea) does not exist. AnimalRepository.java:12–21 aplica LOWER aos parâmetros textuais opcionais e usa IS NULL na mesma consulta. O padrão é compatível com tipagem SQL inadequada ao vincular parâmetros textuais ausentes. O local exato em que o binding assume bytea permanece hipótese técnica a confirmar. O impacto comprovado é indisponibilidade parcial do filtro, inclusive nas formas de parâmetro isolado documentadas no README. Não houve proposta de mudança de contrato nem correção nesta fase.

[Execução e duas rodadas sanitizadas](../evidence/EXEC-ADO-001/resultados-sanitizados.json).

## Causa raiz confirmada em 11/12/2026

Parâmetros textuais ausentes são vinculados como JAVA_OBJECT null. O binder PostgreSQL do Hibernate chama setNull com VARBINARY, traduzido pelo pgJDBC para BYTEA. LOWER recebe bytea e falha com SQLSTATE 42883. Os controles em PostgreSQL descartável confirmaram diferença entre varchar nulo aceito e bytea nulo rejeitado. As colunas textuais são character varying. O tipo binário surge no vínculo do parâmetro ausente. A ausência de adotado por si só não disparou o defeito quando os dois textos estavam presentes.

Alta/P0 preservados no critério de aceite do filtro. Veja [investigação e estratégia](INV-ADO-001.md) e [evidência sanitizada](../evidence/INV-ADO-001/diagnostico-sanitizado.json), SHA-256 hist?rico do original c5b96c6a9508e4a7e41337bfab651ee6dd0996615a7e2d3f00216adbd8561edc. Estado aberto. Próxima ação condicionada à autorização explícita para escrever os testes de reprodução.

A etapa RED reproduziu o defeito em 11 de 16 invocações, com HTTP 500 e SQLSTATE 42883; 5 variantes de controle passaram. Os oráculos continuam exigindo HTTP 200 e os conjuntos exatos de IDs. [RED-ADO-001](../evidence/RED-ADO-001/RELATORIO-RED.md).


## Confirmação GREEN

**Estado atual: corrigido e aguardando regressão geral.** As 16 invocações passaram com os oráculos RED intactos. SQL e binds confirmam a remoção da combinação LOWER/BYTEA. A classificação histórica alta/P0 foi preservada. [GREEN-ADO-001](../evidence/GREEN-ADO-001/RELATORIO-GREEN.md).


## Reteste EXEC-ADO-002

Parecer para auditoria: GO. Filtros 16/16 via HTTP e suítes automatizadas 17/17 por build. Ausência de SQLSTATE 42883 e binds binários. Estado: corrigido e validado em regressão. [EXEC-ADO-002](../test-execution/EXEC-ADO-002.md).
