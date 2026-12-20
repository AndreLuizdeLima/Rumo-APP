# Rumo: plano de stack e estrutura do app Flutter

19/12/2026 · Andre Luiz de Lima · origem: https://claude.ai/artifact/F4L18zC8MP52LmW5ocCXHh

## Resumo

O app fica numa pasta nova `app/` no monorepo, ao lado de `backend/` e `admin/`. Ele segue **MVVM**, o mesmo padrão do front admin, só que no formato que o próprio time do Flutter recomenda no [guia oficial de arquitetura](https://docs.flutter.dev/app-architecture/guide). A stack é pequena de propósito: poucas bibliotecas, todas populares, para você aprender Flutter sem ter que aprender cinco frameworks junto.

- **Estado e MVVM:** `ChangeNotifier` (já vem no Flutter) + pacote `provider` para entregar as dependências às telas.
- **Navegação:** `go_router`, com redirecionamento automático para o login.
- **HTTP:** `dio`, que renova o token e põe o header da carteira sozinho em toda chamada.
- **Dinheiro:** valores guardados em centavos (número inteiro), nunca `double`.
- **Gráficos da aba Resultados:** `fl_chart`.

Leia na ordem: a seção 2 explica os conceitos de Flutter que o resto usa. A última seção lista o que precisa da sua decisão antes de eu escrever o prompt de construção.

## Conceitos de Flutter em 5 minutos

Se você conhece React, a maior parte vai soar familiar. A tabela traduz os termos.

| Flutter / Dart | O que é | Parecido com, no React |
| --- | --- | --- |
| Widget | Qualquer pedaço da tela: um texto, um botão, uma tela inteira. Tudo é widget. | Componente |
| `StatelessWidget` | Widget que só desenha o que recebe, sem estado próprio. | Componente sem `useState` |
| `StatefulWidget` | Widget com estado local (ex.: o texto de um campo). | Componente com `useState` |
| `build()` | Método que devolve o desenho do widget. Roda de novo quando algo muda. | O `return` do JSX |
| `ChangeNotifier` | Classe que guarda dados e chama `notifyListeners()` quando eles mudam. Vai ser a nossa ViewModel. | Um store/hook que dispara re-render |
| `ListenableBuilder` | Widget que redesenha um trecho da tela quando a ViewModel avisa. | Componente que assina o store |
| `provider` | Pacote que entrega objetos (repositórios, serviços) a qualquer tela abaixo dele. | Context API |
| `Future` / `async` / `await` | Mesma ideia das Promises. | `Promise` |
| `pubspec.yaml` | Lista de dependências e assets do projeto. | `package.json` |
| `flutter pub get` | Baixa as dependências. | `npm install` |
| Hot reload | Aplica a mudança de código no app aberto em menos de 1 segundo, sem perder o estado. | Vite HMR |

Dart tem tipagem forte e *null safety*: uma variável `String` nunca é nula, e `String?` pode ser. O compilador obriga você a tratar o caso nulo, o que evita boa parte dos bugs de “undefined”.

## Stack, pacote por pacote

Cada linha é uma escolha com o motivo. As versões exatas ficam para o prompt de construção, que vai usar a mais recente de cada uma no momento.

| Para quê | Escolha | Por que esta |
| --- | --- | --- |
| SDK | Flutter stable + Dart 3 | Versão estável atual. Um código só gera o app Android e o iOS. |
| ViewModel | `ChangeNotifier` (nativo) | É o que o guia oficial usa. Zero pacote extra e pouco conceito novo. |
| Injeção de dependência | `provider` | Recomendado pelo guia oficial. Entrega repositórios às ViewModels sem variáveis globais. |
| Navegação | `go_router` | Pacote oficial do time Flutter. Rotas por URL (`/carteiras/:id`), barra inferior com abas e redirecionamento para o login num lugar só. |
| HTTP | `dio` | Tem *interceptors*: um trecho de código que roda em toda requisição. Usamos para prôr o token, o `X-Carteira-Id` e renovar o token vencido sem a tela perceber. |
| Guardar o token | `flutter_secure_storage` | Salva no Keychain (iOS) e no Keystore (Android), criptografado. Nunca em texto puro. |
| Datas e moeda | `intl` + `flutter_localizations` | Formata `R$ 1.234,56` e `19 de dez.` em pt-BR. |
| IDs de lançamento | `uuid` | O app gera o id antes de enviar. Se a internet cair e o usuário tocar de novo, o backend reconhece o mesmo id e não duplica o lançamento (o backend já tem essa idempotência). |
| Gráficos | `fl_chart` | Barras de gastos por tipo e barras duplas entradas x saídas da aba Resultados. |
| Fonte | `google_fonts` (Plus Jakarta Sans) | A mesma fonte do protótipo. |
| Testes | `flutter_test` (nativo) + `mocktail` | Testes de ViewModel e de widget, com repositórios falsos. |
| Lint | `flutter_lints` | Regras padrão do Flutter, já vêm no projeto novo. |

**O que ficou de fora, e por quê:**

- **Riverpod e Bloc:** são as alternativas mais famosas para estado. São boas, mas cada uma traz um modo próprio de pensar. Com `ChangeNotifier` você aprende o Flutter “puro” primeiro, e o MVVM fica igual ao do admin.
- **freezed / json\_serializable (geração de código):** economizam digitação, mas exigem rodar `build_runner` e geram arquivos que confundem quem está começando. A v1 tem cerca de 6 modelos, então escrevemos o `fromJson` à mão.
- **Banco local (Drift, Hive):** offline ficou fora da v1. O app sempre lê do backend.

## Arquitetura MVVM em camadas

O app tem quatro camadas, e cada uma só conhece a de baixo. A tela nunca faz HTTP, e o repositório nunca mexe em widget. É isso que deixa cada parte fácil de testar e de trocar.

Cada camada só conversa com a vizinha de baixo (exemplo da tela de carteiras):

```text
ui/    View        carteiras_screen.dart       desenha a tela e repassa toques
         │ chama ↓          ↑ avisa mudança (notifyListeners)
ui/    ViewModel   carteiras_viewmodel.dart    estado da tela: carregando, erro, dados
         │ pede dados ↓     ↑ devolve Result (Ok ou Erro)
data/  Repository  carteiras_repository.dart   fonte da verdade; JSON -> modelos do app
         │ usa ↓            ↑ devolve JSON
data/  Service     api_client.dart             só HTTP: token, X-Carteira-Id, refresh
         │ HTTP ↓           ↑ resposta
       Backend NestJS (backend/)               valida, aplica RLS, grava no Postgres
```

A ViewModel é o coração de cada tela e fica em destaque. Ela é testada sem abrir o app: basta entregar um repositório falso e conferir o estado. Os modelos em `domain/models` (Carteira, Tipo, Lançamento) passam por todas as camadas e não sabem nada de JSON nem de tela.

**Comparando com o admin:** no admin, `modules/clientes/` tem `view/`, `view-model/useClientesViewModel.ts` e `model/`. O hook faz o papel da ViewModel e o TanStack Query faz o do repositório. Aqui as duas coisas viram classes Dart, mas a divisão é a mesma.

## Estrutura de pastas

A regra é simples: **`ui/` é organizada por funcionalidade** (uma pasta por área do app) e **`data/` é organizada por tipo** (serviços juntos, repositórios juntos). É o mesmo arranjo do guia oficial. Nomes de arquivo em `snake_case`, que é a convenção do Dart.

```
Rumo-App/
├── backend/            (já existe)
├── admin/              (já existe)
└── app/                ← novo: o app Flutter
    ├── pubspec.yaml            dependências (o package.json do Dart)
    ├── analysis_options.yaml   regras de lint
    ├── env/
    │   ├── dev.json            API_URL do backend local
    │   └── prod.json
    ├── assets/
    │   └── logo/               logo do Rumo (dos SVGs de /assets)
    ├── android/  ios/          gerados pelo Flutter, quase nunca mexemos
    ├── lib/
    │   ├── main.dart           ponto de entrada: lê o env e liga o app
    │   ├── app.dart            MaterialApp.router, tema, idioma pt-BR
    │   ├── config/
    │   │   ├── env.dart        lê API_URL do --dart-define
    │   │   └── dependencias.dart   cria serviços e repositórios (provider)
    │   ├── routing/
    │   │   ├── rotas.dart      nomes das rotas ('/carteiras', '/perfil/tipos'...)
    │   │   └── router.dart     go_router + redirect para o login
    │   ├── domain/
    │   │   └── models/         classes do app, sem nada de HTTP
    │   │       ├── usuario.dart
    │   │       ├── carteira.dart       (= Conta no backend)
    │   │       ├── tipo.dart           (= Categoria)
    │   │       ├── lancamento.dart     (= Transacao)
    │   │       ├── resumo_mes.dart     (aba Resultados)
    │   │       └── dinheiro.dart       valor em centavos + formatação
    │   ├── data/
    │   │   ├── services/       falam com o mundo externo
    │   │   │   ├── api_client.dart         dio + interceptors
    │   │   │   ├── sessao_storage.dart     token no secure storage
    │   │   │   └── api/                    JSON do backend (DTOs) e conversão
    │   │   └── repositories/   a "fonte da verdade" de cada assunto
    │   │       ├── auth_repository.dart
    │   │       ├── carteiras_repository.dart
    │   │       ├── tipos_repository.dart
    │   │       ├── lancamentos_repository.dart
    │   │       ├── resultados_repository.dart
    │   │       └── perfil_repository.dart
    │   ├── ui/
    │   │   ├── core/           tema (cores Rumo, fonte) e widgets reutilizáveis
    │   │   │   ├── tema/
    │   │   │   └── widgets/    campo_valor, estado_vazio, erro_retry...
    │   │   ├── shell/          barra inferior: Carteiras · Resultados · Perfil
    │   │   ├── auth/           boas_vindas, login, cadastro, primeira_carteira
    │   │   ├── carteiras/      lista + saldo total, detalhe, formulário
    │   │   ├── lancamento/     entrada/saída (criar e editar), transferência
    │   │   ├── resultados/     mini dashboard do mês
    │   │   └── perfil/         perfil, gestão de tipos
    │   └── utils/
    │       ├── result.dart     Result<T>: Ok ou Erro, sem exceção solta
    │       └── formatadores.dart
    └── test/                   espelha lib/ (test/ui/carteiras/...)
        └── fakes/              repositórios falsos para os testes
```

Dentro de cada pasta de `ui/`, cada tela vira um par de arquivos: a View e a ViewModel. Exemplo da área de carteiras:

```
ui/carteiras/
├── carteiras_screen.dart         View: só desenha
├── carteiras_viewmodel.dart      ViewModel: carrega a lista e o saldo total
├── carteira_detalhe_screen.dart
├── carteira_detalhe_viewmodel.dart
├── carteira_form_screen.dart
├── carteira_form_viewmodel.dart
└── widgets/                      peças usadas só aqui (card_carteira.dart...)
```

## Como o app conversa com o backend

O `api_client.dart` concentra todas as regras do backend NestJS, para que nenhuma tela precise saber delas. Conferi os controllers em `backend/src` hoje.

| Regra do backend | Como o app trata |
| --- | --- |
| Login devolve access token (15 min) e refresh token (30 dias) | Os dois vão para o secure storage. Um interceptor do `dio` recebe o 401, chama `POST /auth/refresh` uma vez e repete a requisição. Se o refresh falhar, limpa a sessão e o router manda para o login. |
| Rotas financeiras exigem o header `X-Carteira-Id` | Depois do login, o app chama `GET /carteiras` (a carteira invisível do backend, uma por usuário), guarda o id e o interceptor põe o header em toda chamada. |
| Valores chegam e saem como texto (`"1234.56"`) | Na entrada vira `Dinheiro(centavos: 123456)`. Na saída volta a texto. `double` erra contas como 0,1 + 0,2, por isso nunca usamos. |
| Criação aceita um `id` enviado pelo cliente (idempotência) | O app gera um UUID quando a tela de lançamento abre. Toque duplo ou reenvio não duplica. |
| Edição usa `If-Unmodified-Since` | O app manda a data da última versão que leu. Se outra edição veio antes, o backend recusa e o app avisa e recarrega. |
| Erros vêm no formato padrão do NestJS | Um tradutor único converte em mensagem em português para a tela (igual ao `lib/erros.ts` do admin). |

**Mapa tela → endpoint:**

| Área do app | Endpoints |
| --- | --- |
| Login e cadastro | `POST /auth/login`, `POST /auth/cadastro`, `POST /auth/refresh` |
| Carteiras e saldo total | `GET /contas`, `GET /contas/saldos`, `POST/PATCH/DELETE /contas/:id` |
| Lançamentos e transferência | `GET/POST/PATCH/DELETE /transacoes` (transferência = tipo `TRANSFERENCIA`) |
| Tipos de despesa | `GET/POST/PATCH/DELETE /categorias` |
| Resultados | `GET /resumo?competencia=AAAA-MM` |
| Perfil | `GET/PATCH /usuarios/me`, `POST /usuarios/me/senha`, `DELETE /usuarios/me` |

**Ambiente local:** o app lê `API_URL` de `env/dev.json` com `flutter run --dart-define-from-file=env/dev.json`. No emulador Android o seu computador é `http://10.0.2.2:<porta>`, não `localhost`. No simulador iOS, `localhost` funciona.

**Depende do backend:** os ajustes Must já combinados (banco opcional na conta, seed com 6 tipos de nível único, recusar `categoriaPaiId`) precisam estar feitos antes das telas de carteira e de tipos.

## Telas, rotas e navegação

As rotas saem direto do protótipo. O `go_router` tem um `StatefulShellRoute`, que mantém as três abas vivas: se você rola a lista de carteiras, vai ao Perfil e volta, a lista continua onde estava.

| Rota | Tela | Pasta |
| --- | --- | --- |
| `/boas-vindas` | Abertura “Seu dinheiro com direção.” | `ui/auth` |
| `/login` | Login | `ui/auth` |
| `/cadastro` | Cadastro (cria a carteira “Dinheiro” e os 6 tipos) | `ui/auth` |
| `/carteiras` | Aba 1: saldo total e lista de carteiras | `ui/carteiras` |
| `/carteiras/nova` e `/carteiras/:id/editar` | Formulário de carteira (banco opcional) | `ui/carteiras` |
| `/carteiras/:id` | Detalhe com os lançamentos da carteira | `ui/carteiras` |
| `/lancamento/novo` e `/lancamento/:id` | Entrada ou saída, criar e editar (cria tipo no meio, se faltar) | `ui/lancamento` |
| `/transferencia` | Transferência entre carteiras | `ui/lancamento` |
| `/resultados` | Aba 2: mini dashboard do mês | `ui/resultados` |
| `/perfil` | Aba 3: dados da conta, senha, sair | `ui/perfil` |
| `/perfil/tipos` | Gestão de tipos de despesa e receita | `ui/perfil` |

**Proteção de rota:** um único `redirect` no `router.dart` olha a sessão. Sem token, qualquer rota vai para `/boas-vindas`. Com token, `/login` e `/cadastro` vão para `/carteiras`.

**Atualizar o saldo na hora:** quando um lançamento é salvo, o `lancamentos_repository` avisa o `carteiras_repository`, e as ViewModels que mostram saldo recarregam. Assim a lista de carteiras e o detalhe já aparecem com o valor novo ao voltar, que é o que a RN do saldo imediato pede.

## Testes, qualidade e ambiente

Os testes focam onde está a regra: ViewModels e repositórios. Telas só ganham teste quando têm lógica de verdade, como o formulário de lançamento.

| Tipo de teste | O que cobre | Exemplo |
| --- | --- | --- |
| Unitário | `Dinheiro`, formatadores, conversão JSON | `"1234.5"` vira 123450 centavos e aparece como `R$ 1.234,50` |
| ViewModel | Regras de cada tela, com repositório falso | Salvar saída sem tipo mostra erro e não chama a API |
| Widget | Uma tela renderizada em memória | Formulário de lançamento troca entre Entrada e Saída |

**Comandos do dia a dia, rodados dentro de `app/`:**

1. `flutter pub get` para instalar as dependências.
2. `flutter run --dart-define-from-file=env/dev.json` para abrir no emulador com hot reload (tecla `r`).
3. `flutter analyze` para o lint.
4. `flutter test` para os testes.

**O que você precisa instalar no Mac:** Flutter SDK, Android Studio (emulador e SDK Android) e Xcode (simulador iOS). Nada disso entra no Docker; o backend continua subindo pelo `compose.yaml` como hoje.

O prompt de construção vai seguir o mesmo formato do plano do admin: fases curtas, cada uma terminando com `flutter analyze` e `flutter test` passando.

## Decisões fechadas

O Andre fechou os cinco pontos em 19/12/2026. O prompt de construção está em docs/app/prompt-app-flutter-rumo.md no repositório.

| Ponto | Decisão |
| --- | --- |
| Gerenciador de estado | `ChangeNotifier` + `provider` |
| Plataformas | Android e iOS no mesmo código. Os testes começam no simulador iOS do Xcode, no Mac. |
| Nome do pacote | `com.rumo.app` |
| Tema escuro | Entra na v1, escolhido pelo usuário no Perfil (Claro, Escuro ou Padrão do sistema; o padrão é seguir o sistema). A escolha fica salva no aparelho com `shared_preferences`. |
| Ordem de construção | Um prompt único que constrói o app inteiro. O teste no simulador acontece ao final. |

## Fontes

- [Guia de arquitetura do Flutter](https://docs.flutter.dev/app-architecture/guide)
- [Recomendações de arquitetura](https://docs.flutter.dev/app-architecture/recommendations)
- [Estudo de caso oficial (app Compass)](https://docs.flutter.dev/app-architecture/case-study)
