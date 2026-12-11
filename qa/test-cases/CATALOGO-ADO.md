# Catálogo planejado ADO

F = caso formal de baseline elegível após critérios de entrada. C = caracterização elegível, sem aprovação de requisito. B = caso formal bloqueado antes da execução. Todos estão planejados. Dados e pré-condições seguem QA-ADO-001 e DADOS-TESTE-ADO.

| Caso | Classe | Prioridade | Técnica | Ação | Oráculo ou observação |
|---|---|---|---|---|---|
| CT-ADO-001 | Formal | P1 | PE | Listar com banco vazio e com A–H | 200, JSON lista; primeiro conjunto vazio, depois IDs A–H, tipos conferidos por JDBC. |
| CT-ADO-002 | Formal | P1 | PE | Buscar ID existente e outro sintético ausente | 200 com dados e ID corretos, 404 sem corpo para ausente. |
| CT-ADO-003 | Caracterização | P2 | AVL | Enviar ID não numérico, negativo e acima de Long | Registrar binding, status e distinção entre conversão e ausência. |
| CT-ADO-004 | Formal | P0 | PE | POST com corpo completo do README | 200, Content-Type JSON, ID gerado e linha coerente por GET/JDBC. |
| CT-ADO-005 | Formal | P1 | PE | POST com ID que pertence à fixture de controle | Verificar descarte previsto pelo código: novo ID e registro de controle intacto. |
| CT-ADO-006 | Caracterização | P1 | PE | Omitir campos ou enviar null ou vazio, um campo por vez | Registrar HTTP e alterações persistidas, com massa limpa entre variantes. |
| CT-ADO-007 | Caracterização | P1 | AVL | Enviar tipos incompatíveis, extremos de Integer e idade negativa | Registrar conversão MVC e efeitos no banco; não inferir idade mínima. |
| CT-ADO-008 | Bloqueado | P1 | PE | Validar idade, obrigatoriedade e domínios de espécie/porte | Oráculo depende de decisão sobre domínio e campos obrigatórios. |
| CT-ADO-009 | Formal | P0 | PE | PUT de corpo completo com ID de corpo diferente do ID da rota | 200, cinco campos persistidos sob ID da rota e nenhum registro extra. |
| CT-ADO-010 | Formal | P1 | PE | PUT válido para ID ausente | 404 sem corpo, nenhum efeito na tabela. |
| CT-ADO-011 | Caracterização | P1 | PE | PUT com omissão, null e mudança de adotado | Registrar valores anteriores e posteriores via GET e JDBC. |
| CT-ADO-012 | Caracterização | P1 | PE | PUT malformado com registro identificado | Registrar rejeição e confirmar preservação integral se a requisição for rejeitada. |
| CT-ADO-013 | Bloqueado | P1 | TE | Validar transições de adotado e atualização parcial/integral | Aguardar contrato de estados, omissão e null. |
| CT-ADO-014 | Formal | P0 | PE | Excluir existente, repetir e usar outro ID ausente | 204 sem corpo na primeira, 404 nas duas ausências, GET 404 e linha ausente. |
| CT-ADO-015 | Bloqueado | P2 | PE | Exigir retenção e definir exclusão concorrente | Oráculo depende de política de remoção e concorrência aprovada. |
| CT-ADO-016 | Formal | P0 | TD | Executar F01 a F08 na massa sintética | 200, lista JSON e conjuntos exatos de IDs, true/false nos critérios aplicáveis. |
| CT-ADO-017 | Formal | P1 | TD | Filtrar valores inexistentes isolados e combinados | 200, lista vazia para espécime e porte ausentes da massa. |
| CT-ADO-018 | Caracterização | P1 | PE | Variar caixa, acento e espaço antes ou depois | Registrar conjuntos, collation e diferença entre comparação e binding. |
| CT-ADO-019 | Caracterização | P1 | PE | Variar strings vazias e parâmetros repetidos | Registrar status e conjuntos; comparar com parâmetro ausente. |
| CT-ADO-020 | Caracterização | P1 | PE | Variar booleano inválido, vazio e grafias alternativas | Registrar 200 ou erro de conversão e envelope, sem assumir valores além do contrato. |
| CT-ADO-021 | Formal | P1 | INT | POST, parar aplicação e reiniciar preservando o PostgreSQL QA | GET e JDBC retornam o mesmo ID e campos, sem usar create-drop nessa rodada. |
| CT-ADO-022 | Caracterização | P2 | PE | Variar método, Content-Type, JSON inválido e cabeçalho Accept | Registrar status, media type, formato de erro e ausência de detalhes internos. |

PE: Particionamento de Equivalência. AVL: Análise de Valor-Limite. TD: Tabela de Decisão. TE: Transição de Estados. INT: integração.

## Indicadores de planejamento

6 operações, 6 requisitos, 22 entradas. 13 casos formais, incluindo 3 bloqueados. 10 formais elegíveis e 9 caracterizações elegíveis após entrada. Nenhum executado formalmente.
- Prioridade: P1 15, P2 3, P0 4
- Técnica: PE 16, AVL 2, TE 1, TD 2, INT 1
