import {
  createParamDecorator,
  InternalServerErrorException,
} from '@nestjs/common';
import { ClsServiceManager } from 'nestjs-cls';
import type { ContextoRequisicao } from '../contexto';

/** Id da carteira ativa, lido do contexto preenchido pelo CarteiraGuard. */
export const CarteiraAtual = createParamDecorator((): string => {
  const id =
    ClsServiceManager.getClsService<ContextoRequisicao>().get('carteiraId');
  if (!id)
    throw new InternalServerErrorException(
      'Carteira não definida no contexto.',
    );
  return id;
});
