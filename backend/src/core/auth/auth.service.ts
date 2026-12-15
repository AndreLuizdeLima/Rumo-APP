import { randomUUID } from 'node:crypto';
import {
  ConflictException,
  Inject,
  Injectable,
  UnauthorizedException,
} from '@nestjs/common';
import type { ConfigType } from '@nestjs/config';
import { JwtService } from '@nestjs/jwt';
import { InjectRepository } from '@nestjs/typeorm';
import { Repository } from 'typeorm';
import { CarteiraTransacaoService } from '@/core/carteiras/carteira-transacao.service';
import { CarteirasService } from '@/core/carteiras/carteiras.service';
import { PapelUsuario, User } from '@/core/users/entities/user.entity';
import { ImplantacaoCarteiraService } from '@/modules/financeiro/operacoes/implantacao-carteira.service';
import { violouUnicidade } from '@/shared/database-errors';
import jwtConfig from './config/jwt.config';
import { CadastroDto } from './dto/cadastro.dto';
import { LoginDto } from './dto/login.dto';
import { TokenPayLoadDto, TokenType } from './dto/token-payload.dto';
import { HashingService } from './hashing/hashing.service';

export interface AuthTokens {
  accessToken: string;
  refreshToken: string;
}

export interface AccessToken {
  accessToken: string;
}

const REFRESH_INVALIDO = 'Refresh token inválido.';

@Injectable()
export class AuthService {
  constructor(
    @InjectRepository(User)
    private readonly userRepository: Repository<User>,
    private readonly hashingService: HashingService,
    private readonly jwtService: JwtService,
    private readonly carteiras: CarteirasService,
    private readonly carteiraTransacao: CarteiraTransacaoService,
    private readonly implantacao: ImplantacaoCarteiraService,
    @Inject(jwtConfig.KEY)
    private readonly jwtConfiguration: ConfigType<typeof jwtConfig>,
  ) {}

  async cadastro(dto: CadastroDto): Promise<AuthTokens> {
    const email = dto.email.trim().toLowerCase();
    const passwordHash = await this.hashingService.hash(dto.password);
    const carteiraId = randomUUID();
    try {
      return await this.carteiraTransacao.executarNaCarteira(
        carteiraId,
        async (manager) => {
          if (await manager.existsBy(User, { email }))
            throw new ConflictException('E-mail já cadastrado.');
          const user = await manager.save(
            manager.create(User, {
              nome: dto.nome.trim(),
              email,
              passwordHash,
              papel: PapelUsuario.USUARIO,
              isActive: true,
              ultimoAcessoEm: new Date(),
            }),
          );
          await this.carteiras.criar(manager, {
            id: carteiraId,
            nome: 'Minha carteira',
            donoId: user.id,
          });
          await this.implantacao.criarDadosIniciais(
            manager,
            carteiraId,
            user.id,
          );
          return this.emitirTokens(user);
        },
      );
    } catch (erro) {
      if (violouUnicidade(erro))
        throw new ConflictException('E-mail já cadastrado.');
      throw erro;
    }
  }

  async login(dto: LoginDto): Promise<AuthTokens> {
    const user = await this.userRepository
      .createQueryBuilder('u')
      .addSelect('u.passwordHash')
      .where({ email: dto.email.trim().toLowerCase(), isActive: true })
      .getOne();

    if (
      !user ||
      !(await this.hashingService.compare(dto.password, user.passwordHash))
    ) {
      throw new UnauthorizedException('Credenciais inválidas.');
    }

    await this.userRepository.update(user.id, { ultimoAcessoEm: new Date() });
    return this.emitirTokens(user);
  }

  /** Refresh stateless: valida o JWT e emite um novo access token. */
  async refresh(refreshToken: string): Promise<AccessToken> {
    let payload: TokenPayLoadDto;
    try {
      payload =
        await this.jwtService.verifyAsync<TokenPayLoadDto>(refreshToken);
    } catch {
      throw new UnauthorizedException(REFRESH_INVALIDO);
    }
    if (payload.tokenType !== 'refresh')
      throw new UnauthorizedException(REFRESH_INVALIDO);

    const user = await this.userRepository.findOneBy({
      id: payload.sub,
      isActive: true,
    });
    if (!user) throw new UnauthorizedException(REFRESH_INVALIDO);

    return { accessToken: await this.assinar(user, 'access') };
  }

  private async emitirTokens(
    user: Pick<User, 'id' | 'email' | 'papel'>,
  ): Promise<AuthTokens> {
    const [accessToken, refreshToken] = await Promise.all([
      this.assinar(user, 'access'),
      this.assinar(user, 'refresh'),
    ]);
    return { accessToken, refreshToken };
  }

  private assinar(
    user: Pick<User, 'id' | 'email' | 'papel'>,
    tokenType: TokenType,
  ): Promise<string> {
    const payload: Pick<
      TokenPayLoadDto,
      'sub' | 'email' | 'tokenType' | 'papel'
    > = { sub: user.id, email: user.email, tokenType, papel: user.papel };
    return this.jwtService.signAsync(payload, {
      expiresIn:
        tokenType === 'refresh'
          ? this.jwtConfiguration.refreshTokenTtl
          : this.jwtConfiguration.accessTokenTtl,
    });
  }
}
