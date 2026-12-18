# Rumo Admin

Painel administrativo do Rumo. Cuida apenas dos clientes (usuários): lista, busca, ativação e desativação, além de um dashboard com contagens agregadas. **Não** exibe carteiras, contas, categorias, transações nem valores; o banco impede esse acesso por RLS.

Stack: React 19, TypeScript, Vite, Tailwind CSS v4, shadcn (`base-nova`, Base UI), TanStack Query, React Router e Recharts.

## Rodar localmente

1. Suba o backend: `npm run start:dev` em `backend/` (API em `http://localhost:3000`; veja o README da raiz).
2. No diretório `admin/`:

   ```bash
   cp .env.example .env     # VITE_API_URL=http://localhost:3000
   npm install
   npm run dev              # http://localhost:5173
   ```

3. Entre com o administrador definido em `SEED_ADMIN_EMAIL` / `SEED_ADMIN_PASSWORD`.

O backend precisa ter `http://localhost:5173` em `CORS_ORIGINS`.

## Scripts

- `npm run dev`: servidor de desenvolvimento.
- `npm run build`: checagem de tipos (`tsc -b`) e build de produção.
- `npm run lint`: ESLint.

## Acesso

- Só entra quem tem papel `ADMIN` (lido do JWT no login e confirmado em `/usuarios/me`). Outros recebem "Este acesso é exclusivo para administradores.".
- Um `403` em `/admin/*` encerra a sessão com a mesma mensagem.
- Os tokens ficam no `localStorage` (chave `rumo.admin.auth`), limitação aceita na primeira versão. Sair apenas descarta os tokens.

## Organização

MVVM por funcionalidade: `model/` (tipos e chamadas à API), `view-model/` (hooks com React Query) e `view/` (componentes). A página `PageX.tsx` só junta as partes.

```text
src/
  auth/        sessão, refresh automático e perfil
  router/      rotas e SessionGate
  layouts/     header e sidebar
  core/login/  tela de login
  modules/     dashboard e clientes
  components/  componentes compartilhados e ui/ (shadcn)
  lib/         http, erros, query client e formatação
```

## Docker

O `Dockerfile` gera o build com `VITE_API_URL=/api` e serve com nginx, que repassa `/api/` ao serviço `backend`. No deploy, o serviço `admin` do `compose.yaml` sobe em `http://localhost:8080` (porta configurável por `ADMIN_PORT`). Veja `deploy/README.md`.
