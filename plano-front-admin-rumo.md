# Plano: front admin do Rumo

> Documento para o Claude CLI executar no repositório `Rumo-App`.
> Leia o plano inteiro antes de começar. Siga as fases na ordem e pare ao fim de cada fase para rodar `npm run build` e `npm run lint`.

## 0. Contexto e decisões já tomadas

- **Rumo** é um app de finanças pessoais. O backend está em `backend/` (NestJS 12, TypeORM, Postgres 17). A arquitetura está em `backend/docs/arquitetura.md`. Leia esse arquivo primeiro.
- **O admin só cuida de usuários (clientes).** Por privacidade, o admin **não** vê carteiras, contas, categorias, transações nem valores. Isso é garantido por RLS no banco e não deve ser contornado. A única informação de uso financeiro são as **contagens agregadas** de `GET /admin/metricas`.
- **Stack do front:** React 19, TypeScript, Vite, Tailwind CSS v4, shadcn (estilo `base-nova`, com Base UI), lucide-react, TanStack Query e React Router.
- **Referência de estilo e de arquitetura:** o front do FluxoERP em `/Users/andreluizlima/Code/Projeto-Financeiro-FullStack/frontend`. Reproduza a mesma organização (MVVM por funcionalidade), o mesmo layout (header escuro, sidebar escura com ícones, conteúdo claro) e os mesmos padrões de sessão e de erro. Troque só a identidade visual para a do Rumo. **Não copie arquivos de domínio financeiro do Fluxo**; copie apenas a infraestrutura listada na seção 3.
- O admin é um site separado do app do usuário final. Fica em uma pasta nova `admin/` na raiz do repositório.

## 1. Backend: o que já existe e o que o front usa

Todas as rotas ficam sem prefixo (`http://localhost:3000/...`). A autenticação é por `Authorization: Bearer <accessToken>`.

| Método | Rota | Uso no admin |
|---|---|---|
| POST | `/auth/login` `{ email, password }` → `{ accessToken, refreshToken }` | Login |
| POST | `/auth/refresh` `{ refreshToken }` → `{ accessToken }` | Renovar sessão (o refresh **não** é rotacionado) |
| GET | `/usuarios/me` → `{ id, nome, email, papel, createDate, carteiras[] }` | Perfil no header. **Ignore `carteiras` no admin.** |
| GET | `/admin/usuarios?page&limit&busca` → `{ data: UsuarioAdmin[], meta: { page, limit, total, hasNextPage } }` | Lista de clientes |
| PATCH | `/admin/usuarios/:id/ativo` `{ isActive: boolean }` → `{ id, isActive }` | Ativar ou desativar cliente |
| GET | `/admin/metricas` → `{ usuarios: { total, ativos30Dias, cadastrosPorMes: [{ mes: 'YYYY-MM', total }] }, uso: { carteiras, contas, transacoes, transacoesUltimos30Dias } }` | Dashboard |
| GET | `/health` | Não é usado pelo front |

`UsuarioAdmin = { id: string (UUID), nome, email, papel: 'USUARIO' | 'ADMIN', isActive, createDate, ultimoAcessoEm | null }`.

Pontos importantes:
- **IDs são UUID (string)**, não número como no Fluxo. Ajuste todos os tipos (`Registro.id: string`).
- Um token de `USUARIO` recebe **403** nas rotas `/admin/*`. O papel vem no payload do JWT (`papel`) e no `/usuarios/me`.
- Erros seguem o padrão do Nest: `{ statusCode, message: string | string[], error }`. O `readJson` do Fluxo já trata isso.
- O rate limit de login e refresh é de 10 requisições por minuto (429).
- Não há logout no servidor: sair é descartar os tokens.
- `CORS_ORIGINS` no `.env` do backend já tem `http://localhost:5173`, a porta padrão do Vite.

### Fase opcional B (backend), só se o Andre aprovar
Ela não é necessária para a primeira versão. Fica registrada para quando quiserem:
1. `GET /admin/usuarios/:id` (detalhe do cliente, com a quantidade de carteiras que ele possui, sem valores).
2. Filtros em `GET /admin/usuarios`: `ativo=true|false` e `papel=USUARIO|ADMIN`.
3. `GET /admin/auditoria?page&limit&usuarioAlvoId` (leitura da tabela `auditoria_admin`, que já é gravada).
4. Swagger (`@nestjs/swagger`) em `/docs`, para gerar os tipos do front.
Cada item precisa de spec e deve seguir as regras de `arquitetura.md` (o admin usa `UsersService`, não o repository de outro domínio).

