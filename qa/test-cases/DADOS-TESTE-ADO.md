# Massa sintética ADO

A até H são aliases dos IDs gerados pelo POST e registrados por cenário. Todos podem usar idade 2 e nomes exclusivos de teste. Cachorro e Medio constam no README; Gato e Pequeno são valores experimentais, sem afirmar domínio fechado.

| Alias | especie | porte | adotado |
|---|---|---|---|
| A | Cachorro | Medio | true |
| B | Cachorro | Medio | false |
| C | Cachorro | Pequeno | true |
| D | Cachorro | Pequeno | false |
| E | Gato | Medio | true |
| F | Gato | Medio | false |
| G | Gato | Pequeno | true |
| H | Gato | Pequeno | false |

Para filtros textuais, usar massa separada com Cão, Cao, valor vazio, texto com espaços, variação de caixa e, após caracterizar aceitação, registros nulos. Para consulta sem resultado, escolher valor sintético ausente da massa. Em qualquer combinação de escrita, iniciar com estado conhecido, anotar IDs, comparar o estado persistido e limpar apenas o banco descartável. Nunca reutilizar IDs de outra rodada. Em persistência, preparar caso isolado com schema preservado apenas entre os dois processos HTTP.
