# Inventário REST e filtros

Seis operações mapeadas por inspeção, todas citadas no README. Nenhuma foi chamada nesta fase. Controller único em src/main/java/br/unipar/backend/apiadocaoanimais/controller/AnimalController.java. Não há camada service. Operações retornando Animal ou lista dependem de serialização e negociação do Spring MVC; nenhum produces/consumes explícito. JSON é o formato exemplificado. Acesso por rede depende da implantação; nenhuma autorização por operação foi identificada na aplicação.

| ID | Método e rota | Handler | Entrada e validação | Saída explícita | Persistência e risco |
|---|---|---|---|---|---|
| OP-ADO-01 | GET /animais | listarTodos, 29–31 | Sem parâmetros funcionais | 200 lista de Animal | findAll sem ordem/página declarada; volume e ordenação |
| OP-ADO-02 | GET /animais/{id} | buscarPorId, 35–39 | Path Long; conversão do framework, sem faixa explícita | 200 Animal ou 404 vazio | findById; distinguir ausente de entrada incompatível |
| OP-ADO-03 | POST /animais | cadastrar, 44–48 | Corpo Animal; ID recebido é anulado, sem @Valid | 200 Animal | save e IDENTITY; domínio e semântica de criação |
| OP-ADO-04 | PUT /animais/{id} | atualizar, 52–67 | Path Long e Animal; ID do corpo ignorado, demais campos copiados | 200 Animal ou 404 vazio | findById e save; ausentes podem virar null e atualizações podem sobrescrever estado |
| OP-ADO-05 | DELETE /animais/{id} | excluir, 71–79 | Path Long; sem faixa explícita | 204 ou 404 vazio | existsById seguido de deleteById; exclusão física e janela de concorrência |
| OP-ADO-06 | GET /animais/filtro | filtrar, 84–92 | especie String, porte String, adotado Boolean, todos opcionais | 200 lista de Animal | JPQL parametrizada; conversão booleana e regras de comparação |

Animal: id Long, nome String, especie String, idade Integer, porte String, adotado Boolean. Desserialização, campos desconhecidos, Content-Type, erro de conversão e status automáticos aguardam confirmação. Os valores 400/415/406 usuais do MVC são hipóteses de contrato, não resultados observados.

## GET /animais/filtro

AnimalRepository.java:12–21 combina os critérios por AND. Cada parâmetro nulo ignora seu predicado. Nenhum filtro efetivo equivale à busca de todos os registros para esse predicado. Especie e porte usam igualdade sobre LOWER em ambos os lados: comparação exata após conversão para minúsculas, sem curinga, substring, trim ou normalização de acentos explícitos. A sensibilidade residual segue collation e funções do PostgreSQL a confirmar. Sem valor de domínio fixo, strings arbitrárias participam da comparação. Uma string vazia, se vinculada como vazia, compara contra o valor vazio por igualdade; não há sanitização explícita. Espaços participam da comparação se o binding preservar a entrada. Adotado compara igualdade booleana quando fornecido; coluna nula não é igual a true nem false. Valor booleano inválido, deserialização de vazio, parâmetros repetidos ou desconhecidos e formatos alternativos aguardam ensaio de binding. A ausência de resultados gera lista vazia na semântica do repositório; confirmar serialização e HTTP em runtime. Sem ORDER BY, Sort, Pageable ou tamanho de página explícito.

As oito combinações de presença dos três critérios são relevantes para tabela de decisão. Diferenciar filtros isolados, cruzados, sem correspondência, false, nulos armazenados, capitalização, acentos, espaços e valor incompatível.
