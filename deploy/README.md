# Implantação com Docker Compose

Execute os comandos na raiz do projeto. Requer Docker Engine com Compose v2.

O Postgres **não** sobe pelo compose: ele roda na infra, em uma rede Docker externa que precisa existir antes do `up`. Os serviços `migration`, `backend` e `roles` entram nessa rede; o `admin` só fala com o `backend`.

## 1. Configurar

```sh
cp .env.deploy.example .env.deploy
```

Preencha `.env.deploy`:

- `DB_NETWORK` e `DB_DATABASE_HOST`: rede Docker do Postgres e nome do container (ou alias) nela.
- `DB_DATABASE_PASSWORD` e `DB_MIGRATION_PASSWORD`: senhas dos roles `rumo_app` (aplicação) e `rumo_owner` (migrations).
- `DB_SUPERUSER_USERNAME` e `DB_SUPERUSER_PASSWORD`: só para o primeiro deploy; podem ser apagados depois.
- `SEED_ADMIN_NOME`, `SEED_ADMIN_EMAIL` e `SEED_ADMIN_PASSWORD`: primeiro administrador.
- `JWT_SECRET`: segredo aleatório (`openssl rand -hex 32`).
- `BACKEND_PORT` e `ADMIN_PORT`: portas locais; padrões 3000 e 8080.

## 2. Primeiro deploy: banco e roles

```sh
docker compose --env-file .env.deploy --profile primeiro-deploy run --rm roles
```

Com o superusuário, cria o banco `DB_DATABASE_DATABASE` (se não existir) e os roles:

- `rumo_owner`: dono das tabelas, roda as migrations.
- `rumo_app`: usuário da aplicação, **sem** `BYPASSRLS` e sem ser dono. O isolamento entre carteiras (RLS) depende disso: nunca use o superusuário como usuário da aplicação.

É idempotente: rodar de novo só sincroniza senhas e atributos.

## 3. Subir

```sh
docker compose --env-file .env.deploy up -d --build
docker compose --env-file .env.deploy ps -a
docker compose --env-file .env.deploy logs migration
```

Ordem: `migration` (como `rumo_owner`; termina com `Exited (0)`), `backend` (como `rumo_app`, só depois da migration) e `admin` (nginx em `ADMIN_PORT`, repassa `/api` ao backend).

A implantação inicial é para banco vazio.
