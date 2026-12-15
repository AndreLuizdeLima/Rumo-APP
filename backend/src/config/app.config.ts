import { registerAs } from '@nestjs/config';

export default registerAs('app', () => ({
  port: Number(process.env.PORT ?? 3000),
  producao: process.env.NODE_ENV === 'production',
  corsOrigins: (process.env.CORS_ORIGINS ?? '')
    .split(',')
    .map((origem) => origem.trim())
    .filter(Boolean),
  authRateLimit: Number(process.env.AUTH_RATE_LIMIT ?? 10),
  authRateTtlMs: Number(process.env.AUTH_RATE_TTL_MS ?? 60_000),
}));
