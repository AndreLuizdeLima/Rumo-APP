import { applyDecorators, Controller, UseGuards } from '@nestjs/common';
import { JwtAuthGuard } from '@/core/auth/guards/jwt-auth.guard';
import { CarteiraGuard } from '@/core/carteiras/carteira.guard';

/** Controller financeiro: exige token e define a carteira ativa (CLS + RLS). */
export function FinanceiroController(rota: string) {
  return applyDecorators(
    Controller(rota),
    UseGuards(JwtAuthGuard, CarteiraGuard),
  );
}
