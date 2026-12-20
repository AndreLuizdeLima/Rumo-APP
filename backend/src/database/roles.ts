import { DataSource } from 'typeorm';
import { obrigatoria } from '@/config/env';

/**
 * Primeiro deploy: cria o banco e os roles do Rumo usando o superusuário do Postgres.
 * Idempotente; rodar de novo só sincroniza as senhas e os atributos.
 * rumo_owner: dono das tabelas, roda as migrations.
 * rumo_app: usuário da aplicação, sem BYPASSRLS e sem ser dono (o RLS depende disso).
 */
const conexao = () => ({
  host: obrigatoria('DB_DATABASE_HOST'),
  port: Number(process.env.DB_DATABASE_PORT ?? 5432),
  user: obrigatoria('DB_SUPERUSER_USERNAME'),
  password: obrigatoria('DB_SUPERUSER_PASSWORD'),
});

const ident = (nome: string) => `"${nome.replace(/"/g, '""')}"`;

type Conexao = DataSource;

function conectar(database: string): Promise<Conexao> {
  const { host, port, user, password } = conexao();
  return new DataSource({
    type: 'postgres',
    host,
    port,
    username: user,
    password,
    database,
    logging: false,
  }).initialize();
}

const existe = async (db: Conexao, sql: string, params: string[]) =>
  (await db.query<unknown[]>(sql, params)).length > 0;

/** O banco "postgres" pode ter sido removido; o template1 sempre existe. */
async function conectarManutencao() {
  const preferido = process.env.DB_SUPERUSER_DATABASE?.trim();
  if (preferido) return conectar(preferido);
  try {
    return await conectar('postgres');
  } catch {
    return conectar('template1');
  }
}

async function garantirRole(db: Conexao, role: string, senha: string) {
  const acao = (await existe(db, 'SELECT 1 FROM pg_roles WHERE rolname = $1', [
    role,
  ]))
    ? 'ALTER'
    : 'CREATE';
  const [{ sql }] = await db.query<{ sql: string }[]>(
    `SELECT format('${acao} ROLE %I LOGIN NOSUPERUSER NOCREATEDB NOCREATEROLE NOBYPASSRLS PASSWORD %L', $1::text, $2::text) AS sql`,
    [role, senha],
  );
  await db.query(sql);
}

async function criarRoles() {
  const banco = process.env.DB_DATABASE_DATABASE?.trim() || 'rumo';
  const owner = obrigatoria('DB_MIGRATION_USERNAME');
  const app = obrigatoria('DB_DATABASE_USERNAME');

  const superusuario = obrigatoria('DB_SUPERUSER_USERNAME');
  if (new Set([owner, app, superusuario]).size !== 3)
    throw new Error(
      'DB_DATABASE_USERNAME, DB_MIGRATION_USERNAME e DB_SUPERUSER_USERNAME precisam ser diferentes (o RLS não vale para o superusuário).',
    );

  const manutencao = await conectarManutencao();
  try {
    await garantirRole(manutencao, owner, obrigatoria('DB_MIGRATION_PASSWORD'));
    await garantirRole(manutencao, app, obrigatoria('DB_DATABASE_PASSWORD'));
    const bancoExiste = await existe(
      manutencao,
      'SELECT 1 FROM pg_database WHERE datname = $1',
      [banco],
    );
    if (!bancoExiste) await manutencao.query(`CREATE DATABASE ${ident(banco)}`);
    await manutencao.query(
      `ALTER DATABASE ${ident(banco)} OWNER TO ${ident(owner)}`,
    );
    await manutencao.query(
      `REVOKE ALL ON DATABASE ${ident(banco)} FROM PUBLIC`,
    );
    await manutencao.query(
      `GRANT CONNECT ON DATABASE ${ident(banco)} TO ${ident(app)}`,
    );
  } finally {
    await manutencao.destroy();
  }

  const alvo = await conectar(banco);
  try {
    await alvo.query(`ALTER SCHEMA public OWNER TO ${ident(owner)}`);
    await alvo.query('REVOKE ALL ON SCHEMA public FROM PUBLIC');
    await alvo.query(`GRANT USAGE ON SCHEMA public TO ${ident(app)}`);
  } finally {
    await alvo.destroy();
  }
  console.log(`Roles ${owner} e ${app} prontos no banco ${banco}.`);
}

criarRoles().catch((erro: unknown) => {
  // Não imprime a query: ela pode conter senhas.
  const mensagem = erro instanceof Error ? erro.message : String(erro);
  console.error(`Falha ao criar os roles: ${mensagem.split('\n')[0]}`);
  process.exitCode = 1;
});
