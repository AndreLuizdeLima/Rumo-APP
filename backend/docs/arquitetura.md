# Arquitetura do backend Rumo

Backend do app de finanças pessoais **Rumo** (NestJS 12 + TypeORM 1 + PostgreSQL 17).
A estrutura segue o backend do **Fluxo**; as divergências intencionais estão marcadas.

## Estrutura

```text
src/
  main.ts                      helmet, CORS, ValidationPipe global
  app.module.ts                Config, CLS, Throttler, TypeORM e módulos
  health.controller.ts         GET /health → SELECT 1
  config/                      registerAs: app, database, financeiro
  core/
    auth/                      cadastro, login, refresh stateless; guards; hashing
    users/                     /usuarios/me (perfil, senha, exclusão LGPD)
    carteiras/                 Carteira, MembroCarteira, CarteiraGuard, contexto CLS,
                               CarteiraTransacaoService (único acesso às tabelas financeiras)
  modules/
    financeiro/
      financeiro.module.ts     agregador: só importa os submódulos
      operacoes/               módulo interno: entidades, enums, utils, regras, cálculos,
                               serviços exportados (contas, categorias, transações, saldos,
                               implantação da carteira) e testing/
      contas/ categorias/ transacoes/   controllers + módulos
      resumo/                  resumo.sql.ts + resumo.calculos.ts + service
      sincronizacao/           GET /sincronizacao
    admin/                     painel: usuários, métricas, auditoria
  shared/                      paginação, decorators (@UsuarioAtual, @CarteiraAtual, @Roles,
                               @FinanceiroController), helpers HTTP e de erro de banco
  database/                    entidades.ts, data-source.ts, deploy.ts, migrations/
```

Regras:

- Não há camada de repository própria. Fora do financeiro usam-se os repositories do
  TypeORM; no financeiro, só o `EntityManager` recebido do `CarteiraTransacaoService`.
- Um domínio não usa repositories de outro: a integração passa por serviços exportados
  (ex.: o admin usa `UsersService`).
- `User` **não** tem relações inversas com entidades financeiras (diferente do Fluxo).
- Configuração sempre via `registerAs` + `ConfigModule`.
- `JwtModule` e `CarteirasModule` são globais, para que `JwtAuthGuard` e `CarteiraGuard`
  funcionem em qualquer módulo sem criar ciclos de importação.

## Isolamento por carteira

Os dados financeiros pertencem a uma **carteira**. No cadastro, cada usuário ganha a
"Minha carteira" como `DONO`. `MembroCarteira` já suporta carteiras compartilhadas.

### Camada 1: aplicação

1. `JwtAuthGuard` valida o Bearer (assinatura, `audience`, `issuer`, `tokenType = access`),
   popula `request.user` e grava `usuarioId` no contexto (`nestjs-cls`).
2. `CarteiraGuard` (em todo controller financeiro, via `@FinanceiroController`):
   - lê `X-Carteira-Id`; sem o header, usa a carteira em que o usuário é `DONO`
     (mais de uma → 400 pedindo o header);
   - se o usuário não é membro → **404** (não revela que a carteira existe);
   - grava `carteiraId` no contexto.
3. Serviços nunca recebem `carteiraId` do corpo: ele sai do contexto. O
   `ValidationPipe` global usa `forbidNonWhitelisted`, então um `carteiraId` no
   corpo gera 400.

### Camada 2: banco (Row Level Security)

- Tabelas financeiras (`conta`, `categoria`, `transacao`) têm `ENABLE` + `FORCE ROW LEVEL SECURITY`
  e a policy `isolamento_carteira`:
  `"carteiraId" = NULLIF(current_setting('app.carteira_id', true), '')::uuid`.
  O `NULLIF` faz uma conexão reaproveitada do pool (onde o valor local voltou a `''`)
  ver **zero linhas** em vez de gerar erro.
- `CarteiraTransacaoService.executar(fn)` abre uma transação, executa
  `set_config('app.carteira_id', $1, true)` (local à transação) e chama `fn(manager)`.
  **Toda** leitura e escrita financeira passa por ele.