## 2. Identidade visual (design system Rumo)

As cores foram extraídas de `assets/brand/*.svg`:

| Token | Cor | Origem |
|---|---|---|
| Azul-marinho (marca) | `#1E293B` | fundo do ícone e texto "Rumo" |
| Âmbar (destaque) | `#F59E0B` | agulha da bússola |
| Off-white | `#F8FAFC` | agulha clara e fundo |
| Cinza-ardósia | `#64748B` | texto secundário do logo |

Mapeamento para as variáveis do shadcn em `admin/src/index.css`. Use a mesma estrutura do `index.css` do Fluxo e troque só os valores:

```css
:root {
  --radius: 0.625rem;
  --primary: #1e293b;            /* azul-marinho Rumo (Fluxo usava #0f172a) */
  --primary-foreground: #ffffff;
  --secondary: #334155;          /* hover e bordas na sidebar */
  --secondary-foreground: #ffffff;
  --accent: #f59e0b;             /* âmbar Rumo (Fluxo usava azul #2563eb) */
  --accent-foreground: #1e293b;  /* texto escuro sobre âmbar, por contraste */
  --background: #f8fafc;
  --foreground: #0f172a;
  --surface: #ffffff;
  --muted: #f1f5f9;
  --muted-foreground: #64748b;
  --border: #e2e8f0;
  --ring: #f59e0b;
  --destructive: #dc2626;
  --destructive-foreground: #ffffff;
  --sidebar: var(--primary);
  --sidebar-foreground: #ffffff;
  --sidebar-primary: var(--accent);
  --sidebar-primary-foreground: #1e293b;
  --sidebar-accent: var(--secondary);
  --sidebar-accent-foreground: #ffffff;
  --sidebar-border: var(--secondary);
  --sidebar-ring: var(--accent);
}
```

Regras de uso:
- **Nunca** use texto branco sobre âmbar (o contraste é insuficiente). Sobre âmbar, use `#1E293B`.
- Links e texto em destaque sobre fundo claro usam `#B45309` (âmbar escuro, `amber-700`), não `#F59E0B`.
- O botão principal (`default`) continua `bg-primary` (azul-marinho), como no Fluxo. O âmbar fica para o item ativo da sidebar, o foco e os destaques.
- O `CardInfoIcon` mantém as variantes de cor do Fluxo (green, red, blue, amber, gray).
- Fonte: a mesma do Fluxo (`system-ui, "Segoe UI", Roboto, sans-serif`).
- Logos: copie para `admin/public/brand/` os arquivos `assets/brand/rumo-app-icon.svg` (favicon), `assets/romo-app-white-full-new.png` (header, fundo escuro) e `assets/brand/rumo-logo-completo-new.svg` (card de login).
- Sem tema escuro na primeira versão (o Fluxo também não tem).

## 3. Estrutura do projeto `admin/`

Crie com Vite (`react-ts`) e depois configure o shadcn com o mesmo `components.json` do Fluxo (`style: base-nova`, `baseColor: slate`, `iconLibrary: lucide`, aliases `@/...`). Use as mesmas versões principais do `package.json` do Fluxo (React 19, Vite 8, Tailwind 4, TanStack Query 5, React Router 8, `@base-ui/react`, React Compiler via `@rolldown/plugin-babel`). Não instale `echarts`, `lodash` nem `react-day-picker` por enquanto.

