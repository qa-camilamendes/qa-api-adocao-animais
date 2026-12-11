# API de Adoção de Animais — Quality Assurance e Test Automation

Estudo de caso de planejamento, automação e regressão em uma API REST acadêmica de cadastro e adoção de animais.

A iniciativa de QA verificou contratos HTTP e persistência no PostgreSQL, investigou uma falha nos filtros opcionais e consolidou uma suíte reproduzível em ambiente descartável. **Na regressão, os 10 casos formais elegíveis passaram. A suíte automatizada manteve 17/17 verificações aprovadas.**

## Contribuições de QA

- Planejamento e execução de testes de API REST, gestão de defeitos, rastreabilidade e evidências.
- Investigação de causa raiz com Hibernate, JDBC e PostgreSQL, seguida de RED–GREEN, reteste e regressão.
- Automação de integração em Java e JUnit e isolamento dos testes com Docker e PowerShell.

## Autoria

**Projeto acadêmico.** Desenvolvido em grupo por Camila Mendes e Gabriel Santos Inácio. O commit acadêmico de referência registra Gabriel como autor.

**Contribuição posterior.** Camila Mendes conduziu a etapa de QA. A investigação e a correção pontual do filtro integram esse ciclo.

## Tecnologias

**Aplicação** — Java, Spring Boot, Spring Data JPA, Hibernate e PostgreSQL. O alvo de compilação é Java 17.

**Testes e ambiente** — JUnit Jupiter, HTTP e JDBC reais, Maven, Docker Desktop, PowerShell e Git. A execução foi validada com JDK 21.0.11.

O Apache Maven Wrapper mantém seus próprios avisos de [licença](third-party/maven-wrapper/LICENSE) e [atribuição](third-party/maven-wrapper/NOTICE).

## Resultados de qualidade

| Indicador | Resultado |
|---|---|
| Casos formais | 13 planejados · 10 elegíveis executados · 10 aprovados · 0 reprovados · 3 bloqueados |
| Execução | 10/10 elegíveis (100%) · 10/13 planejados (76,92%) |
| Aprovação entre resultados conclusivos | 10/10 (100%) |
| Requisitos | 6 exercitados · 3 integralmente aprovados no escopo planejado · 3 parcialmente validados |
| Automação | 17/17 verificações · 1 teste de contexto e 16 variantes de filtros |
| Defeitos | 1 corrigido e validado em regressão |

Os indicadores funcionais vêm do EXEC-ADO-002. As variantes automatizadas, as caracterizações e as repetições da mesma suíte têm contagens próprias. [Regressão funcional](qa/test-execution/EXEC-ADO-002.md) · [Validação da suíte em MAINT-ADO-001](qa/evidence/MAINT-ADO-001/RELATORIO-MAINT.md)

## Estratégia de testes

O planejamento priorizou requisitos e riscos. Foram usadas partições de equivalência, análise de valores-limite, tabela de decisão para filtros e cenários de integração, incluindo persistência após reiniciar a aplicação. As chamadas HTTP verificaram status, JSON e conjuntos de IDs. Consultas independentes no PostgreSQL confirmaram persistência e integridade. Caracterizações exploratórias registraram comportamentos sem formalizar regras pendentes. [Plano de testes](qa/test-plan/QA-ADO-001.md) · [Catálogo](qa/test-cases/CATALOGO-ADO.md) · [Matriz](qa/traceability/MATRIZ-ADO.md)

## Estudo de caso · BUG-ADO-001

**Sintoma.** Consultas a `GET /animais/filtro` devolviam HTTP 500 em combinações válidas, como a busca por espécie sem informar porte. A falha afetava filtros isolados, combinados e consultas sem correspondência.

**Causa confirmada.** Na consulta original, o Hibernate vinculava parâmetros textuais ausentes por JDBC como valores binários. O PostgreSQL recebia `BYTEA` e rejeitava `LOWER(bytea)` com SQLSTATE `42883`. A investigação correlacionou a resposta HTTP, os tipos vinculados e controles executados no banco. [Registro do defeito](qa/defects/BUG-ADO-001.md) · [Investigação](qa/defects/INV-ADO-001.md)

