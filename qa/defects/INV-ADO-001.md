# INV-ADO-001 — Causa raiz e plano de confirmação

## Código e tipos

AnimalController.filtrar em AnimalController.java:84–92 recebe especie e porte String e adotado Boolean, todos opcionais, e encaminha valores diretamente a AnimalRepository.filtrar. Sem camada service, trim, COALESCE, LIKE, CONCAT, cast ou SQL nativo. AnimalRepository.java:12–21 usa JPQL parametrizada, AND e guardas IS NULL. Aplica LOWER à coluna e ao parâmetro de cada filtro textual. Animal.java:17–21 mapeia String para character varying nos campos textuais e Boolean para boolean no schema observado. O SQL gerado tem posições 1/2 para espécie, 3/4 para porte e 5/6 para adotado, cada par correspondendo à guarda e ao predicado.

## Investigação

Reutilizado JAR aprovado e conferido por SHA-256, sem recompilação ou alteração de dependências. Docker com imagem PostgreSQL 17 Alpine local, tmpfs, loopback e autenticação TCP sintética. PostgreSQL 17.11, boot 4.1.1, Hibernate 7.4.5.Final, pgJDBC 42.7.13 e perfil qa com configuração externa obrigatória. Usadas propriedades temporárias logging.level.org.hibernate.SQL=DEBUG e logging.level.org.hibernate.orm.jdbc.bind=TRACE. Dois animais sintéticos por HTTP, nove consultas diagnósticas e comparação antes/depois via psql. Sem repetir a execução funcional.

| Entrada | HTTP | Vínculo observado |
|---|---:|---|
| Sem filtros | 500 | Textos JAVA_OBJECT null; booleano BOOLEAN null |
| Só porte | 500 | Espécie JAVA_OBJECT null; porte VARCHAR |
| Só espécie | 500 | Espécie VARCHAR; porte JAVA_OBJECT null |
| Espécie e porte presentes | 200 | Ambos VARCHAR; adotado BOOLEAN null |
| Somente adotado=false | 500 | Textos JAVA_OBJECT null; booleano BOOLEAN false |
| Espécie vazia com porte presente | 200, lista vazia | String vazia VARCHAR |
| Porte vazio com espécie presente | 200, lista vazia | String vazia VARCHAR |
| Espécie literal null e porte presente | 200, lista vazia | Texto literal VARCHAR; query string não carrega null tipado |
| Booleano incompatível com os dois textos presentes | 400 | Nenhum SQL ou binding capturado; rejeição no MVC |

Nos quatro HTTP 500, PostgreSQL devolveu SQLSTATE 42883 e lower(bytea) inexistente. Não houve mutação nos registros. No controle SQL preparado, o nulo varchar funcionou e o nulo bytea reproduziu 42883 mesmo com a guarda IS NULL. A resolução de tipo da função ocorre antes da avaliação da guarda.

### Cadeia da causa raiz

O texto ausente atravessa o controller como null e a consulta o vincula como JAVA_OBJECT no Hibernate. A inspeção dos JARs efetivos com javap -c -p mostra que PostgreSQLDialect.contributeTypes associa JavaObjectType a ObjectNullAsBinaryTypeJdbcType. O doBindNull desse binder chama PreparedStatement.setNull com código -3, Types.VARBINARY. PgPreparedStatement.setNull traduz -3 para OID 17, BYTEA. O PostgreSQL rejeita lower(bytea). Assim, o tipo binário surge no binding JDBC do nulo não tipado como texto; não é o tipo da coluna. O trace mostra o tipo lógico, o bytecode mostra a conversão e os controles SQL confirmam o efeito. A etapa interna de inferência que seleciona JAVA_OBJECT não foi instrumentada além do trace, e o protocolo de fio não foi capturado.

Evidência: [SQL, binds, controles e resultados sanitizados](../evidence/INV-ADO-001/diagnostico-sanitizado.json). Docker e Java temporários encerrados. A colisão de tipos foi demonstrada na combinação de dependências e topologia testadas. A semântica de espaços, acentos, repetição de parâmetros e outros bancos continua fora desse ensaio.

## Prioridade

Severidade alta mantida. P0 mantido como bloqueio do aceite de REQ-ADO-005, alinhado ao plano que prioriza filtros centrais. Restringe operações de leitura documentadas e reproduz em massa sintética; não equivale a incidente de produção ou perda de dados. A prioridade histórica permanece explícita.

## Alternativas de correção

| Alternativa | Complexidade e impacto | Compatibilidade, contrato e regressão | Manutenção e teste |
|---|---|---|---|
| Predicados dinâmicos por Specification/Criteria API | Pequena extensão do repository e montagem dos três critérios | Omite predicados ausentes; preserva AND, LOWER, comparação booleana e resposta 200. Não normalizar vazios ou acentos. Usa APIs JPA e Spring Data já presentes | Recomendado. Simples de verificar por conjuntos de IDs e sem cast acoplado ao banco |
| Tipar explicitamente os parâmetros em implementação de query | Repositório customizado com binding tipado para cada valor e para null | Mantém a forma da consulta, exige cuidado com dupla ocorrência, SQM e APIs Hibernate específicas | Menor alteração de expressão, mais acoplamento e necessidade de teste nas versões reais |
| Ajustar a consulta com casts / SQL nativo | Alteração localizada, com cast explícito das posições relevantes | Pode limitar portabilidade e mudar conversão de vazios ou parâmetros quando troca JPQL por SQL nativo. Confirmar SQL gerado e tipo efetivo | Alternativa viável, mas mais dependente de dialeto e regressão |
| Selecionar métodos de consulta por combinação | Evita nulos, mas exige ramificações e vários métodos | Preserva os casos atuais se cada combinação tiver implementação equivalente; risco de divergência cresce | Baixa manutenção com a evolução dos filtros; testar todas as combinações |

Recomenda-se construir apenas predicados presentes com Specification/Criteria API, mantendo a comparação textual por LOWER e igualdade, Boolean false como valor fornecido e ausência distinta de string vazia. Usar o repositório atual, sem introduzir camada nova ou dependência. Nenhuma alternativa foi aplicada.

## Estratégia para a fase seguinte

1. **Reprodução antes da correção.** Escrever teste de integração com Spring Boot, HTTP em loopback e PostgreSQL descartável, contra fonte original. Com fixture A–H, CT-ADO-016 executa as oito combinações, com true/false onde pertinente. CT-ADO-017 cobre textos sem correspondência isolados e combinados. Exigir HTTP 200, JSON lista e conjuntos exatos por alias. Capturar 500 e SQLSTATE como evidência da falha inicial; não tornar 500 o resultado esperado do teste de contrato. Baseline com mocks ou H2 não valida esse binding.
2. **Confirmação após a correção.** Repetir as mesmas requisições, sem relaxar o oráculo. Validar conjuntos em ambos os textos presentes, no filtro isolado, em nenhuma restrição e em lista vazia. Conferir integridade da massa antes/depois.
3. **Regressão.** Preservar CRUD, 200/204/404, IDs e persistência após reinício. Manter conversão MVC do booleano incompatível conforme baseline. Manter isolamento e fixtures por caso; não depender da ordem SQL ou de IDs fixos.
4. **Caracterização.** Separar casos de vazios, nulos armazenados, literal null, maiúsculas, acentos, espaços e repetição de parâmetros. As decisões de domínio e normalização pendentes continuam fora do aceite.

**Parecer:** GO técnico para implementar os testes de reprodução mediante aprovação. O produto permanece NO-GO até correção, confirmação e regressão.
