import { readJson } from "@/lib/http";
import type { Request } from "@/lib/paginacao";

export type Metricas = {
  usuarios: {
    total: number;
    ativos30Dias: number;
    cadastrosPorMes: { mes: string; total: number }[];
  };
  uso: {
    carteiras: number;
    contas: number;
    transacoes: number;
    transacoesUltimos30Dias: number;
  };
};

export async function buscarMetricas(
  request: Request,
  signal: AbortSignal,
): Promise<Metricas> {
  return readJson<Metricas>(await request("/admin/metricas", { signal }));
}