- Dois usuários de banco:
  - `rumo_owner`: dono das tabelas, roda as migrations;
  - `rumo_app`: aplicação, sem `BYPASSRLS` e sem ser dono; só `SELECT/INSERT/UPDATE/DELETE`
    (em `auditoria_admin`, só `SELECT/INSERT`).
- FKs compostas (`carteiraId`, `contaId`) → (`carteiraId`, `id`) garantem que uma
  transação nunca referencie conta/categoria de outra carteira.
- Sem RLS (acesso controlado na aplicação): `user`, `carteira`,
  `membro_carteira`, `auditoria_admin`.
- Exclusão de carteira apaga os dados financeiros por `ON DELETE CASCADE` (ações de
  integridade referencial não passam pela RLS).

### Métricas do admin

O admin não é membro de carteira nenhuma, então o `CarteiraGuard` responde 404 e a RLS
devolveria zero linhas de qualquer forma. As métricas de uso vêm da função
`rumo_metricas_agregadas()` (`SECURITY DEFINER`, dona `rumo_owner`), que liga a flag
`app.metricas_agregadas` só durante a execução. A policy `metricas_agregadas` vale apenas
`FOR SELECT TO rumo_owner`, então o `rumo_app` não ganha nada ao definir essa flag. A
função devolve **apenas contagens**, nunca valores monetários.

## Dinheiro e datas

- Dinheiro: `numeric(19,2)` no banco, `string` na entidade e no JSON. Os DTOs validam com
  `/^(?:0|[1-9]\d{0,16})(?:\.\d{1,2})?$/`. Todo cálculo usa `big.js`; `dinheiro()` normaliza
  com `roundHalfUp` para 2 casas e rejeita valores negativos ou acima do limite.
- Valores de transação são sempre positivos; o sentido vem do `tipo`.
- Datas de negócio: coluna `date`, formato `YYYY-MM-DD`. `hoje()` usa `FINANCEIRO_TIMEZONE`.
- Timestamps técnicos: `timestamptz(3)` (precisão de milissegundos, a mesma do JSON, o
  que torna exatas as comparações de `If-Unmodified-Since` e da sincronização).
- IDs: UUID. Nas entidades financeiras, o cliente pode enviar o `id` (criação offline).

## Regras financeiras

- Saldo não é coluna: é calculado das transações não excluídas (`saldos.calculos.ts`).
- `saldoInicial > 0` na criação da conta gera uma transação `SALDO_INICIAL`.
- Conta ou categoria com transações só pode ser arquivada (DELETE → 409).
- Categorias: novos cadastros e edições não aceitam `categoriaPaiId`; tipos têm um único nível e o sentido não muda. Relações antigas são preservadas, sem remodelar dados existentes.
- Transações: check constraints por tipo (ENTRADA só destino, SAIDA só origem,
  TRANSFERENCIA origem ≠ destino e sem categoria, valor > 0); entradas e saídas `MANUAL`
  exigem categoria compatível; data até hoje. Referências são validadas com lock
  (`FOR SHARE`). Na edição, só as referências alteradas são revalidadas.
- Transações podem ser editadas (PATCH) e excluídas (soft), diferente do Fluxo.
- Resumo: transferências e `SALDO_INICIAL` não contam como entrada ou saída.

## Offline e sincronização

- **POST idempotente:** se o `id` já existe na carteira com o mesmo conteúdo → 200 com
  o registro; com conteúdo diferente (ou excluído) → 409. Um `id` de outra carteira é
  invisível pela RLS; a violação de PK vira 409 genérico.
- **PATCH otimista:** header `If-Unmodified-Since` (ISO com ms ou HTTP-date). Se o
  registro mudou depois disso → 409 com `{ message, atual }`.
- **`GET /sincronizacao?desde=ISO`:** `{ servidorEm, temMais, contas, categorias, transacoes }`,
  com registros cujo `atualizadoEm > desde` (o soft delete também atualiza
  `atualizadoEm`). Os excluídos vêm só com `{ id, excluidoEm }`. Sem `desde`, retorna todos
  os ativos. O limite é de 5.000 por tipo; com `temMais: true`, o app pede de novo usando o
  maior `atualizadoEm` recebido; sem mais nada, guarda `servidorEm` para a próxima vez.
