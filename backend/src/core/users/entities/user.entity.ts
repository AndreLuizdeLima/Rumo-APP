import {
  Column,
  CreateDateColumn,
  Entity,
  PrimaryGeneratedColumn,
  UpdateDateColumn,
} from 'typeorm';

export enum PapelUsuario {
  USUARIO = 'USUARIO',
  ADMIN = 'ADMIN',
}

/** Diferente do Fluxo: sem relações inversas com entidades financeiras. */
@Entity('user')
export class User {
  @PrimaryGeneratedColumn('uuid') id!: string;

  @Column({ length: 100 }) nome!: string;

  @Column({ length: 255, unique: true }) email!: string;

  @Column({ length: 255, select: false }) passwordHash!: string;

  @Column({ type: 'varchar', length: 20, default: PapelUsuario.USUARIO })
  papel!: PapelUsuario;

  @Column({ default: true }) isActive!: boolean;

  @Column({ type: 'timestamptz', precision: 3, nullable: true })
  ultimoAcessoEm!: Date | null;

  @CreateDateColumn({ type: 'timestamptz', precision: 3 }) createDate!: Date;

  @UpdateDateColumn({ type: 'timestamptz', precision: 3 }) updateDate!: Date;
}
