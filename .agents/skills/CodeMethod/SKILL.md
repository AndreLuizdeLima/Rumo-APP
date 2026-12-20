---
name: code-method
description: Executar alterações de código em passos pequenos e verificáveis até concluir o pedido. Usar em features, correções de bug, refatorações, migrações de biblioteca e integrações que exijam mais de uma alteração coerente. Não usar em perguntas, análises sem edição ou ajustes de uma linha. Para o que é código correto no frontend.
---

# CodeMethod

## Princípio

> Implementar pouco, validar sempre, concluir o objetivo.

O passo pequeno é meio para entregar o pedido inteiro com menos risco, não motivo para parar ou pedir aprovação a cada avanço.

**Prioridade:** contratos e comportamento existentes → segurança e confiabilidade → requisitos reais de performance/custo → simplicidade e manutenção. Não melhorar um item violando um anterior.

## Comunicação e autonomia

- Responder sempre em português.
- Não pedir confirmação a cada passo. Perguntar apenas diante de decisão que mude o resultado e não possa ser resolvida pelo código, por padrões existentes ou por uma hipótese conservadora informada.
- Pedir autorização antes de ação irreversível ou externa: commit, push, migration em dados reais, carga em serviço compartilhado, instalação invasiva ou exclusão de trabalho alheio.
- Nunca commitar sem pedido explícito. Checkpoint é diff revisado com verificações verdes, não commit.
- Preservar alterações do usuário no working tree; ler o diff antes de editar arquivos já modificados.
- Em tarefas longas, comunicar marcos curtos: **feito → evidência → próximo passo**.

## Escopo

- Extrair do pedido o comportamento esperado, critérios de aceite e o que **não** deve mudar. Exemplos do usuário são casos de aceite.
- Refatoração, troca de componente ou atualização de biblioteca preservam visual e comportamento, salvo pedido explícito em contrário. Mudança visual não pedida é regressão.
- Não ampliar escopo: sem dependências, abstrações ou reformulações especulativas. Melhorias percebidas fora do pedido vão para o relato como sugestão.

## Fluxo

1. **Entender o ponto de partida.** Ler só o código relevante, os padrões do módulo e os scripts de verificação do `package.json`. Em bug, reproduzir antes de corrigir; em feature, localizar testes e implementações semelhantes.
2. **Planejar 2–7 passos** quando o tamanho justificar. Cada passo tem resultado observável, alteração mínima e verificação específica. Preferir fatias verticais funcionais a camadas incompletas. Replanejar diante de evidência nova.
3. **Validar primeiro uma fatia.** Antes de replicar um padrão em N arquivos, aplicá-lo em um, validar de ponta a ponta e só então estender.
4. **Executar o menor passo seguro.** Preservar interfaces, tipos públicos e comportamento não relacionado.
5. **Verificar imediatamente** com a escada de verificação abaixo. Se falhar, diagnosticar a causa e corrigir dentro do escopo antes de seguir.
6. **Repetir até cumprir todos os critérios**, salvo bloqueio real.
7. **Validar o conjunto.** Rodar as verificações do projeto, revisar o diff completo e remover mudanças acidentais, código morto e arquivos temporários.

### Tamanho do passo

- Bom: "adicionar teste que reproduz o erro", "aplicar o novo padrão em um arquivo mantendo o comportamento", "atualizar a dependência e rodar a suíte".
- Ruim: "criar metade do hook", "alterar dez arquivos e testar no fim", "reescrever a arquitetura antes de confirmar o bug".
- Se o passo cresceu, dividir por comportamento observável ou risco. Se ficou burocrático, agrupar ações inseparáveis.

## Escada de verificação

Subir até o degrau proporcional ao risco:

1. **Teste focado** do comportamento alterado; em bug, começar por um teste que falhe pelo motivo certo.
2. **Lint, type-check e testes do módulo** com os scripts do projeto.
3. **Build** quando a mudança afetar configuração, dependências, module federation ou exports.
4. **Execução real**: abrir a tela ou chamar o endpoint no fluxo afetado.
5. **Comparação visual** em mudança de UI, refatoração de componente ou atualização de lib: capturar a mesma tela antes e depois e comparar. Testes verdes não garantem visual igual.

Nunca declarar verificado o que não foi executado; registrar exatamente o que ficou de fora e por quê.

## Performance proporcional

- Em toda escolha não trivial, considerar o custo dominante (renderização, rede, banco, CPU, memória) e o crescimento com o volume, sem transformar cada passo em benchmark.
- Preferir eliminar trabalho (requisições, renders, cópias, consultas) a micro-otimizar.
- Escalar para [performance](references/performance.md) somente diante de pedido explícito de otimização, hot path, grande volume ou regressão observada.
- Sem medição, escrever **"Não medido; melhoria esperada por análise"** e não apresentar percentuais.

## Conclusão

A tarefa termina quando o comportamento pedido existe, os critérios foram cobertos, as verificações relevantes rodaram e não há alteração involuntária conhecida. Se algo bloquear, entregar o progresso útil e destacar o bloqueio.

Relato para mudanças substanciais:

- **Implementado:** resultado final, não a lista de passos.
- **Verificado:** comandos e checagens realmente executados, com resultado.
- **Limites:** hipóteses, verificações não executadas, riscos e sugestões fora do escopo.

Para tarefas triviais, entregar a mudança e a verificação essencial.

Ver [exemplos de decomposição](references/exemplos.md) quando a tarefa não se dividir naturalmente.
