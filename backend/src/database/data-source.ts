import 'reflect-metadata';
import { join } from 'node:path';
import { DataSource } from 'typeorm';
import { ENTIDADES } from './entidades';
import { obrigatoria } from '@/config/env';

/**
 * DataSource das migrations. Conecta como o dono das tabelas (rumo_owner);
 * a aplicação usa rumo_app, sem BYPASSRLS.
 */
export default new DataSource({
  type: 'postgres',
  host: obrigatoria('DB_DATABASE_HOST'),
  port: Number(process.env.DB_DATABASE_PORT ?? 5432),
  username: process.env.DB_MIGRATION_USERNAME,
  password: process.env.DB_MIGRATION_PASSWORD,
  database: process.env.DB_DATABASE_DATABASE ?? 'rumo',
  entities: ENTIDADES,
  migrations: [join(__dirname, 'migrations', '*.js')],
  migrationsTableName: 'implantacao_migrations',
  synchronize: false,
  logging: false,
});
