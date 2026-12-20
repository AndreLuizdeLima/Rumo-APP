import type { MigrationInterface, QueryRunner } from 'typeorm';

/** Preserva carteiras, tipos e lançamentos já existentes. */
export class BancoOpcionalConta1797700000000 implements MigrationInterface {
  name = 'BancoOpcionalConta1797700000000';

  async up(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`ALTER TABLE conta
      ADD COLUMN "bancoCodigo" varchar(3),
      ADD COLUMN "bancoNome" varchar(100)`);
  }

  async down(queryRunner: QueryRunner): Promise<void> {
    await queryRunner.query(`ALTER TABLE conta
      DROP COLUMN "bancoNome", DROP COLUMN "bancoCodigo"`);
  }
}
