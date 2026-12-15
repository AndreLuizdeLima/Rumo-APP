import { SetMetadata } from '@nestjs/common';
import type { PapelUsuario } from '@/core/users/entities/user.entity';

export const ROLES_KEY = 'roles';
export const Roles = (...papeis: `${PapelUsuario}`[]) =>
  SetMetadata(ROLES_KEY, papeis);