- Índice (`carteiraId`, `atualizadoEm`) em todas as tabelas financeiras.
- Limitação conhecida: `atualizadoEm` é o instante de início da transação. Uma
  transação longa que confirme depois de uma sincronização pode ficar com timestamp
  anterior ao `servidorEm` já entregue.

## Autenticação

- Access token (15 min) e refresh token (30 dias), com o payload `sub`, `email`,
  `tokenType` e `papel`.
- Refresh **stateless**, como no Fluxo: `POST /auth/refresh` valida o JWT, confere se o
  usuário existe e está ativo e devolve só um novo access token. Não há tabela de
  sessões, logout no servidor nem revogação: o logout é o app descartar os tokens, e um
  usuário desativado perde o acesso quando o access token expira.
  Se o sistema escalar, a revisão natural é voltar a ter sessões no banco.
- Rate limit (`@nestjs/throttler`) em cadastro, login e refresh (`AUTH_RATE_LIMIT` por
  `AUTH_RATE_TTL_MS`).

## Como adicionar um módulo financeiro novo

1. Entidade em `operacoes/entities/`, estendendo `EntidadeCarteira` (id UUID, `carteiraId`,
   `criadoPorId`, timestamps e soft delete). Registre-a em `database/entidades.ts`.
2. Migration nova:
   - a tabela com `"carteiraId" uuid NOT NULL REFERENCES carteira ON DELETE CASCADE`;
   - `UNIQUE ("carteiraId", "id")` se outra tabela for referenciá-la, e FKs compostas
     para as tabelas que ela referencia;
   - índice (`carteiraId`, `atualizadoEm`);
   - `ENABLE` + `FORCE ROW LEVEL SECURITY`, as policies `isolamento_carteira` e
     `metricas_agregadas`;
   - `GRANT SELECT, INSERT, UPDATE, DELETE ... TO rumo_app`.
3. Serviço em `operacoes/`, recebendo `CarteiraTransacaoService` e `CarteiraContexto`.
   Nunca use `@InjectRepository`. Para criação, use `criarIdempotente` + `traduzirConflito`;
   para edição, `alteradoDepois` + `conflitoDeEdicao`.
4. DTOs em `operacoes/dto/`: criação estende `CriacaoBaseDto` (sem `carteiraId`), e
   dinheiro usa `REGEX_DINHEIRO` como `string`.
5. Controller com `@FinanceiroController('rota')` e `ParseUUIDPipe` nos parâmetros.
   POST usa `responderCriacao` (201/200). Crie o módulo e importe-o no `FinanceiroModule`.
6. Inclua a entidade em `SincronizacaoService`.
7. Testes: funções puras em `*.calculos.ts` / `*.regras.ts` com spec, e serviços com
   `testing/financeiro-test.helper.ts`.

## Implantação

- Local, sem Docker: `npm run deploy:roles` (uma vez, com o superusuário), `npm run
  deploy:database` e `npm run start:dev`, lendo `backend/.env`.
- Deploy: `compose.yaml` com `.env.deploy` (veja `deploy/README.md`). O Postgres não faz
  parte do compose: roda na infra, na rede Docker externa `DB_NETWORK`. Serviços: `roles`
  (profile `primeiro-deploy`, `dist/database/roles.js`, idempotente), `migration` (como
  `rumo_owner`, `dist/database/deploy.js`, transação `all`), `backend` (como `rumo_app`,
  saudável em `/health`, porta só em `127.0.0.1`) e `admin` (nginx, repassa `/api`).
- Migrations: `ImplantacaoInicial` (tabelas, constraints, índices, RLS, função de
  métricas, grants) e `DadosIniciais` (primeiro admin via `SEED_ADMIN_*`).
- Fora do escopo por ora: orçamentos, metas e testes e2e.
