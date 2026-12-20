import { Column, Entity } from 'typeorm';
import { TipoConta } from '../financeiro.enums';
import { EntidadeCarteira } from './entidade-carteira';

/** O saldo não é coluna: é calculado a partir das transações. */
@Entity('conta')
export class Conta extends EntidadeCarteira {
  @Column({ length: 100 }) nome!: string;

  @Column({ type: 'varchar', length: 20 }) tipo!: TipoConta;

  @Column({ type: 'varchar', length: 7, nullable: true }) cor!: string | null;

  @Column({ type: 'varchar', length: 50, nullable: true })
  icone!: string | null;

  @Column({ type: 'varchar', length: 3, nullable: true })
  bancoCodigo!: string | null;

  @Column({ type: 'varchar', length: 100, nullable: true })
  bancoNome!: string | null;

  @Column({ default: true }) incluirNoSaldoTotal!: boolean;

  @Column({ default: false }) arquivada!: boolean;
}
