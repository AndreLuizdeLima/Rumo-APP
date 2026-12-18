# Performance orientada por evidência

Ler somente quando houver pedido explícito de otimização, profiling ou benchmark, hot path, grande volume ou regressão observada.

## Fluxo

1. **Definir problema e escopo:** caminho a otimizar, sintoma, invariantes, perfis reais de entrada e metas existentes. Não inventar metas; declarar hipóteses.
2. **Estabelecer baseline:** preservar a versão original e procurar métricas, logs, traces, planos de consulta ou benchmarks. Se não houver como medir, registrar "baseline indisponível".
3. **Encontrar o custo dominante** com a ferramenta da camada (profiler, network, `EXPLAIN`, tracing) e formular uma hipótese verificável antes de editar.
4. **Comparar candidatas:** ao menos a atual e a principal alternativa plausível, avaliando crescimento, pior caso, memória, I/O, consistência e manutenção. Descartar micro-otimizações de baixo valor.
5. **Implementar a menor mudança útil**, preferindo ganhos estruturais: menos trabalho, round-trips e materializações. Não adicionar cache sem invalidação nem concorrência sem limite.
6. **Provar a correção antes da performance:** testes de contrato, vazios, volumes grandes, limites e concorrência; usar a versão original como oráculo quando possível.
7. **Medir em condições equivalentes:** mesmos dados, ambiente e configuração, várias repetições, aquecimento simétrico e métricas de cauda quando a experiência depender delas.
8. **Decidir por restrições:** aceitar ganho relevante que preserve invariantes e não cause regressão inaceitável; investigar resultado instável; reverter o que falhar ou não compensar.
9. **Parar** quando as metas forem atendidas e ganhos adicionais não se justificarem.

## Hipóteses por camada

- **Frontend:** separar rede, JavaScript, layout/paint e renders; considerar code splitting, virtualização justificada e memoização seletiva; não aumentar bundle ou latência inicial.
- **Dados remotos:** requisições duplicadas, cascatas, payloads grandes, `staleTime`/invalidação do React Query e paginação.
- **Algoritmos e coleções:** buscas lineares repetidas, ordenações recorrentes, cópias e alocações; considerar o pior caso quando ele importar.
- **Banco:** N+1, scans, cardinalidade, projeções, paginação, índices (que também custam escrita) e locks.
- **Backend e rede:** CPU vs. espera de I/O, batching, timeouts, pools e serialização; cache só com chave, TTL, limite de memória e comportamento em falha definidos.
- **Jobs e concorrência:** materializações grandes, filas sem limite, ausência de backpressure, idempotência e race conditions antes de aumentar paralelismo.

## Medição

- Começar por uma pergunta específica: "reduz o tempo de abertura da tela com 5 mil linhas?".
- Definir métrica principal e métricas de proteção (erros, memória, CPU, p99).
- Não executar carga em produção ou infraestrutura compartilhada sem autorização.
- Uma execução ou diferença dentro do ruído não comprova ganho. Não extrapolar além do cenário medido.
- Percentual só com a mesma métrica e cenário: menor é melhor `(baseline − candidata) / baseline × 100%`; throughput `(candidata − baseline) / baseline × 100%`.

## Relato

| Item | Conteúdo |
| --- | --- |
| Gargalo e objetivo | O que limitava e qual critério importava |
| Decisão | Solução adotada e alternativa considerada |
| Validação | Testes, ambiente e baseline vs. candidata com unidade e N |
| Trade-offs | Memória, manutenção, risco e cenários não avaliados |

Sem medição: **"Não medido; melhoria esperada por análise"**.
