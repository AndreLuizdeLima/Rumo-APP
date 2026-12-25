# Deploy do Rumo App no Coolify

## 1. Recursos

No mesmo servidor e ambiente `production`:

- `rumo-postgres`: Database, PostgreSQL 18, acesso privado, banco `rumo`, volume persistente em `/var/lib/postgresql`.
- `rumo-application`: Application vinculada ao repositório Git, branch `main`, Build Pack Docker Compose.

O banco é independente do ciclo de deploy da aplicação. Confirme a rede do banco no servidor. O Compose conecta somente a migration e o backend à rede externa `banco`; o Nginx do admin acessa o backend pela rede interna da aplicação.

## 2. Configuração da aplicação

- Base Directory: `/`
- Docker Compose Location: `/compose.coolify.yaml`
- Deployment: normal (não Raw).
- Destination: a mesma do PostgreSQL.
- Não é necessário publicar portas no host.
- O Compose declara explicitamente a rede externa do banco; não habilite uma segunda conexão com a rede de destino apenas para duplicar essa configuração. Confira no Compose gerado se `migration` e `backend` compartilham a rede real do PostgreSQL, e se o proxy está na rede da aplicação.
- Não habilite deploy automático ou previews antes do primeiro deploy validado. Previews não devem usar o banco de produção.

Domínios de produção (API conforme o exemplo Flutter e admin sugerido):

| Serviço | Domínio configurado no Coolify |
| --- | --- |
| backend | `https://rumo.andreluizdelima.com.br:3000` |
| admin | `https://admin-rumo.andreluizdelima.com.br:80` |

Os sufixos de porta indicam o destino interno ao Coolify. O acesso público é via HTTPS padrão, sem essas portas. Confirme os registros DNS e o certificado. Não configure domínio para `migration`.

## 3. Variáveis de ambiente

Preencha em Environment Variables da Application. Use a mesma senha de cada role no provisionamento e na implantação. Gere segredos aleatórios e distintos (por exemplo, `openssl rand -hex 32`). Não faça commit de credenciais.

| Variável | Valor |
| --- | --- |
| DB_NETWORK | coolify (confirme a rede do banco) |
| DB_DATABASE_HOST | w8v4t4hdqkwyucvb4pj2gtch |
| DB_DATABASE_PORT | 5432 |
| DB_DATABASE_DATABASE | rumo |
| DB_DATABASE_PASSWORD | senha forte exclusiva de rumo_app |
| DB_MIGRATION_PASSWORD | senha forte exclusiva de rumo_owner |
| JWT_SECRET | segredo forte e persistente |
| SEED_ADMIN_NOME | Administrador |
| SEED_ADMIN_EMAIL | e-mail do primeiro admin |
| SEED_ADMIN_PASSWORD | senha forte do primeiro admin |
| CORS_ORIGINS | vazio (admin usa proxy /api; Flutter nativo não depende de CORS) |

Os demais valores possuem defaults no Compose. Credenciais do superusuário PostgreSQL não devem ser adicionadas à Application. O username dos roles é definido no Compose.

## 4. Primeiro deploy: provisionar os roles

Use o script já versionado no projeto, em um checkout da mesma versão na VPS (com acesso à rede Docker do PostgreSQL). Não execute no Mac sem acesso a essa rede.

Na raiz do checkout, crie um arquivo temporário ignorado pelo Git, preenchendo os valores a partir de `.env.deploy.example`:

```sh
umask 077
cp .env.deploy.example .env.deploy
chmod 600 .env.deploy
```

Preencha DB_NETWORK, DB_DATABASE_HOST, DB_DATABASE_PORT, DB_DATABASE_DATABASE, DB_DATABASE_PASSWORD, DB_MIGRATION_PASSWORD, DB_SUPERUSER_USERNAME, DB_SUPERUSER_PASSWORD, SEED_ADMIN_EMAIL, SEED_ADMIN_PASSWORD e JWT_SECRET. Os valores dos roles devem coincidir com os configurados na Application.

Execute somente o job de provisionamento, usando o Compose convencional:

```sh
docker compose --env-file .env.deploy --profile primeiro-deploy run --rm --build roles
```

Confirme a mensagem de sucesso dos roles. Não execute `docker compose up` convencional na VPS, pois a Application do Coolify fará a implantação. Remova o arquivo temporário de credenciais após o provisionamento, somente depois de confirmar que as senhas necessárias estão seguras no Coolify.

Os roles são: `rumo_owner` (proprietário das tabelas/migrations) e `rumo_app` (runtime da API, sem BYPASSRLS e sem ownership). O script é idempotente, mas uma execução posterior pode alterar suas senhas; não execute indiscriminadamente.

## 5. Implantar e validar

No Coolify, configure os domínios, variáveis e revise o Compose gerado antes de clicar Deploy.

Ordem esperada:

1. migration: aplica migrations como rumo_owner e termina com código 0;
2. backend: inicia como rumo_app e fica healthy;
3. admin: inicia depois do backend healthy.

A propriedade `exclude_from_hc` é específica do Coolify e evita que um job encerrado seja considerado falha permanente do stack. Ela não substitui `service_completed_successfully`.

Valide por HTTPS:

```sh
curl -fsS https://rumo.andreluizdelima.com.br/health
curl -fsS https://admin-rumo.andreluizdelima.com.br/api/health
```

Ambas devem retornar `{"status":"ok"}`. Verifique também login no admin, isolamento de carteiras entre dois usuários de teste, conexão com o app Flutter e rate limiting atrás do proxy (a configuração atual do NestJS ainda não declara trust proxy).

Após confirmar que a migration DadosIniciais foi aplicada, as variáveis SEED_ADMIN_EMAIL e SEED_ADMIN_PASSWORD podem ser limpas da configuração da Application. Preserve as credenciais dos roles e JWT_SECRET.

Configure backups protegidos e teste restauração. O backup do banco isolado não inclui roles globais do PostgreSQL: recrie os roles com os atributos corretos antes de restaurar, preservando owners e grants, ou faça backup adequado dos roles de forma segura. Valide o RLS depois de uma restauração.

Habilite webhook/auto-deploy da main somente após a validação funcional.