```text
admin/
  index.html                 título "Rumo Admin", favicon rumo-app-icon.svg
  components.json
  vite.config.ts             igual ao do Fluxo (alias @, tailwind, react compiler)
  .env.example               VITE_API_URL=http://localhost:3000
  Dockerfile, nginx.conf     iguais aos do Fluxo (build com VITE_API_URL=/api)
  public/brand/              logos do Rumo
  src/
    main.tsx, App.tsx        iguais aos do Fluxo
    index.css                tokens da seção 2
    auth/                    session.ts, AuthProvider.tsx, auth-context.ts,
                             useAuth.ts, useUserProfile.ts, user-profile.ts
    router/                  app-router.tsx, SessionGate.tsx (com checagem de ADMIN)
    layouts/Page/            PageHome, HeaderView, SidebarView, view-model
    navigation.ts            itens da sidebar (sem seletor de módulo)
    core/login/              LoginPage, CardLogin, useCardLogin, model/login.ts
    modules/
      dashboard/             model / view / view-model / PageDashboard.tsx
      clientes/              model / view / view-model / PageClientes.tsx
    components/
      ui/                    componentes shadcn (gerados via CLI do shadcn)
      CardInfoIcon.tsx, AvatarIcon.tsx, loading/
    lib/                     http.ts, erros.ts, query-client.ts, query-keys.ts,
                             paginacao.ts, utils.ts, formatos.ts
    hooks/use-mobile.ts
```

**O que copiar do Fluxo e adaptar** (não copie às cegas; revise cada arquivo):
- `src/lib/http.ts`, `erros.ts`, `query-client.ts`, `utils.ts`: iguais.
- `src/auth/session.ts`: igual, com a chave do localStorage `rumo.admin.auth`.
- `src/auth/user-profile.ts`: chame `/usuarios/me`, valide `id` como string UUID não vazia e inclua `papel` no tipo.
- `src/router/SessionGate.tsx`, `src/layouts/Page/*`, `src/components/AvatarIcon.tsx`, `CardInfoIcon.tsx` e `loading/`: adapte o logo, os textos e a versão do badge.
- `src/components/ui/*`: gere com `npx shadcn add` (button, card, input, label, badge, table, pagination, sidebar, popover, tooltip, avatar, separator, skeleton, sheet, spinner, select) e depois aplique os ajustes que o Fluxo fez, como as variantes `success`, `error`, `info` e `neutral` do Badge e o `toast.tsx`.
- **Não** reaproveite `CadastroView` e `useCadastro` do Fluxo: eles assumem CRUD com id numérico. A tela de clientes tem ações próprias (seção 5).

## 4. Sessão e acesso

1. O login usa `POST /auth/login`. Depois, decodifique o payload do access token (só base64 do segmento do meio, sem validar assinatura) e leia `papel`.
2. Se `papel !== 'ADMIN'`, descarte os tokens e mostre "Este acesso é exclusivo para administradores." no card de login, sem toast genérico.
3. `SessionGate` protegido: além de `status === 'authenticated'`, exija o perfil carregado com `papel === 'ADMIN'`. Se o perfil vier com outro papel, faça logout e volte para `/login`.
4. Qualquer `403` em `/admin/*` também faz logout com a mesma mensagem.
5. O refresh automático em 401 fica igual ao `session.ts` do Fluxo.
6. Os tokens ficam no localStorage, como no Fluxo. Essa é uma limitação conhecida e aceita na primeira versão.

## 5. Telas

### 5.1 Login (`/login`)
- Igual ao Fluxo: fundo `bg-primary` em tela cheia e card branco centralizado com o logo completo do Rumo.
- Embaixo do logo, o subtítulo "Painel administrativo" em `text-muted-foreground`.

### 5.2 Layout
- O header fica `bg-primary`, com o logo branco do Rumo à esquerda e o `AvatarIcon` à direita (nome, e-mail, badge da versão e botão Sair).
- A sidebar fica `bg-sidebar` (azul-marinho), com ícone em cima e rótulo embaixo, como no Fluxo. O item ativo usa `bg-sidebar-primary` (âmbar) com texto azul-marinho.
- **Sem o seletor de módulo** do Fluxo: os itens ficam fixos em `navigation.ts`:
  - Dashboard (`/`, ícone `LayoutDashboard`)
  - Clientes (`/clientes`, ícone `Users`)
- No mobile, o menu abre como sheet, igual ao Fluxo.

