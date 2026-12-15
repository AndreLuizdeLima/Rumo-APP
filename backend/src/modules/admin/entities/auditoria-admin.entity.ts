import {
  Column,
  CreateDateColumn,
  Entity,
  Index,
  PrimaryGeneratedColumn,
} from 'typeorm';

@Entity('auditoria_admin')
export class AuditoriaAdmin {
  @PrimaryGeneratedColumn('uuid') id!: string;

  @Index() @Column({ type: 'uuid', nullable: true }) adminId!: string | null;

  @Column({ length: 60 }) acao!: string;

  @Index()
  @Column({ type: 'uuid', nullable: true })
  usuarioAlvoId!: string | null;

  @Column({ type: 'jsonb', default: {} }) detalhes!: Record<string, unknown>;

  @CreateDateColumn({ type: 'timestamptz', precision: 3 }) criadoEm!: Date;
}
