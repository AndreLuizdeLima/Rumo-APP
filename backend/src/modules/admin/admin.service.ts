import { Injectable } from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { DataSource, Repository } from 'typeorm';
import { UsersService } from '@/core/users/users.service';
import { paginar } from '@/shared/dto/pagination-query.dto';
import { ListarUsuariosAdminDto } from './dto/admin.dto';
import { AuditoriaAdmin } from './entities/auditoria-admin.entity';

/**
 * Painel administrativo: gerencia contas de usuário, nunca dados financeiros.
 * Métricas financeiras vêm só da função agregada SECURITY DEFINER.
 */
@Injectable()
export class AdminService {
  constructor(
    @InjectRepository(AuditoriaAdmin)
    private readonly auditoria: Repository<AuditoriaAdmin>,
    private readonly dataSource: DataSource,
    private readonly users: UsersService,
  ) {}

  async listarUsuarios(filtro: ListarUsuariosAdminDto) {
    const [usuarios, total] = await this.users.listarParaAdmin(
      filtro,
      filtro.busca,
    );
    return paginar(
      usuarios.map((u) => ({
        id: u.id,
        nome: u.nome,
        email: u.email,
        papel: u.papel,
        isActive: u.isActive,
        createDate: u.createDate,
        ultimoAcessoEm: u.ultimoAcessoEm,
      })),
      total,
      filtro,
    );
  }

  async definirAtivo(adminId: string, usuarioId: string, isActive: boolean) {
    const user = await this.users.definirAtivo(usuarioId, isActive);
    await this.registrar(
      adminId,
      isActive ? 'ATIVAR_USUARIO' : 'DESATIVAR_USUARIO',
      usuarioId,
      {},
    );
    return { id: user.id, isActive: user.isActive };
  }

  async metricas() {
    const contas = await this.users.metricasConta();
    const [financeiro] = await this.dataSource.query<
      {
        carteiras: number;
        contas: number;
        transacoes: number;
        transacoesUltimos30Dias: number;
      }[]
    >('SELECT * FROM rumo_metricas_agregadas()');
    return { usuarios: contas, uso: financeiro };
  }

  private async registrar(
    adminId: string,
    acao: string,
    usuarioAlvoId: string,
    detalhes: Record<string, unknown>,
  ) {
    await this.auditoria.save(
      this.auditoria.create({ adminId, acao, usuarioAlvoId, detalhes }),
    );
  }
}
