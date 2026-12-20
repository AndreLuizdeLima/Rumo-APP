# Prompt: app mobile Rumo em Flutter

> Documento para o Claude CLI executar no repositório `Rumo-App`, de uma vez só.
> Leia o documento inteiro antes de começar. Execute as etapas da seção 10 em sequência, sem parar para pedir confirmação entre elas.
> O Andre vai testar o app no simulador iOS ao final. Ele está aprendendo Flutter: escreva código simples, com nomes em português para o domínio e comentários curtos onde a ideia não for óbvia.

## 0. Contexto e decisões já tomadas

- **Rumo** é um app de finanças pessoais. O backend está em `backend/` (NestJS 12, TypeORM, Postgres 17). Leia `backend/docs/arquitetura.md` primeiro. O front admin está em `admin/` (React, MVVM) e não deve ser alterado.
- **Referência visual e de comportamento:** o protótipo navegável em `docs/app/prototipo.html`. Abra o arquivo e leia o HTML/JS: telas, textos, validações, mensagens de erro, toasts e fluxos do app devem seguir o protótipo. Ignore o painel lateral de roteiro (casos de uso e decisões), que é só documentação.
- **Documentos de apoio em `docs/app/`** (leia antes de começar):
  - `historias-e-casos-de-uso.md`: histórias de usuário, casos de uso UC01–UC06, regras de negócio e requisitos não funcionais da v1.
  - `plano-stack-app-flutter.md`: plano de stack e arquitetura aprovado, com a explicação de cada escolha.
  - `prototipo.html`: o protótipo navegável (abra no navegador para ver as telas; leia o código para textos e validações).
  - Se algum deles contradisser este prompt, este prompt manda.
- **Escopo da v1:** cadastro e login; várias carteiras (banco opcional); tipos de despesa e de receita em nível único (sem subtipos), editáveis no Perfil e criáveis no meio do lançamento; lançamento de entrada e saída que muda o saldo na hora; transferência entre carteiras; editar e excluir lançamento; aba Resultados (mini dashboard do mês); tema claro/escuro/sistema no Perfil.
- **Fora da v1:** recuperar senha, data futura em lançamento, offline/sincronização, filtros, orçamento, resumo mensal por e-mail.

### Decisões fechadas pelo Andre

| Ponto | Decisão |
| --- | --- |
| Estado | `ChangeNotifier` + `provider` (MVVM do guia oficial do Flutter) |
| Plataformas | Android e iOS no mesmo código; testes no simulador iOS |
| Identificador | `com.rumo.app` (iOS bundle id e Android applicationId/namespace) |
| Tema | Claro, Escuro e Sistema, escolhido em Perfil › Aparência; padrão = Sistema; salvo no aparelho |
| Entrega | Um único processo; teste no simulador ao final |

### Vocabulário app ↔ backend

| No app (o que o usuário vê) | No backend |
| --- | --- |
| Carteira | `Conta` (`/contas`) |
| Tipo (de despesa ou de receita) | `Categoria` (`/categorias`), `DESPESA` ou `RECEITA` |
| Lançamento (entrada, saída, transferência) | `Transacao` (`/transacoes`), `ENTRADA`, `SAIDA`, `TRANSFERENCIA` |
| (invisível) | `Carteira` do backend: uma por usuário, só serve para o header `X-Carteira-Id` |

Nunca mostre a palavra "conta" ou "categoria" na interface.

## 1. Etapa de backend (faça antes do app)

O app depende destes ajustes, já decididos. Siga os padrões do backend (migrations TypeORM em `backend/src/database/migrations`, DTOs com class-validator, testes `.spec.ts`).

1. **Banco opcional na carteira:** adicione `bancoCodigo` (texto curto, opcional) e `bancoNome` (texto até 100, opcional) na entidade `Conta`, numa migration nova (não edite as existentes). Aceite os dois em `CriarContaDto` e `AtualizarContaDto` (aceitando `null` no update) e devolva nas respostas. O usuário pode digitar um nome de banco livre sem código (o protótipo tem "Usar … como nome do banco").
2. **Tipos padrão do cadastro:** em `backend/src/modules/financeiro/operacoes/implantacao-carteira.service.ts`, troque a lista atual (10 de despesa com subtipos + 4 de receita) por 6 tipos sem filhos: despesa = Alimentação, Moradia, Transporte; receita = Salário, Freelance, Rendimentos. Mantenha ícones e cores coerentes com os atuais. A conta "Dinheiro" criada no cadastro continua.
   Se a migration `DadosIniciais` também semeia esses tipos, ajuste numa migration nova, sem apagar dados de usuários existentes.
