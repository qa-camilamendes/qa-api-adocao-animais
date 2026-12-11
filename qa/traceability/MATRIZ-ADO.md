# Matriz de rastreabilidade ADO

A fonte por ID está na tabela REQ-ADO-001. Evidência futura: registrar alias dos IDs, status e corpo sanitizados e estado persistido quando aplicável em EXEC-ADO-001. A automação é viável em HTTP/MockMvc e JDBC conforme camada; destinos com decisão pendente aguardam definição.

| Requisito e fonte | Operação OP-ADO | Caso | Técnica | Prioridade | Critério | Estado | Evidência futura / automação |
|---|---|---|---|---|---|---|---|
| REQ-ADO-001, [fonte](../requirements/REQ-ADO-001.md) | 01 | CT-ADO-001 | PE | P1 | 200, JSON lista; primeiro conjunto vazio, depois IDs A–H, tipos conferidos por JDBC. | Formal, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-001, [fonte](../requirements/REQ-ADO-001.md) | 02 | CT-ADO-002 | PE | P1 | 200 com dados e ID corretos, 404 sem corpo para ausente. | Formal, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-001, [fonte](../requirements/REQ-ADO-001.md) | 02 | CT-ADO-003 | AVL | P2 | Registrar binding, status e distinção entre conversão e ausência. | Caracterização, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-002, [fonte](../requirements/REQ-ADO-001.md) | 03 | CT-ADO-004 | PE | P0 | 200, Content-Type JSON, ID gerado e linha coerente por GET/JDBC. | Formal, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-002, [fonte](../requirements/REQ-ADO-001.md) | 03 | CT-ADO-005 | PE | P1 | Verificar descarte previsto pelo código: novo ID e registro de controle intacto. | Formal, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-002, [fonte](../requirements/REQ-ADO-001.md) | 03 | CT-ADO-006 | PE | P1 | Registrar HTTP e alterações persistidas, com massa limpa entre variantes. | Caracterização, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-002, [fonte](../requirements/REQ-ADO-001.md) | 03 | CT-ADO-007 | AVL | P1 | Registrar conversão MVC e efeitos no banco; não inferir idade mínima. | Caracterização, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-002, [fonte](../requirements/REQ-ADO-001.md) | 03 | CT-ADO-008 | PE | P1 | Oráculo depende de decisão sobre domínio e campos obrigatórios. | Bloqueado, sem execução | Decisão de contrato antes do teste |
| REQ-ADO-003, [fonte](../requirements/REQ-ADO-001.md) | 04 | CT-ADO-009 | PE | P0 | 200, cinco campos persistidos sob ID da rota e nenhum registro extra. | Formal, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-003, [fonte](../requirements/REQ-ADO-001.md) | 04 | CT-ADO-010 | PE | P1 | 404 sem corpo, nenhum efeito na tabela. | Formal, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-003, [fonte](../requirements/REQ-ADO-001.md) | 04 | CT-ADO-011 | PE | P1 | Registrar valores anteriores e posteriores via GET e JDBC. | Caracterização, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-003, [fonte](../requirements/REQ-ADO-001.md) | 04 | CT-ADO-012 | PE | P1 | Registrar rejeição e confirmar preservação integral se a requisição for rejeitada. | Caracterização, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-003, [fonte](../requirements/REQ-ADO-001.md) | 04 | CT-ADO-013 | TE | P1 | Aguardar contrato de estados, omissão e null. | Bloqueado, sem execução | Decisão de contrato antes do teste |
| REQ-ADO-004, [fonte](../requirements/REQ-ADO-001.md) | 05 | CT-ADO-014 | PE | P0 | 204 sem corpo na primeira, 404 nas duas ausências, GET 404 e linha ausente. | Formal, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-004, [fonte](../requirements/REQ-ADO-001.md) | 05 | CT-ADO-015 | PE | P2 | Oráculo depende de política de remoção e concorrência aprovada. | Bloqueado, sem execução | Decisão de contrato antes do teste |
| REQ-ADO-005, [fonte](../requirements/REQ-ADO-001.md) | 06 | CT-ADO-016 | TD | P0 | 200, lista JSON e conjuntos exatos de IDs, true/false nos critérios aplicáveis. | Formal, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-005, [fonte](../requirements/REQ-ADO-001.md) | 06 | CT-ADO-017 | TD | P1 | 200, lista vazia para espécime e porte ausentes da massa. | Formal, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-005, [fonte](../requirements/REQ-ADO-001.md) | 06 | CT-ADO-018 | PE | P1 | Registrar conjuntos, collation e diferença entre comparação e binding. | Caracterização, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-005, [fonte](../requirements/REQ-ADO-001.md) | 06 | CT-ADO-019 | PE | P1 | Registrar status e conjuntos; comparar com parâmetro ausente. | Caracterização, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-005, [fonte](../requirements/REQ-ADO-001.md) | 06 | CT-ADO-020 | PE | P1 | Registrar 200 ou erro de conversão e envelope, sem assumir valores além do contrato. | Caracterização, sem execução | HTTP e JDBC conforme o oráculo |
| REQ-ADO-006, [fonte](../requirements/REQ-ADO-001.md) | 03/02 | CT-ADO-021 | INT | P1 | GET e JDBC retornam o mesmo ID e campos, sem usar create-drop nessa rodada. | Formal, sem execução | HTTP/JDBC em dois processos |
| REQ-ADO-002, [fonte](../requirements/REQ-ADO-001.md) | 03 | CT-ADO-022 | PE | P2 | Registrar status, media type, formato de erro e ausência de detalhes internos. | Caracterização, sem execução | HTTP e JDBC conforme o oráculo |

## Indicadores de planejamento

6 operações, 6 requisitos, 22 entradas. 13 casos formais, incluindo 3 bloqueados. 10 formais elegíveis e 9 caracterizações elegíveis após entrada. Nenhum executado formalmente.
- Prioridade: P1 15, P2 3, P0 4
- Técnica: PE 16, AVL 2, TE 1, TD 2, INT 1

## Resultado do EXEC-ADO-001

As linhas anteriores preservam o planejamento. A execução registra 8/10 casos formais elegíveis aprovados, CT-ADO-016/017 reprovados e associados ao BUG-ADO-001 em REQ-ADO-005, e três bloqueios de requisitos preservados. Os nove resultados de caracterização são coletas separadas. [Resultados por caso e evidências](../test-execution/EXEC-ADO-001.md#resultados-individuais).

RED-ADO-001 amplia a evidência de REQ-ADO-005 com CT-ADO-016 (F01–F08, true e false quando aplicáveis) e CT-ADO-017 (N01–N04). São 16 invocações, 5 aprovadas e 11 reprovadas pelo BUG-ADO-001, sem alterar os resultados históricos. [Matriz executada](../evidence/RED-ADO-001/RELATORIO-RED.md).


GREEN-ADO-001 confirma REQ-ADO-005 em CT-ADO-016 (12/12) e CT-ADO-017 (4/4). Os dois casos formais reprovados no EXEC-ADO-001 conservam aquele resultado histórico. [Comparativo RED versus GREEN](../evidence/GREEN-ADO-001/RELATORIO-GREEN.md).


## Regressão EXEC-ADO-002

10/10 casos elegíveis aprovados, 3 bloqueados e cobertura de execução de 6/6 requisitos. REQ-ADO-001, 005 e 006 integralmente aprovados no escopo; 002, 003 e 004 parcialmente validados. [Resultados por caso](../test-execution/EXEC-ADO-002.md).