**Correção.** A consulta passou a usar `Specification` e Criteria API para incluir somente os filtros presentes. Foram mantidos `AND`, comparação textual com `LOWER` e igualdade booleana, incluindo `false` como valor informado. Os testes verificaram HTTP 200, cardinalidade, IDs sem duplicidade e integridade dos registros.

| Etapa | Aprovados | Reprovados |
|---|---:|---:|
| RED | 5 | 11 |
| GREEN | 16 | 0 |
| Regressão | 16 | 0 |

**As 11 variantes inicialmente reprovadas passaram após a correção, sem alteração dos cenários ou das asserções.**

São 16 variantes automatizadas de dois casos formais, CT-ADO-016 e CT-ADO-017. O teste histórico `FiltrosRedTest` passou a se chamar `AnimalFiltrosIntegrationTest`. A comparação normalizada por nome confirmou a preservação dos cenários e das asserções. [RED](qa/evidence/RED-ADO-001/RELATORIO-RED.md) · [GREEN](qa/evidence/GREEN-ADO-001/RELATORIO-GREEN.md) · [Regressão](qa/test-execution/EXEC-ADO-002.md) · [Teste permanente](src/test/java/br/unipar/backend/apiadocaoanimais/AnimalFiltrosIntegrationTest.java)

## Quick Start · executar os testes

Use Windows PowerShell 5.1, Docker Desktop em modo Linux com daemon local e JDK 21.0.11, a configuração validada com PostgreSQL 17.11. O roteiro exige pelo menos JDK 17 na precondição. Execute da raiz:

```powershell
powershell.exe -NoProfile -File .\qa\Run-Tests.ps1
```

O roteiro cria um PostgreSQL descartável com credenciais sintéticas e porta dinâmica em loopback, comprova a identidade do banco antes da suíte, protege contra um datasource indevido e remove seus recursos ao terminar. Resultado esperado: **17/17, exit 0**.

O Maven Central fornece a distribuição do Wrapper e dependências ausentes. A obtenção da imagem PostgreSQL depende separadamente do registro Docker. A validação usou uma imagem local. [Guia completo, cache dedicado e modo offline](qa/test-plan/EXECUCAO-AUTOMATIZADA-ADO.md)

## Navegação

| Artefato | Finalidade | Link |
|---|---|---|
| Planejamento e catálogo | Riscos, técnicas e resultados esperados | [Plano](qa/test-plan/QA-ADO-001.md) · [Casos](qa/test-cases/CATALOGO-ADO.md) |
| Rastreabilidade | Requisitos, testes, estados e evidências | [Matriz](qa/traceability/MATRIZ-ADO.md) |
| Execução funcional | Falhas iniciais, reteste e regressão | [EXEC-ADO-001](qa/test-execution/EXEC-ADO-001.md) · [EXEC-ADO-002](qa/test-execution/EXEC-ADO-002.md) |
| Defeito e automação | Causa raiz, RED–GREEN e execução segura | [BUG-ADO-001](qa/defects/BUG-ADO-001.md) · [Índice de QA](qa/README.md) |

```text
src/
├── main/          API REST e persistência
└── test/          integração HTTP e proteção do datasource
qa/
├── test-plan/     estratégia e execução automatizada
├── test-cases/    catálogo, massa e tabela de decisão
├── test-execution/ execução funcional e regressão
├── traceability/  matriz de requisitos
├── defects/       defeito e investigação
└── evidence/      resultados por etapa
```

## Limites do escopo

O **GO técnico** se aplica ao escopo validado. CT-ADO-008 aguarda decisões de obrigatoriedade, idade e domínio. CT-ADO-013 depende de regras de transição de adoção, omissão e `null`. CT-ADO-015 depende da política de retenção e exclusão concorrente.

O roteiro permanente foi validado no Windows. A execução pela interface da IDE e outros sistemas operacionais seguem fora do escopo validado. Os avisos de CDS e `open-in-view` permanecem registrados. [Manutenibilidade](qa/evidence/MAINT-ADO-001/RELATORIO-MAINT.md) · [Central de QA](qa/README.md)
