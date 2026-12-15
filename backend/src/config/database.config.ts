import { registerAs } from '@nestjs/config';

export default registerAs('database', () => ({
  host: process.env.DB_DATABASE_HOST ?? 'localhost',
  port: Number(process.env.DB_DATABASE_PORT ?? 5432),
  username: process.env.DB_DATABASE_USERNAME ?? 'rumo_app',
  password: process.env.DB_DATABASE_PASSWORD ?? '',
  database: process.env.DB_DATABASE_DATABASE ?? 'rumo',
  synchronize: process.env.DB_DATABASE_SYNCHRONIZE === 'true',
}));
