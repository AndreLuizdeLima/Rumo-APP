import type { ClsStore } from 'nestjs-cls';

/** Valores da requisição guardados no nestjs-cls. */
export interface ContextoRequisicao extends ClsStore {
  usuarioId?: string;
  carteiraId?: string;
}
