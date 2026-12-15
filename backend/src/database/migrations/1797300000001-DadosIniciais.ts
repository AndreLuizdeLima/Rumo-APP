import type { MigrationInterface, QueryRunner } from 'typeorm';
import { hash } from 'bcryptjs';
import { isEmail } from 'class-validator';

/** Cria o primeiro administrador. Admin não é membro de nenhuma carteira. */
export class DadosIniciais1797300000001 implements MigrationInterface {
  name = 'DadosIniciais1797300000001';

  async up(queryRunner: QueryRunner): Promise<void> {
    const nome = process.env.SEED_ADMIN_NOME?.trim() || 'Administrador';
    const email = process.env.SEED_ADMIN_EMAIL?.trim().toLowerCase();
    const password = process.env.SEED_ADMIN_PASSWORD;
    if (
      nome.length > 100 ||
      !email ||
      !isEmail(email) ||
      !password ||
      password.length < 12 ||
      Buffer.byteLength(password, 'utf8') > 72
    ) {
      throw new Error(
        'Defina nome válido, e-mail válido e senha inicial com pelo menos 12 caracteres e no máximo 72 bytes.',
      );
    }
    await queryRunner.query(
      `INSERT INTO "user" ("nome", "email", "passwordHash", "papel", "isActive") VALUES ($1, $2, $3, 'ADMIN', true)`,
      [nome, email, await hash(password, 10)],
    );
  }

  down(): Promise<void> {
    return Promise.reject(
      new Error(
        'Os dados iniciais não são removidos automaticamente. Restaure um backup se necessário.',
      ),
    );
  }
}
