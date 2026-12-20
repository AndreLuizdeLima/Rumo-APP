# Exemplos de decomposição

Ilustram o raciocínio, não são roteiros. Adaptar a quantidade e a ordem dos passos ao código, ao risco e aos critérios de aceite; juntar ou dividir passos quando fizer sentido.

## Correção de bug

| Passo | Resultado observável | Verificação |
| --- | --- | --- |
| 1 | Problema reproduzido | Teste que falha pelo motivo relatado |
| 2 | Causa corrigida sem mudar o contrato | Teste focado passa |
| 3 | Casos vizinhos preservados | Testes do módulo + revisão do diff |

Se não for possível reproduzir, registrar a hipótese da causa e como ela foi verificada.

## Nova funcionalidade

| Passo | Resultado observável | Verificação |
| --- | --- | --- |
| 1 | Contrato definido: entradas, saídas e comportamento padrão | Tipos e exemplos de uso |
| 2 | Menor fluxo funcional de ponta a ponta | Teste do caminho principal |
| 3 | Estados e bordas tratados | Testes de vazio, erro e entradas inválidas |
| 4 | Integração com o restante da aplicação | Fluxo executado de verdade |

Preferir um fluxo pequeno e completo a várias camadas sem comportamento demonstrável.

## Refatoração

| Passo | Resultado observável | Verificação |
| --- | --- | --- |
| 1 | Comportamento atual protegido | Testes existentes ou novos cobrindo o que não pode mudar |
| 2 | Novo padrão aplicado em um ponto | Mesmos testes + execução real |
| 3 | Padrão estendido aos demais pontos | Testes do módulo, lint e type-check |
| 4 | Código antigo e sem uso removido | Busca por usos + suíte completa |

Refatoração não muda comportamento nem aparência; qualquer diferença observável é regressão até prova em contrário.

## Atualização de dependência

| Passo | Resultado observável | Verificação |
| --- | --- | --- |
| 1 | Diferenças entre versões conhecidas | Changelog, tipos e uso real no projeto |
| 2 | Versão atualizada sem alterar código | Instalação, testes, type-check e build |
| 3 | Comportamento e aparência preservados | Execução real das áreas que usam a dependência |
| 4 | Recursos novos adotados, se pedidos | Uma área por vez, repetindo o passo 3 |

Desconfiar de caches de build/dev desatualizados quando o erro não bater com o código.

## Integração ou migração de dados

| Passo | Resultado observável | Verificação |
| --- | --- | --- |
| 1 | Formato de origem e destino mapeado | Exemplos reais ou contrato documentado |
| 2 | Conversão isolada e testável | Testes com casos típicos e de borda |
| 3 | Integração em ambiente seguro | Execução fora de produção |
| 4 | Plano de reversão claro | Passo de rollback descrito e, se possível, testado |

Pedir autorização antes de tocar dados reais.

## Performance

| Passo | Resultado observável | Verificação |
| --- | --- | --- |
| 1 | Problema e baseline identificados | Medição ou "baseline indisponível" |
| 2 | Custo dominante isolado | Ferramenta da camada ou hipótese verificável |
| 3 | Menor mudança relevante aplicada | Testes de regressão |
| 4 | Ganho confirmado em condições equivalentes | Baseline vs. candidata |

Seguir [performance](performance.md) nesse caso.

## Granularidade

- **Risco baixo e mudança pequena:** um passo verificável basta.
- **Risco médio:** alguns passos mantendo o código funcional entre eles.
- **Risco alto:** passos menores, checkpoints revisados e autorização para ações irreversíveis.
- **Sem como executar localmente:** validar estaticamente, registrar o que faltou e deixar os comandos para reproduzir.