3. **Tipos em nível único:** recuse `categoriaPaiId` em `CriarCategoriaDto` e `AtualizarCategoriaDto` (400 com mensagem em português). Não remova a coluna.
4. Atualize os testes afetados e rode `npm run lint` e `npm test` em `backend/` até passarem.

## 2. Contrato do backend que o app usa

Confirme cada formato lendo controllers, DTOs, services e entidades em `backend/src` antes de escrever os modelos Dart. Não há Swagger e não há prefixo global de rota. Porta local: 3000.

| Área | Endpoints |
| --- | --- |
| Auth | `POST /auth/cadastro` {nome, email, password} e `POST /auth/login` {email, password} → {accessToken, refreshToken}; `POST /auth/refresh` {refreshToken} → {accessToken} |
| Carteira do backend | `GET /carteiras` (só JWT) → lista com `id`; use a primeira como `X-Carteira-Id` |
| Usuário | `GET /usuarios/me`, `PATCH /usuarios/me` {nome}, `POST /usuarios/me/senha` {senhaAtual, novaSenha}, `DELETE /usuarios/me` {senha} |
| Carteiras (contas) | `GET /contas`, `GET /contas/saldos`, `GET /contas/:id`, `POST /contas`, `PATCH /contas/:id`, `DELETE /contas/:id` |
| Tipos (categorias) | `GET/POST /categorias`, `GET/PATCH/DELETE /categorias/:id` |
| Lançamentos | `GET /transacoes` (paginado: `page`, `limit` ≤ 100, `dataInicial`, `dataFinal`, `tipo`, `contaId`, `categoriaId`, `busca`), `GET/PATCH/DELETE /transacoes/:id`, `POST /transacoes` |

Regras que o app precisa respeitar:

- Rotas financeiras exigem `Authorization: Bearer <access>` e `X-Carteira-Id`.
- Access token dura 15 min, refresh 30 dias, sem revogação no servidor. "Sair" só apaga a sessão do aparelho.
- **Dinheiro** trafega como texto decimal com ponto e até 2 casas (`"1234.56"`), sempre positivo; o sentido vem do tipo. No app, use uma classe `Dinheiro` com centavos em `int`. Nunca `double`.
- **Datas** de lançamento são `AAAA-MM-DD`, nunca futuras (o backend recusa).
- `ENTRADA` exige só `contaDestinoId`; `SAIDA` só `contaOrigemId`; `TRANSFERENCIA` exige as duas, diferentes, e sem categoria. Entrada e saída manuais exigem categoria do tipo compatível (ENTRADA → RECEITA, SAIDA → DESPESA).
- Criação aceita `id` gerado pelo cliente (UUID v4) e é idempotente: gere o id quando o formulário abre e reutilize em reenvios.
- `PATCH` de conta, categoria e transação aceita `If-Unmodified-Since` (data da última versão lida). Envie sempre; em 409/412, avise "Este item mudou em outro lugar. Recarregamos para você." e recarregue.
- `saldoInicial` em `POST /contas` gera uma transação `SALDO_INICIAL` quando maior que zero. No app, o campo "Saldo atual" aceita só zero ou positivo na v1.
- Erros seguem o formato padrão do NestJS (`message` string ou lista). Converta para português num único tradutor, como `admin/src/lib/erros.ts`.

## 3. Identidade visual

Siga o protótipo. Tokens extraídos dele:

| Token | Claro | Uso |
| --- | --- | --- |
| navy | `#1E293B` | topo escuro das telas Boas-vindas, Carteiras e detalhe da carteira; botões primários |
| navy2 / ink | `#0F172A` | texto principal |
| amber | `#F59E0B` (fundo suave `#FEF3C7`) | destaque da marca, FAB |
| bg | `#F8FAFC` | fundo das telas |
| card | `#FFFFFF` | cartões |
| line | `#E2E8F0` | bordas e divisores |
| mut | `#64748B` | texto secundário |
| green | `#15803D` | entradas |
| red | `#DC2626` | saídas, erros |

- Fonte **Plus Jakarta Sans** (`google_fonts`). Raios: 14–16 nos cartões e folhas, 10–12 em campos e botões.
- Ícones: os `Icons` do Material embutidos no Flutter, escolhendo os equivalentes aos do protótipo.
- Logos em `assets/brand/` e `assets/icon.png`; use `rumo-app-white-full-new.png` sobre o navy e `rumo-app-color-full-new.png` sobre fundo claro. Gere o ícone do app a partir de `assets/icon.png` com `flutter_launcher_icons`.
- **Tema escuro:** use os tokens escuros do protótipo, definidos no CSS na regra `.screen.dk` (os claros ficam em `.screen`). Copie os valores exatos de lá para `tema_escuro.dart`. Confira contraste AA nos textos.
- Todo o tema fica em `lib/ui/core/tema/` (`cores.dart`, `tema_claro.dart`, `tema_escuro.dart`), usando `ThemeData` + `ColorScheme` + um `ThemeExtension` para cores extras (entrada, saída, navy). Nenhuma tela usa cor fixa.

