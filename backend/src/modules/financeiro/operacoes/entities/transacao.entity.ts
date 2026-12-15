import { Column, Entity } from 'typeorm';
import { OrigemTransacao, TipoTransacao } from '../financeiro.enums';
import { EntidadeCarteira } from './entidade-carteira';

/** Check constraints e FKs compostas por carteira estão na migration inicial. */
@Entity('transacao')
export class Transacao extends EntidadeCarteira {
  @Column({ type: 'varchar', length: 15 }) tipo!: TipoTransacao;

  @Column({ type: 'varchar', length: 15, default: OrigemTransacao.MANUAL })
  origem!: OrigemTransacao;

  @Column({ length: 255 }) descricao!: string;

  @Column({ type: 'numeric', precision: 19, scale: 2 }) valor!: string;

  @Column({ type: 'date' }) data!: string;

  @Column({ type: 'uuid', nullable: true }) contaOrigemId!: string | null;

  @Column({ type: 'uuid', nullable: true }) contaDestinoId!: string | null;

  @Column({ type: 'uuid', nullable: true }) categoriaId!: string | null;

  @Column({ type: 'text', nullable: true }) observacao!: string | null;
}
