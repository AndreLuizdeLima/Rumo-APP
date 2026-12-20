<p align="center">
  <img src="assets/romo-app-white-full-new.png" alt="Rumo" width="360" />
</p>

# Rumo — Finanças Pessoais

App de **finanças pessoais**, em desenvolvimento, para controlar contas, categorias e transações do dia a dia e acompanhar saldos e resumos.

O backend é feito em NestJS e PostgreSQL e segue a estrutura do Fluxo. Os dados ficam separados por carteira.

## Tecnologias

![NestJS](https://img.shields.io/badge/NestJS-12-E0234E?logo=nestjs&logoColor=white)
![TypeScript](https://img.shields.io/badge/TypeScript-3178C6?logo=typescript&logoColor=white)
![PostgreSQL](https://img.shields.io/badge/PostgreSQL-17-4169E1?logo=postgresql&logoColor=white)
![Docker](https://img.shields.io/badge/Docker-2496ED?logo=docker&logoColor=white)

## Funcionalidades implementadas

- [x] Cadastro e login com JWT e refresh token.
- [x] Perfil do usuário, troca de senha e exclusão da conta.
- [x] Carteiras com isolamento dos dados financeiros.
- [x] Contas, categorias e transações.
- [x] Saldos e resumo financeiro.
- [x] Sincronização de dados.
- [x] Painel administrativo com usuários e métricas.

## Organização do projeto

- [`backend/`](backend/): API NestJS, persistência com TypeORM, autenticação e regras financeiras. A arquitetura está descrita em [`backend/docs/arquitetura.md`](backend/docs/arquitetura.md).
- [`app/`](app/): código do aplicativo Flutter Android/iOS em MVVM; preparação e execução em [`app/README.md`](app/README.md). Ainda sem testes ou validação de funcionamento.
- [`admin/`](admin/): painel administrativo web (React + Vite). Veja [`admin/README.md`](admin/README.md).
- [`deploy/`](deploy/): implantação com Docker Compose.
- [`assets/`](assets/): identidade visual do projeto.

## Como rodar localmente

Sem Docker: backend e painel rodam com `npm`, apontando para um Postgres local.

```bash
cd backend
cp .env.example .env          # ajuste host, senhas e o superusuário do seu Postgres
npm install && npm run build
npm run deploy:roles          # uma vez: cria o banco e os roles rumo_owner/rumo_app
npm run deploy:database       # migrations e primeiro admin
npm run start:dev             # API em http://localhost:3000

cd ../admin
cp .env.example .env
npm install && npm run dev    # painel em http://localhost:5173
```

O backend conecta como `rumo_app`, nunca como superusuário: o RLS não vale para superusuários. Mantenha `DB_DATABASE_SYNCHRONIZE=false`; o schema é das migrations.

## Painel administrativo

O painel em [`admin/`](admin/) é um site separado, só para contas com papel `ADMIN`. Ele mostra a lista de clientes (com ativação e desativação) e métricas de uso. Por privacidade, o admin vê apenas contagens: carteiras, contas, transações e valores dos clientes não são acessíveis.

## Implantação

Docker Compose só no deploy, com o Postgres da infra em uma rede Docker externa. Veja [`deploy/README.md`](deploy/README.md).
