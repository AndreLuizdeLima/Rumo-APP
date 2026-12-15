import { registerAs } from '@nestjs/config';

export default registerAs('financeiro', () => ({
  timezone: process.env.FINANCEIRO_TIMEZONE || 'America/Sao_Paulo',
}));
