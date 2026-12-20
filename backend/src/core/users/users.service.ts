import {
  Injectable,
  ForbiddenException,
  NotFoundException,
} from '@nestjs/common';
import { InjectRepository } from '@nestjs/typeorm';
import { DataSource, Repository } from 'typeorm';
import { HashingService } from '@/core/auth/hashing/hashing.service';
import { CarteirasService } from '@/core/carteiras/carteiras.service';
import { PaginationQueryDto } from '@/shared/dto/pagination-query.dto';
import { AlterarSenhaDto } from './dto/alterar-senha.dto';
import { UpdateMeDto } from './dto/update-me.dto';
import { User } from './entities/user.entity';

@Injectable()
export class UsersService {
  constructor(
    @InjectRepository(User)
    private readonly users: Repository<User>,
    private readonly dataSource: DataSource,
    private readonly hashing: HashingService,
    private readonly carteiras: CarteirasService,
  ) {}

  async me(usuarioId: string) {
    const user = await this.buscar(usuarioId);
    return {
      id: user.id,
      nome: user.nome,
      email: user.email,
      papel: user.papel,
      createDate: user.createDate,
      carteiras: await this.carteiras.listarDoUsuario(usuarioId),
    };
  }

  async atualizarMe(usuarioId: string, dto: UpdateMeDto) {
    await this.buscar(usuarioId);
    await this.users.update(usuarioId, { nome: dto.nome.trim() });
    return this.me(usuarioId);
  }

  async alterarSenha(usuarioId: string, dto: AlterarSenhaDto): Promise<void> {
    await this.conferirSenha(usuarioId, dto.senhaAtual);
    await this.users.update(usuarioId, {
      passwordHash: await this.hashing.hash(dto.novaSenha),
    });
  }

  /**
   * Exclusão definitiva (LGPD): apaga carteiras em que é o único membro, com
   * todos os dados financeiros (cascade), e o próprio usuário.
   */
  async excluirConta(usuarioId: string, senha: string): Promise<void> {
    await this.dataSource.transaction(async (manager) => {
      const users = manager.getRepository(User);
      const user = await users
        .createQueryBuilder('u')
        .addSelect('u.passwordHash')
        .where({ id: usuarioId, isActive: true })
        .setLock('pessimistic_write')
        .getOne();
      await this.validarSenha(user, senha);
      await this.carteiras.excluirCarteirasExclusivas(manager, usuarioId);
      const exclusao = await users.delete(usuarioId);
      if (exclusao.affected !== 1)
        throw new NotFoundException('Usuário não encontrado.');
    });
  }

  // ---- uso do painel administrativo (apenas dados de conta) ----

  async listarParaAdmin(pagination: PaginationQueryDto, busca?: string) {
    const q = this.users
      .createQueryBuilder('u')
      .orderBy('u.createDate', 'DESC')
      .skip((pagination.page - 1) * pagination.limit)
      .take(pagination.limit);
    if (busca?.trim())
      q.where('(u.nome ILIKE :busca OR u.email ILIKE :busca)', {
        busca: `%${escaparLike(busca.trim())}%`,
      });
    return q.getManyAndCount();
  }

  async definirAtivo(usuarioId: string, isActive: boolean): Promise<User> {
    const user = await this.buscar(usuarioId);
    await this.users.update(usuarioId, { isActive });
    return { ...user, isActive };
  }

  async metricasConta() {
    const [totais] = await this.users.query<
      { total: number; ativos30Dias: number }[]
    >(
      `SELECT COUNT(*)::int AS "total",
              COUNT(*) FILTER (WHERE "ultimoAcessoEm" >= now() - interval '30 days')::int AS "ativos30Dias"
         FROM "user"`,
    );
    const cadastrosPorMes = await this.users.query<
      { mes: string; total: number }[]
    >(
      `SELECT to_char(m.mes, 'YYYY-MM') AS "mes", COUNT(u.id)::int AS "total"
         FROM generate_series(date_trunc('month', now()) - interval '11 months',
                              date_trunc('month', now()), interval '1 month') AS m(mes)
         LEFT JOIN "user" u ON date_trunc('month', u."createDate") = m.mes
        GROUP BY m.mes ORDER BY m.mes`,
    );
    return { ...totais, cadastrosPorMes };
  }

  async garantirExiste(usuarioId: string): Promise<void> {
    await this.buscar(usuarioId);
  }

  private async buscar(usuarioId: string): Promise<User> {
    const user = await this.users.findOneBy({ id: usuarioId });
    if (!user) throw new NotFoundException('Usuário não encontrado.');
    return user;
  }

  private async conferirSenha(usuarioId: string, senha: string) {
    const user = await this.users
      .createQueryBuilder('u')
      .addSelect('u.passwordHash')
      .where({ id: usuarioId })
      .getOne();
    await this.validarSenha(user, senha);
  }

  private async validarSenha(user: User | null, senha: string) {
    if (!user) throw new NotFoundException('Usuário não encontrado.');
    if (!(await this.hashing.compare(senha, user.passwordHash)))
      throw new ForbiddenException('Senha incorreta.');
  }
}

function escaparLike(texto: string): string {
  return texto.replace(/[\\%_]/g, (c) => `\\${c}`);
}
