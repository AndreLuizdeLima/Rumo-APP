<p align="center">
  <img src="assets/rumo-app-white-full.png" alt="Rumo" width="360" />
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

- [x] Cadastro, login com JWT, refresh token e logout.
- [x] Perfil do usuário, troca de senha e exclusão da conta.
- [x] Carteiras com isolamento dos dados financeiros.
- [x] Contas, categorias e transações.
- [x] Saldos e resumo financeiro.
- [x] Sincronização de dados.
- [x] Painel administrativo com usuários, sessões e métricas.

## Organização do projeto

- [`backend/`](backend/): API NestJS, persistência com TypeORM, autenticação e regras financeiras. A arquitetura está descrita em [`backend/docs/arquitetura.md`](backend/docs/arquitetura.md).
- [`docker/`](docker/): scripts do banco de dados.
- [`assets/`](assets/): identidade visual do projeto.
