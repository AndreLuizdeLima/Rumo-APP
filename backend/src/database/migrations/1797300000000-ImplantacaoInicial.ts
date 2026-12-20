import type { MigrationInterface, QueryRunner } from 'typeorm';

/** Tabelas financeiras: isoladas por carteira via Row Level Security. */
export const TABELAS_FINANCEIRAS = ['conta', 'categoria', 'transacao'] as const;

/** Tabelas sem RLS: o acesso é controlado na aplicação. */
const TABELAS_SEM_RLS = [
  'user',
  'carteira',
  'membro_carteira',
  'auditoria_admin',
] as const;

const TIMESTAMPS_FINANCEIROS = `
  "criadoPorId" uuid REFERENCES "user"("id") ON DELETE SET NULL,
  "criadoEm" timestamptz(3) NOT NULL DEFAULT now(),
  "atualizadoEm" timestamptz(3) NOT NULL DEFAULT now(),
  "excluidoEm" timestamptz(3)`;

export class ImplantacaoInicial1797300000000 implements MigrationInterface {
  name = 'ImplantacaoInicial1797300000000';

  async up(queryRunner: QueryRunner): Promise<void> {
    const [{ existe }] = (await queryRunner.query(
      `SELECT COUNT(*) = 2 AS "existe" FROM pg_roles WHERE rolname IN ('rumo_owner', 'rumo_app')`,
    )) as { existe: boolean }[];
    if (!existe)
      throw new Error(
        'Crie os roles rumo_owner e rumo_app antes de implantar (npm run deploy:roles ou o serviço roles do compose).',
      );

    // ---------- identidade e carteiras (sem RLS) ----------
    await queryRunner.query(`
      CREATE TABLE "user" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "nome" varchar(100) NOT NULL,
        "email" varchar(255) NOT NULL,
        "passwordHash" varchar(255) NOT NULL,
        "papel" varchar(20) NOT NULL DEFAULT 'USUARIO',
        "isActive" boolean NOT NULL DEFAULT true,
        "ultimoAcessoEm" timestamptz(3),
        "createDate" timestamptz(3) NOT NULL DEFAULT now(),
        "updateDate" timestamptz(3) NOT NULL DEFAULT now(),
        CONSTRAINT "user_email_unico" UNIQUE ("email"),
        CONSTRAINT "user_email_minusculo" CHECK ("email" = lower("email")),
        CONSTRAINT "user_papel" CHECK ("papel" IN ('USUARIO', 'ADMIN'))
      )`);

    await queryRunner.query(`
      CREATE TABLE "carteira" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "nome" varchar(100) NOT NULL,
        "moeda" varchar(3) NOT NULL DEFAULT 'BRL',
        "criadoEm" timestamptz(3) NOT NULL DEFAULT now(),
        CONSTRAINT "carteira_moeda" CHECK ("moeda" = 'BRL')
      )`);

    await queryRunner.query(`
      CREATE TABLE "membro_carteira" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "carteiraId" uuid NOT NULL REFERENCES "carteira"("id") ON DELETE CASCADE,
        "usuarioId" uuid NOT NULL REFERENCES "user"("id") ON DELETE CASCADE,
        "papel" varchar(10) NOT NULL,
        "criadoEm" timestamptz(3) NOT NULL DEFAULT now(),
        CONSTRAINT "membro_carteira_unico" UNIQUE ("carteiraId", "usuarioId"),
        CONSTRAINT "membro_carteira_papel" CHECK ("papel" IN ('DONO', 'MEMBRO'))
      )`);
    await queryRunner.query(
      `CREATE INDEX "membro_carteira_usuario" ON "membro_carteira" ("usuarioId")`,
    );

    await queryRunner.query(`
      CREATE TABLE "auditoria_admin" (
        "id" uuid PRIMARY KEY DEFAULT gen_random_uuid(),
        "adminId" uuid REFERENCES "user"("id") ON DELETE SET NULL,
        "acao" varchar(60) NOT NULL,
        "usuarioAlvoId" uuid REFERENCES "user"("id") ON DELETE SET NULL,
        "detalhes" jsonb NOT NULL DEFAULT '{}'::jsonb,
        "criadoEm" timestamptz(3) NOT NULL DEFAULT now()
      )`);
    await queryRunner.query(
      `CREATE INDEX "auditoria_admin_admin" ON "auditoria_admin" ("adminId")`,
    );
    await queryRunner.query(
      `CREATE INDEX "auditoria_admin_alvo" ON "auditoria_admin" ("usuarioAlvoId")`,
    );

    // ---------- financeiro (com RLS) ----------
    await queryRunner.query(`
      CREATE TABLE "conta" (
        "id" uuid PRIMARY KEY,
        "carteiraId" uuid NOT NULL REFERENCES "carteira"("id") ON DELETE CASCADE,
        "nome" varchar(100) NOT NULL,
        "tipo" varchar(20) NOT NULL,
        "cor" varchar(7),
        "icone" varchar(50),
        "incluirNoSaldoTotal" boolean NOT NULL DEFAULT true,
        "arquivada" boolean NOT NULL DEFAULT false,
        ${TIMESTAMPS_FINANCEIROS},
        CONSTRAINT "conta_carteira_id" UNIQUE ("carteiraId", "id"),
        CONSTRAINT "conta_tipo" CHECK ("tipo" IN ('CORRENTE', 'POUPANCA', 'DINHEIRO', 'INVESTIMENTO'))
      )`);

    await queryRunner.query(`
      CREATE TABLE "categoria" (
        "id" uuid PRIMARY KEY,
        "carteiraId" uuid NOT NULL REFERENCES "carteira"("id") ON DELETE CASCADE,
        "nome" varchar(60) NOT NULL,
        "tipo" varchar(10) NOT NULL,
        "cor" varchar(7),
        "icone" varchar(50),
        "categoriaPaiId" uuid,
        "ordem" integer NOT NULL DEFAULT 0,
        "arquivada" boolean NOT NULL DEFAULT false,
        ${TIMESTAMPS_FINANCEIROS},
        CONSTRAINT "categoria_carteira_id" UNIQUE ("carteiraId", "id"),
        CONSTRAINT "categoria_tipo" CHECK ("tipo" IN ('RECEITA', 'DESPESA')),
        CONSTRAINT "categoria_pai_diferente" CHECK ("categoriaPaiId" <> "id"),
        CONSTRAINT "categoria_pai_mesma_carteira" FOREIGN KEY ("carteiraId", "categoriaPaiId")
          REFERENCES "categoria" ("carteiraId", "id")
      )`);
    await queryRunner.query(
      `CREATE INDEX "categoria_pai" ON "categoria" ("carteiraId", "categoriaPaiId")`,
    );

    await queryRunner.query(`
      CREATE TABLE "transacao" (
        "id" uuid PRIMARY KEY,
        "carteiraId" uuid NOT NULL REFERENCES "carteira"("id") ON DELETE CASCADE,
        "tipo" varchar(15) NOT NULL,
        "origem" varchar(15) NOT NULL DEFAULT 'MANUAL',
        "descricao" varchar(255) NOT NULL,
        "valor" numeric(19,2) NOT NULL,
        "data" date NOT NULL,
        "contaOrigemId" uuid,
        "contaDestinoId" uuid,
        "categoriaId" uuid,
        "observacao" text,
        ${TIMESTAMPS_FINANCEIROS},
        CONSTRAINT "transacao_valor_positivo" CHECK ("valor" > 0),
        CONSTRAINT "transacao_origem" CHECK ("origem" IN ('MANUAL', 'SALDO_INICIAL', 'AJUSTE')),
        CONSTRAINT "transacao_contas_por_tipo" CHECK (
          ("tipo" = 'ENTRADA' AND "contaOrigemId" IS NULL AND "contaDestinoId" IS NOT NULL)
          OR ("tipo" = 'SAIDA' AND "contaOrigemId" IS NOT NULL AND "contaDestinoId" IS NULL)
          OR ("tipo" = 'TRANSFERENCIA' AND "contaOrigemId" IS NOT NULL AND "contaDestinoId" IS NOT NULL
              AND "contaOrigemId" <> "contaDestinoId" AND "categoriaId" IS NULL)
        ),
        CONSTRAINT "transacao_conta_origem_mesma_carteira" FOREIGN KEY ("carteiraId", "contaOrigemId")
          REFERENCES "conta" ("carteiraId", "id"),
        CONSTRAINT "transacao_conta_destino_mesma_carteira" FOREIGN KEY ("carteiraId", "contaDestinoId")
          REFERENCES "conta" ("carteiraId", "id"),
        CONSTRAINT "transacao_categoria_mesma_carteira" FOREIGN KEY ("carteiraId", "categoriaId")
          REFERENCES "categoria" ("carteiraId", "id")
      )`);
    await queryRunner.query(
      `CREATE INDEX "transacao_data" ON "transacao" ("carteiraId", "data")`,
    );
    for (const coluna of ['contaOrigemId', 'contaDestinoId', 'categoriaId'])
      await queryRunner.query(
        `CREATE INDEX "transacao_${coluna}" ON "transacao" ("carteiraId", "${coluna}")`,
      );

    for (const tabela of TABELAS_FINANCEIRAS) {
      // Índice para a sincronização incremental (e para filtrar por carteira).
      await queryRunner.query(
        `CREATE INDEX "${tabela}_sincronizacao" ON "${tabela}" ("carteiraId", "atualizadoEm")`,
      );
      await queryRunner.query(
        `ALTER TABLE "${tabela}" ENABLE ROW LEVEL SECURITY`,
      );
      await queryRunner.query(
        `ALTER TABLE "${tabela}" FORCE ROW LEVEL SECURITY`,
      );
      await queryRunner.query(`
        CREATE POLICY isolamento_carteira ON "${tabela}"
          USING ("carteiraId" = NULLIF(current_setting('app.carteira_id', true), '')::uuid)
          WITH CHECK ("carteiraId" = NULLIF(current_setting('app.carteira_id', true), '')::uuid)`);
      // Só a função de métricas (dona: rumo_owner) liga esta flag, e só para leitura.
      await queryRunner.query(`
        CREATE POLICY metricas_agregadas ON "${tabela}" FOR SELECT TO rumo_owner
          USING (current_setting('app.metricas_agregadas', true) = 'on')`);
    }

    // ---------- métricas agregadas para o admin ----------
    await queryRunner.query(`
      CREATE FUNCTION rumo_metricas_agregadas()
      RETURNS TABLE ("carteiras" integer, "contas" integer, "transacoes" integer, "transacoesUltimos30Dias" integer)
      LANGUAGE plpgsql VOLATILE SECURITY DEFINER
      SET search_path = public, pg_temp
      AS $$
      BEGIN
        PERFORM set_config('app.metricas_agregadas', 'on', true);
        RETURN QUERY SELECT
          (SELECT COUNT(*) FROM "carteira")::integer,
          (SELECT COUNT(*) FROM "conta" WHERE "excluidoEm" IS NULL)::integer,
          (SELECT COUNT(*) FROM "transacao" WHERE "excluidoEm" IS NULL)::integer,
          (SELECT COUNT(*) FROM "transacao" WHERE "excluidoEm" IS NULL AND "criadoEm" >= now() - interval '30 days')::integer;
        PERFORM set_config('app.metricas_agregadas', '', true);
      END
      $$`);
    await queryRunner.query(
      `REVOKE ALL ON FUNCTION rumo_metricas_agregadas() FROM PUBLIC`,
    );
    await queryRunner.query(
      `GRANT EXECUTE ON FUNCTION rumo_metricas_agregadas() TO rumo_app`,
    );

    // ---------- permissões do usuário da aplicação ----------
    const tabelasApp = [...TABELAS_SEM_RLS, ...TABELAS_FINANCEIRAS]
      .filter((t) => t !== 'auditoria_admin')
      .map((t) => `"${t}"`)
      .join(', ');
    await queryRunner.query(
      `GRANT SELECT, INSERT, UPDATE, DELETE ON ${tabelasApp} TO rumo_app`,
    );
    // Auditoria é só de inclusão.
    await queryRunner.query(
      `GRANT SELECT, INSERT ON "auditoria_admin" TO rumo_app`,
    );
    await queryRunner.query(
      `GRANT USAGE ON ALL SEQUENCES IN SCHEMA public TO rumo_app`,
    );
  }

  async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(
      `DROP FUNCTION IF EXISTS rumo_metricas_agregadas()`,
    );
    for (const tabela of [
      'transacao',
      'categoria',
      'conta',
      'auditoria_admin',
      'membro_carteira',
      'carteira',
      'user',
    ])
      await queryRunner.query(`DROP TABLE IF EXISTS "${tabela}"`);
  }
}