## 4. Stack

Crie o projeto com o Flutter stable mais recente instalado e use a versão mais recente de cada pacote compatível com ele.

| Pacote | Uso |
| --- | --- |
| `provider` | injeção de dependências e ViewModels (`ChangeNotifier`) |
| `go_router` | rotas, abas com `StatefulShellRoute`, redirect de sessão |
| `dio` | HTTP com interceptors |
| `flutter_secure_storage` | tokens e id da carteira do backend |
| `shared_preferences` | preferência de tema |
| `intl` + `flutter_localizations` | pt-BR, `R$`, datas |
| `uuid` | ids de criação |
| `fl_chart` | gráficos da aba Resultados |
| `google_fonts` | Plus Jakarta Sans |
| dev: `flutter_lints`, `mocktail`, `flutter_launcher_icons` | lint, testes, ícone |

Não use Riverpod, Bloc, GetX, freezed, json_serializable, build_runner, nem banco local. Modelos com `fromJson`/`toJson` escritos à mão.

## 5. Estrutura do projeto `app/`

Crie com `flutter create --org com.rumo --project-name rumo --platforms ios,android app` e depois ajuste o identificador para `com.rumo.app` (iOS `PRODUCT_BUNDLE_IDENTIFIER` em todas as configurações; Android `namespace`, `applicationId` e a pasta/pacote da `MainActivity`). Nome exibido: "Rumo". Orientação só retrato.

```text
app/
  pubspec.yaml
  analysis_options.yaml        flutter_lints
  env/dev.json                 {"API_URL": "http://localhost:3000"}
  env/dev.android.json         {"API_URL": "http://10.0.2.2:3000"}
  env/prod.example.json
  assets/brand/                cópia dos logos de /assets
  README.md                    como rodar (seção 11), em português
  lib/
    main.dart                  carrega env, prefs e sessão; runApp
    app.dart                   MaterialApp.router, temas, pt-BR
    config/
      env.dart                 String.fromEnvironment('API_URL')
      dependencias.dart        MultiProvider com services e repositories
    routing/
      rotas.dart               constantes de caminho
      router.dart              GoRouter + redirect
    domain/models/
      usuario.dart, carteira.dart, tipo.dart, lancamento.dart,
      resumo_mes.dart, dinheiro.dart, preferencia_tema.dart
    data/
      services/
        api_client.dart        Dio + interceptors
        sessao_storage.dart    secure storage
        preferencias_storage.dart
        api/                   conversão JSON ↔ modelos, por recurso
      repositories/
        auth_repository.dart, carteiras_repository.dart,
        tipos_repository.dart, lancamentos_repository.dart,
        resultados_repository.dart, perfil_repository.dart,
        tema_repository.dart
    ui/
      core/tema/               cores, temas, extensões
      core/widgets/            campo_valor, botao_primario, folha (bottom sheet),
                               estado_vazio, erro_com_retry, toast, seletor_carteira
      shell/                   scaffold com barra inferior + FAB
      auth/                    boas_vindas, login, cadastro (screen + viewmodel)
      carteiras/               carteiras (home), carteira_detalhe, carteira_form,
                               widgets/ (card_carteira, folha_banco...)
      lancamento/              lancamento_form (entrada/saída/transferência),
                               widgets/ (folha_detalhe_lancamento, folha_escolher_tipo, folha_novo_tipo)
      resultados/              resultados (screen + viewmodel), widgets/ (graficos)
      perfil/                  perfil, tipos, widgets/ (folha_aparencia, folha_excluir_conta)
    utils/
      result.dart              sealed class Result<T> { Ok, Erro }
      formatadores.dart        moeda, datas, nome do mês
      erros.dart               tradução de erros da API
  test/                        espelha lib/
    fakes/                     repositórios falsos
```

Regras de MVVM:

