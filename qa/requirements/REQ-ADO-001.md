# Requisitos e critérios candidatos — baseline ADO

As seis capacidades explícitas do README fundamentam o planejamento. Status e detalhes de implementação são candidatos para verificação da versão atual. A aprovação de novas regras depende de decisão do responsável. As seis operações detalhadas usam a nomenclatura OP-ADO-01 a 06 do [inventário](../diagnosis/INVENTARIO-API-ADO.md).

| ID | Capacidade e fonte | Critério verificável para a baseline | Operações | Prioridade / risco | Testabilidade e definição |
|---|---|---|---|---|---|
| REQ-ADO-01 | Listar e buscar por identificador; README e controller:29–39 | Lista contém exatamente os IDs persistidos. Recurso existente corresponde ao registro; ausente retorna 404 sem corpo conforme código. | 01/02 | P1 / integridade de leitura | HTTP e JDBC. Ordenação, paginação e ID inválido ficam sem contrato aprovado. |
| REQ-ADO-02 | Cadastrar com ID gerado; README, controller:44–48 e Animal.java:13–21 | Corpo JSON documentado gera nova linha e ID; resposta 200 da versão atual e leitura posterior consistentes. | 03/02 | P0 / gravação incorreta | HTTP e JDBC. Binding e descarte de ID de entrada inferidos; obrigatoriedades e unicidade pendentes. |
| REQ-ADO-03 | Atualizar animal existente; README e controller:52–67 | Com corpo completo, o ID da rota permanece e os cinco campos esperados são confirmados por leitura. | 04/02 | P0 / perda de campos | HTTP e JDBC. Omissão/null e intenção de PUT integral precisam de decisão. |
| REQ-ADO-04 | Excluir animal; README e controller:71–79 | Exclusão existente retorna 204, sem corpo e sem registro residual. ID ausente retorna 404 na implementação. | 05/02 | P0 / exclusão indevida | HTTP e JDBC. Política de retenção e simultaneidade pendentes. |
| REQ-ADO-05 | Filtrar espécie, porte, adotado isolados ou combinados; README, controller:84–92 e repository:12–21 | As oito combinações devolvem conjuntos esperados no PostgreSQL para massa discriminante; AND, comparação e critérios opcionais refletem a implementação. | 06 | P0 / resultado incorreto | HTTP e JDBC. Normalização, collation e binding de vazios ficam para caracterização. |
| REQ-ADO-06 | Persistir no PostgreSQL após reinício; demonstração do README | Identificador e campos persistem após reinício controlado da aplicação com o mesmo banco de QA e schema preservado. | 03/02 | P1 / perda de dados | HTTP e JDBC. Usar modo de schema não destrutivo exclusivamente no banco sintético dessa rodada. |

## Decisões e caracterizações

Obrigatoriedade, null/blank, faixa de idade, domínios de espécie e porte, default e transições de adotado, atualização parcial ou integral, unicidade, retenção, normalização textual, formato de erro, autenticação, autorização e CORS ainda não têm critério de negócio aprovado. Os casos de caracterização medem o resultado vigente sem promovê-lo a requisito. As propostas de 201, paginação, envelope de erro e normalização textual só ganham oráculo após decisão. Ausência de autenticação não é defeito confirmado.
