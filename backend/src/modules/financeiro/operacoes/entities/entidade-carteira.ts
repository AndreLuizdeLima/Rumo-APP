import {
  Column,
  CreateDateColumn,
  DeleteDateColumn,
  PrimaryColumn,
  UpdateDateColumn,
} from 'typeorm';

/**
 * Base de toda entidade financeira: pertence a uma carteira (RLS), aceita id
 * gerado no cliente e usa soft delete para a sincronização.
 */
export abstract class EntidadeCarteira {
  @PrimaryColumn('uuid') id!: string;

  @Column('uuid') carteiraId!: string;

  @Column({ type: 'uuid', nullable: true }) criadoPorId!: string | null;

  @CreateDateColumn({ type: 'timestamptz', precision: 3 }) criadoEm!: Date;

  @UpdateDateColumn({ type: 'timestamptz', precision: 3 }) atualizadoEm!: Date;

  @DeleteDateColumn({ type: 'timestamptz', precision: 3 })
  excluidoEm!: Date | null;
}
