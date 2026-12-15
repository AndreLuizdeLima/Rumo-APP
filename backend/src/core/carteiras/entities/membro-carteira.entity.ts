import {
  Column,
  CreateDateColumn,
  Entity,
  Index,
  PrimaryGeneratedColumn,
  Unique,
} from 'typeorm';

export enum PapelCarteira {
  DONO = 'DONO',
  MEMBRO = 'MEMBRO',
}

@Entity('membro_carteira')
@Unique('membro_carteira_unico', ['carteiraId', 'usuarioId'])
export class MembroCarteira {
  @PrimaryGeneratedColumn('uuid') id!: string;

  @Column('uuid') carteiraId!: string;

  @Index() @Column('uuid') usuarioId!: string;

  @Column({ type: 'varchar', length: 10 }) papel!: PapelCarteira;

  @CreateDateColumn({ type: 'timestamptz', precision: 3 }) criadoEm!: Date;
}
