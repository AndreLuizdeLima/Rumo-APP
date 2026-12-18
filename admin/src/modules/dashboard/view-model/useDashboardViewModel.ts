import { useQuery } from "@tanstack/react-query";
import { useAuth } from "@/auth/useAuth";
import { mensagemDeErro } from "@/lib/erros";
import { formatarMes } from "@/lib/formatos";
import { chaves } from "@/lib/query-keys";
import { buscarMetricas } from "../model/metricas";

export const useDashboardViewModel = () => {
  const { request } = useAuth();
  const { data, isPending, isError, error, refetch, isFetching } = useQuery({
    queryKey: chaves.metricas,
    queryFn: ({ signal }) => buscarMetricas(request, signal),
  });

  const cadastros =
    data?.usuarios.cadastrosPorMes.map(({ mes, total }) => ({
      mes,
      rotulo: formatarMes(mes),
      total,
    })) ?? [];

  return {
    metricas: data,
    cadastros,
    carregando: isPending,
    erro: isError ? mensagemDeErro(error, "Não foi possível carregar as métricas.") : null,
    tentarNovamente: () => void refetch(),
    recarregando: isFetching,
  };
};
