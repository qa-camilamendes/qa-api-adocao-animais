# Tabela de decisão — GET /animais/filtro

Usar massa A–H de DADOS-TESTE-ADO, especie=Cachorro, porte=Medio e adotado conforme coluna. Traço indica parâmetro ausente. Comparar conjuntos de IDs observados, convertidos para aliases, com os conjuntos previstos. Um OR incorreto ou filtro ignorado inclui aliases indevidos nos cruzamentos.

| Variante | especie presente | porte presente | adotado presente | IDs para true | IDs para false |
|---|---|---|---|---|---|
| F01 | Não | Não | Não | A B C D E F G H | — |
| F02 | Sim | Não | Não | A B C D | — |
| F03 | Não | Sim | Não | A B E F | — |
| F04 | Não | Não | Sim | A C E G | B D F H |
| F05 | Sim | Sim | Não | A B | — |
| F06 | Sim | Não | Sim | A C | B D |
| F07 | Não | Sim | Sim | A E | B F |
| F08 | Sim | Sim | Sim | A | B |

Expansões: especie=Inexistente, porte=Medio e adotado=false → conjunto vazio. especie=Cachorro, porte=Inexistente e adotado=true → conjunto vazio. Cada filtro inexistente isolado também deve retornar conjunto vazio no predicado esperado. Caixa mista, acentos, espaços, vazios, repetições e booleanos fora da representação documentada têm caracterização separada. A lista não tem ordem exigida.
