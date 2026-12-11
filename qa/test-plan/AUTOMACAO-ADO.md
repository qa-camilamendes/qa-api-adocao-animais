# Automação de reprodução — REQ-ADO-005

FiltrosRedTest usa JUnit parametrizado e Spring Boot Test para subir a aplicação real em 127.0.0.1 com porta efêmera. Verifica o PostgreSQL 17.11 por JDBC antes da inicialização do contexto, usa massa sintética A–H, compara todos os campos persistidos e limpa massa em cada invocação. A aplicação recebe HTTP por HttpClient. A topologia evita substitutos que eliminem a tipagem observada.

O procedimento hist?rico RED usou configura??o externa obrigat?ria, PostgreSQL 17.11 em loopback, cache dedicado e massa sint?tica. O or?culo exigia HTTP 200 antes da corre??o. Para reproduzir a su?te atual, use o roteiro permanente descrito no guia abaixo.

[Resultado e matriz RED](../evidence/RED-ADO-001/RELATORIO-RED.md). As oito combinações e quatro cenários sem correspondência vêm do catálogo. As caracterizações de caixa, acentos, vazios e parâmetros repetidos continuam fora desta seleção.


## Confirmação GREEN

Executada a suíte integral offline com trace SQL externo em PostgreSQL 17.11 descartável. FiltrosRedTest 16/16 e contextLoads 1/1. O nome e os bytes do teste permanecem os mesmos. [Comandos e resultados](../evidence/GREEN-ADO-001/RELATORIO-GREEN.md).


## Regressão EXEC-ADO-002

Dois builds limpos reproduzíveis com suíte integral 17/17 por build. O roteiro HTTP foi temporário e mantém contagem separada dos 16 parâmetros do FiltrosRedTest. [Execução](../test-execution/EXEC-ADO-002.md).


Entrada permanente em [Execução automatizada](EXECUCAO-AUTOMATIZADA-ADO.md). [AUTO-ADO-001](../evidence/AUTO-ADO-001/RELATORIO-AUTO.md) registra isolamento, proteção contra execução direta e execuções independentes 17/17.


### Nome operacional atual. Use AnimalFiltrosIntegrationTest, anteriormente FiltrosRedTest. O roteiro executa a suíte inteira e o nome antigo permanece nos registros históricos. Mockito recebe agente explícito apenas nas execuções do Surefire. [MAINT-ADO-001](../evidence/MAINT-ADO-001/RELATORIO-MAINT.md).