- Cada tela é um par `*_screen.dart` (View) + `*_viewmodel.dart` (`ChangeNotifier`). A View só desenha e repassa eventos; a ViewModel guarda estado (`carregando`, `erro`, dados) e chama repositórios.
- ViewModels recebem repositórios pelo construtor e são criadas na rota (`ChangeNotifierProvider`), não globais.
- Repositórios devolvem `Result<T>` e nunca lançam exceção para a UI. Services só fazem I/O.
- Os repositórios que mudam saldo (`lancamentos`, `carteiras`) notificam um sinal compartilhado (ex.: um `ChangeNotifier` `SaldosAlterados`) que as ViewModels de Carteiras, detalhe e Resultados escutam para recarregar. O saldo novo aparece ao voltar, sem puxar para atualizar.

## 6. Sessão, HTTP e tema

- `api_client.dart`: `Dio` com `baseUrl` do env e timeout de 15 s. Interceptor de requisição põe `Authorization` e `X-Carteira-Id`. Interceptor de erro: em 401 de rota que não seja `/auth/*`, faz um único `POST /auth/refresh` (com trava para chamadas simultâneas), salva o novo access token e repete a requisição; se falhar, limpa a sessão e o router leva para Boas-vindas com o aviso "Sua sessão expirou. Entre de novo."
- Após login ou cadastro: salva tokens, chama `GET /carteiras`, salva o id e carrega `GET /usuarios/me`.
- Sem internet ou timeout: mensagem "Sem conexão. Verifique a internet e tente de novo." com botão Tentar de novo.
- `router.dart`: um `redirect` único. Sem sessão → `/boas-vindas` (permitidos `/login` e `/cadastro`). Com sessão → telas de auth vão para `/carteiras`. O router escuta o estado de sessão (`refreshListenable`).
- Tema: `tema_repository` lê e grava `claro | escuro | sistema` em `shared_preferences`; `app.dart` usa `themeMode`. Padrão `sistema`. A troca vale na hora.
- iOS: em `ios/Runner/Info.plist`, adicione `NSAppTransportSecurity` → `NSAllowsLocalNetworking = true` para o HTTP local funcionar no simulador. Android: `usesCleartextTraffic` só no manifest de `debug`.

## 7. Telas

Rotas e comportamento. Textos, validações e toasts exatamente como no protótipo, salvo onde indicado.

| Rota | Tela | Notas |
| --- | --- | --- |
| `/boas-vindas` | Boas-vindas (`welcome`) | Fundo navy, logo, "Seu dinheiro com direção.", botões Criar conta / Entrar |
| `/cadastro` | Cadastro (`signup`) | nome ≤ 100, e-mail válido, senha ≥ 8; 409 → "Este e-mail já está cadastrado." com link para entrar |
| `/cadastro/primeira-carteira` | Primeira carteira (`firstWallet`) | Mesmo formulário de carteira com o cabeçalho "Crie sua primeira carteira". O cadastro já cria "Dinheiro"; esta tela cria uma carteira adicional e tem a opção de pular para `/carteiras` |
| `/login` | Login | 401 → "E-mail ou senha inválidos."; 429 → "Muitas tentativas. Aguarde um minuto e tente de novo." |
| `/carteiras` | Aba Carteiras (`home`) | Topo navy com saudação e saldo total (soma das carteiras com `incluirNoSaldoTotal`), sem contagem de carteiras; lista de cards com cor, banco e saldo; botão nova carteira; carteiras arquivadas fora da lista |
| `/carteiras/nova`, `/carteiras/:id/editar` | Formulário de carteira (`walletForm`) | nome, tipo (Corrente, Poupança, Dinheiro, Investimento), banco opcional pela folha `bancoPick` (lista de bancos do protótipo, busca, "Sem banco", nome livre; tipo Dinheiro esconde banco), cor, "Incluir no saldo total", saldo atual (só na criação). Excluir/arquivar como no protótipo |
| `/carteiras/:id` | Detalhe (`wallet`) | Topo navy com nome e saldo; lançamentos da carteira por data (mais novo primeiro), paginação infinita de 20 em 20; toque abre a folha de detalhe (`lancDetail`) com editar e excluir |
| `/lancamento/novo?modo=SAIDA\|ENTRADA\|TRANSFERENCIA`, `/lancamento/:id/editar` | Formulário de lançamento (`lanc`) | Abas Saída / Entrada / Transferência no topo; valor grande com teclado decimal; carteira (pré-seleciona a última usada, guardada em `shared_preferences`); tipo via folha `tipoPick` com "Criar novo tipo" que cria e já seleciona; descrição; data (até hoje). Transferência sem tipo, origem ≠ destino, descrição padrão "Transferência para <destino>". Toast com o novo saldo como no protótipo |
| `/resultados` | Aba Resultados | Ver abaixo |
| `/perfil` | Aba Perfil | Avatar com iniciais, nome, e-mail; itens: Tipos de despesa e receita; **Aparência** (Claro, Escuro, Sistema, como no protótipo); Sair; Excluir minha conta (folha pede senha, `DELETE /usuarios/me`) |
| `/perfil/tipos` | Tipos (`tipos`) | Duas seções (Despesa, Receita); criar, renomear, excluir com confirmação; nome único por sentido, sem diferenciar maiúsculas |

