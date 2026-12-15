import { createParamDecorator, UnauthorizedException } from '@nestjs/common';
import { ClsServiceManager } from 'nestjs-cls';
import type { ContextoRequisicao } from '../contexto';

/** Id do usuário autenticado, lido do contexto preenchido pelo JwtAuthGuard. */
export const UsuarioAtual = createParamDecorator((): string => {
  const id =
    ClsServiceManager.getClsService<ContextoRequisicao>().get('usuarioId');
  if (!id) throw new UnauthorizedException('Token de acesso não informado.');
  return id;
});