### 5.3 Dashboard (`/`), dados de `GET /admin/metricas`
- Uma linha de `CardInfoIcon`: Total de clientes (blue), Ativos em 30 dias (green), Carteiras (amber), Transações em 30 dias (gray).
- Uma segunda linha: Contas e Transações totais (cards menores ou `detail`).
- Um gráfico de barras com os cadastros por mês (12 meses). Antes de escolher a biblioteca, leia o skill de dataviz. A sugestão é usar o componente Chart do shadcn (Recharts) para manter o visual. Barras em âmbar `#F59E0B` e eixos em `#64748B`.
- Uma nota discreta: "Por privacidade, o painel mostra apenas contagens. Valores financeiros dos clientes não são acessíveis."
- Estados: skeleton ao carregar, erro com "Tentar novamente".

### 5.4 Clientes (`/clientes`), dados de `GET /admin/usuarios`
- O cabeçalho tem o título "Clientes" e um campo de busca (nome ou e-mail) com debounce de 300 ms. A busca e a página vão para a URL (`?busca=&page=`).
- Tabela no mesmo estilo do `CadastroView` do Fluxo (`rounded-xl border bg-card`, `thead bg-muted`) com as colunas: Nome, E-mail, Papel (badge `neutral` para Usuário e `info` para Admin), Cadastro (`dd/MM/yyyy`), Último acesso (relativo, por exemplo "há 3 dias", ou "Nunca"), Status (badge `success` Ativo ou `error` Inativo) e Ações.
- Ação: um botão Desativar (destructive) ou Reativar (outline), conforme o status.
  - Antes de agir, abra um diálogo de confirmação (Base UI Dialog, como o `Modal` do Fluxo). O texto de desativação explica: "O cliente não conseguirá mais entrar. Sessões abertas expiram em até 15 minutos."
  - Chama `PATCH /admin/usuarios/:id/ativo`, mostra um toast de sucesso e invalida a lista e as métricas.
  - Esconda a ação na linha do próprio admin logado (compare com o `id` do perfil).
- Paginação com o componente `pagination` (20 por página), usando `meta.hasNextPage` e `meta.total`.
- Estados: carregando, erro com "Tentar novamente" e lista vazia ("Nenhum cliente encontrado").
- Nenhum link para carteiras ou dados financeiros.

## 6. Convenções de código (iguais às do Fluxo)
- MVVM por funcionalidade: `model/` (tipos e chamadas à API), `view-model/` (hooks com React Query e estado) e `view/` (componentes sem lógica de dados). A página `PageX.tsx` só junta as partes.
- Todo acesso à API passa por `useAuth().request` e `readJson`.
- Query keys centralizadas em `lib/query-keys.ts` (`['admin','metricas']`, `['admin','usuarios', { page, busca }]`).
- Textos da interface em português do Brasil, datas com `date-fns` e locale `ptBR`.
- Acessibilidade como no Fluxo: `aria-label` nos botões de ícone, `role="status"` e `role="alert"` nos estados.
- Sem testes de front na primeira versão (o Fluxo também não tem runner). O `npm run build` (com `tsc -b`) e o lint precisam passar.

## 7. Ordem de execução para o Claude CLI

1. **Fase 1, setup:** criar `admin/` com Vite, Tailwind, shadcn, `index.css` com os tokens, aliases, logos e favicon. Verificar com o build.
2. **Fase 2, infraestrutura:** copiar e adaptar `lib/`, `auth/`, `router/` e `components/ui`. Login funcionando contra o backend local, com bloqueio de não admin.
3. **Fase 3, layout:** header, sidebar e `navigation.ts`, com rotas Dashboard e Clientes vazias.
4. **Fase 4, dashboard:** cards e gráfico com `/admin/metricas`.
5. **Fase 5, clientes:** lista, busca, paginação, ativar e desativar.
6. **Fase 6, entrega:** `admin/README.md` (como rodar), a seção do admin no `README.md` da raiz e, se fizer sentido, o serviço `admin` no `compose.yaml` (nginx com proxy `/api` para o backend, como no Fluxo).
7. **Fase B (opcional):** somente com aprovação, os endpoints extras do backend da seção 1.

Para rodar localmente: `docker compose up -d` na raiz (backend em `:3000`) e `npm run dev` em `admin/` (`:5173`). O primeiro admin vem de `SEED_ADMIN_EMAIL` e `SEED_ADMIN_PASSWORD` no `.env`.
