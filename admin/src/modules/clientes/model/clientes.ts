import type { Papel } from "@/auth/user-profile";
import { readJson } from "@/lib/http";
import type { Pagina, Request } from "@/lib/paginacao";

export const POR_PAGINA = 20;

export type UsuarioAdmin = {
  id: string;
  nome: string;
  email: string;
  papel: Papel;
  isActive: boolean;
  createDate: string;
  ultimoAcessoEm: string | null;
};

export type FiltroClientes = { page: number; busca: string };

export async function listarClientes(
  request: Request,
  { page, busca }: FiltroClientes,
  signal: AbortSignal,
): Promise<Pagina<UsuarioAdmin>> {
  const params = new URLSearchParams({ page: String(page), limit: String(POR_PAGINA) });
  if (busca) params.set("busca", busca);
  return readJson<Pagina<UsuarioAdmin>>(
    await request(`/admin/usuarios?${params}`, { signal }),
  );
}

export async function definirAtivo(
  request: Request,
  id: string,
  isActive: boolean,
): Promise<{ id: string; isActive: boolean }> {
  return readJson(
    await request(`/admin/usuarios/${encodeURIComponent(id)}/ativo`, {
      method: "PATCH",
      headers: { "Content-Type": "application/json" },
      body: JSON.stringify({ isActive }),
    }),
  );
}
