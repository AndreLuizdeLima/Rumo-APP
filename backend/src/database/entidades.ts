import { Carteira } from '@/core/carteiras/entities/carteira.entity';
import { MembroCarteira } from '@/core/carteiras/entities/membro-carteira.entity';
import { User } from '@/core/users/entities/user.entity';
import { AuditoriaAdmin } from '@/modules/admin/entities/auditoria-admin.entity';
import { Categoria } from '@/modules/financeiro/operacoes/entities/categoria.entity';
import { Conta } from '@/modules/financeiro/operacoes/entities/conta.entity';
import { Transacao } from '@/modules/financeiro/operacoes/entities/transacao.entity';

/** Lista explícita de entidades, usada pela aplicação e pelas migrations. */
export const ENTIDADES = [
  User,
  Carteira,
  MembroCarteira,
  AuditoriaAdmin,
  Conta,
  Categoria,
  Transacao,
];
