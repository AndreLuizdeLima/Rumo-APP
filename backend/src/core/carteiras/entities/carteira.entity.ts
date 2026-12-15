import { Column, CreateDateColumn, Entity, PrimaryColumn } from 'typeorm';

@Entity('carteira')
export class Carteira {
  @PrimaryColumn('uuid') id!: string;

  @Column({ length: 100 }) nome!: string;

  @Column({ length: 3, default: 'BRL' }) moeda!: string;

  @CreateDateColumn({ type: 'timestamptz', precision: 3 }) criadoEm!: Date;
}
