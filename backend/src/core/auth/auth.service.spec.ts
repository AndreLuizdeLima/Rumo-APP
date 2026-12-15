import { describe, expect, it, jest } from '@jest/globals';
import { UnauthorizedException } from '@nestjs/common';
import { AuthService } from './auth.service';

type Fn = (...args: any[]) => any;

const USUARIO = '22222222-2222-4222-8222-222222222222';

function setup(
  payload: Record<string, unknown> | Error = {
    sub: USUARIO,
    tokenType: 'refresh',
  },
  usuario: Record<string, unknown> | null = {
    id: USUARIO,
    email: 'a@x.com',
    papel: 'USUARIO',
  },
) {
  const users = {
    findOneBy: jest.fn<Fn>(() => Promise.resolve(usuario)),
  };
  const jwt = {
    verifyAsync: jest.fn<Fn>(() =>
      payload instanceof Error
        ? Promise.reject(payload)
        : Promise.resolve(payload),
    ),
    signAsync: jest.fn<Fn>((p: { tokenType: string }) =>
      Promise.resolve(`novo-${p.tokenType}`),
    ),
  };
  const service = new AuthService(
    users as never,
    {} as never,
    jwt as never,
    {} as never,
    {} as never,
    {} as never,
    { accessTokenTtl: 900, refreshTokenTtl: 2592000 } as never,
  );
  return { service, users, jwt };
}

describe('AuthService.refresh', () => {
  it('emite um novo access token para usuário ativo', async () => {
    const { service, users, jwt } = setup();

    await expect(service.refresh('token')).resolves.toEqual({
      accessToken: 'novo-access',
    });
    expect(users.findOneBy).toHaveBeenCalledWith({
      id: USUARIO,
      isActive: true,
    });
    expect(jwt.signAsync).toHaveBeenCalledWith(
      expect.objectContaining({ sub: USUARIO, tokenType: 'access' }),
      { expiresIn: 900 },
    );
  });

  it('rejeita token inválido ou expirado', async () => {
    const { service } = setup(new Error('jwt expired'));
    await expect(service.refresh('token')).rejects.toThrow(
      UnauthorizedException,
    );
  });

  it('rejeita access token usado como refresh', async () => {
    const { service, users } = setup({ sub: USUARIO, tokenType: 'access' });
    await expect(service.refresh('token')).rejects.toThrow(
      UnauthorizedException,
    );
    expect(users.findOneBy).not.toHaveBeenCalled();
  });

  it('rejeita usuário inativo ou inexistente', async () => {
    const { service } = setup(undefined, null);
    await expect(service.refresh('token')).rejects.toThrow(
      UnauthorizedException,
    );
  });
});