- Barra inferior com Carteiras, Resultados, Perfil e o FAB âmbar "+" que abre `/lancamento/novo` (o protótipo tem o menu de modos no FAB; siga-o).
- **Resultados:** seletor de mês (anterior/próximo, sem passar do mês atual), mês do dia 1 ao último dia. Busque os lançamentos do mês em `GET /transacoes` (todas as páginas, `limit=100`) e calcule no app, **excluindo transferências e saldos iniciais**: Entradas, Saídas, Resultado do mês; "Para onde foi o dinheiro" (gastos por tipo em barras horizontais com valor e %); 3 maiores gastos; e por último o gráfico de barras duplas entradas (verde) x saídas (vermelho) dos 3 meses até o mês escolhido, mês escolhido em destaque e os anteriores mais claros, valores embaixo de cada mês. Estado vazio "Nenhuma entrada ou saída neste mês."
- Estados em toda tela que carrega: carregando (skeleton ou indicador), vazio e erro com Tentar de novo.
- Acessibilidade: `Semantics` nos botões só de ícone, alvos de toque ≥ 48, respeitar o tamanho de fonte do sistema sem quebrar o layout.

## 8. Convenções de código

- Nomes de classes, métodos e arquivos do domínio em português (`CarteirasViewModel`, `salvarLancamento`), arquivos em `snake_case`.
- Widgets pequenos e `const` sempre que possível. Nada de lógica de negócio em `build()`.
- Um arquivo por classe pública. Comentários curtos explicando o "porquê" nos pontos novos para quem está aprendendo (interceptor, redirect, `notifyListeners`).
- Formatação com `dart format`. `flutter analyze` sem avisos.

## 9. Testes

- Unitários: `Dinheiro` (parse de `"1234.5"`, `"0.1"`+`"0.2"`, formatação `R$ 1.234,50`, entrada do usuário `1.250,00`), `Result`, tradutor de erros, conversão JSON de cada modelo, cálculos da aba Resultados (exclui transferência e saldo inicial).
- ViewModels com repositórios falsos: login (sucesso, 401), cadastro (409), formulário de lançamento (validações de cada modo, id reutilizado no reenvio), tipos (nome duplicado), tema (persistência).
- Widget: formulário de lançamento troca de modo; Perfil troca o tema.
- Interceptor de refresh com `Dio` falso: 401 → refresh → repete; refresh falho → sessão limpa.

## 10. Ordem de execução

Faça tudo em sequência, sem parar entre etapas. Ao fim de cada etapa rode `flutter analyze` e os testes daquela etapa, e corrija antes de seguir.

1. Backend (seção 1), com `npm run lint` e `npm test` passando.
2. `flutter create`, identificador, pacotes, env, ícone, tema claro e escuro, `Result`, `Dinheiro`, formatadores.
3. `api_client`, sessão, repositórios de auth e perfil, router com shell e redirect, telas de Boas-vindas, Login e Cadastro.
4. Carteiras: lista com saldo total, formulário com banco, detalhe com lançamentos.
5. Lançamento: formulário dos três modos, folhas de tipo, detalhe, editar e excluir, sinal de saldos.
6. Perfil: tipos, aparência, sair, excluir conta.
7. Resultados com gráficos.
8. Testes da seção 9, `flutter analyze`, `flutter test` completo, `README.md` do app.

## 11. Como o Andre testa ao final

Escreva isto no `app/README.md` e no resumo final da sua resposta:

1. Subir o backend como hoje (`docker compose up -d` na raiz, ou `npm run start:dev` em `backend/`) e conferir `http://localhost:3000/health`.
2. `cd app && flutter pub get`.
3. `open -a Simulator` (ou escolher um iPhone no Xcode) e `flutter run --dart-define-from-file=env/dev.json`.
4. Roteiro: criar conta → ver "Dinheiro" → criar carteira Nubank com saldo → lançar saída com tipo novo criado no meio → transferir → editar e excluir lançamento → ver Resultados → trocar o tema no Perfil → sair e entrar de novo.

No resumo final, liste o que foi feito, o que ficou diferente do protótipo e por quê, e qualquer ajuste de backend além da seção 1.
