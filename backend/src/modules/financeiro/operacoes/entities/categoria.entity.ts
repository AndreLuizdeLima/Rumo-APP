import { Column, Entity } from 'typeorm';
import { TipoCategoria } from '../financeiro.enums';
import { EntidadeCarteira } from './entidade-carteira';

@Entity('categoria')
export class Categoria extends EntidadeCarteira {
  @Column({ length: 60 }) nome!: string;

  @Column({ type: 'varchar', length: 10 }) tipo!: TipoCategoria;

  @Column({ type: 'varchar', length: 7, nullable: true }) cor!: string | null;

  @Column({ type: 'varchar', length: 50, nullable: true })
  icone!: string | null;

  @Column({ type: 'uuid', nullable: true }) categoriaPaiId!: string | null;

  @Column({ type: 'int', default: 0 }) ordem!: number;

  @Column({ default: false }) arquivada!: boolean;
}
