import { useEffect, useState } from "react";
import { keepPreviousData, useMutation, useQuery, useQueryClient } from "@tanstack/react-query";
import { useSearchParams } from "react-router";
import { useAuth } from "@/auth/useAuth";
import { toast } from "@/components/ui/toast";
import { mensagemDeErro } from "@/lib/erros";
import { chaves } from "@/lib/query-keys";
import { definirAtivo, listarClientes, type UsuarioAdmin } from "../model/clientes";

const DEBOUNCE_MS = 300;

export type Confirmacao = { cliente: UsuarioAdmin; ativar: boolean };

const lerPagina = (valor: string | null) => {
  const n = Number(valor);
  return Number.isSafeInteger(n) && n >= 1 ? n : 1;
};

export const useClientesViewModel = () => {
  const { request, user } = useAuth();
  const queryClient = useQueryClient();
  const [searchParams, setSearchParams] = useSearchParams();
  const page = lerPagina(searchParams.get("page"));
  const busca = searchParams.get("busca")?.trim() ?? "";
  const [termo, setTermo] = useState(busca);
  const [buscaAnterior, setBuscaAnterior] = useState(busca);
  // A URL mudou por fora (voltar do navegador, link do menu): o campo acompanha.
  if (busca !== buscaAnterior) {
    setBuscaAnterior(busca);
    if (termo.trim() !== busca) setTermo(busca);
  }
  const [confirmacao, setConfirmacao] = useState<Confirmacao | null>(null);

  // Debounce: só grava a busca na URL 300 ms após a última tecla.
  useEffect(() => {
    const proximo = termo.trim();
    if (proximo === busca) return;
    const id = setTimeout(() => {
      setSearchParams(
        (atual) => {
          const p = new URLSearchParams(atual);
          if (proximo) p.set("busca", proximo);
          else p.delete("busca");
          p.delete("page");
          return p;
        },
        { replace: true },
      );
    }, DEBOUNCE_MS);
    return () => clearTimeout(id);
  }, [termo, busca, setSearchParams]);

  const filtro = { page, busca };
  const { data, isPending, isError, error, refetch, isFetching, isPlaceholderData } = useQuery({
    queryKey: chaves.listaUsuarios(filtro),
    queryFn: ({ signal }) => listarClientes(request, filtro, signal),
    placeholderData: keepPreviousData,
  });

  const mutation = useMutation({
    mutationFn: ({ cliente, ativar }: Confirmacao) => definirAtivo(request, cliente.id, ativar),
    onSuccess: async (_r, { cliente, ativar }) => {
      setConfirmacao(null);
      toast.add({
        type: "success",
        title: ativar ? "Cliente reativado" : "Cliente desativado",
        description: cliente.nome,
      });
      await Promise.all([
        queryClient.invalidateQueries({ queryKey: chaves.usuarios }),
        queryClient.invalidateQueries({ queryKey: chaves.metricas }),
      ]);
    },
  });

  const mudarPagina = (proxima: number) =>
    setSearchParams((atual) => {
      const p = new URLSearchParams(atual);
      if (proxima > 1) p.set("page", String(proxima));
      else p.delete("page");
      return p;
    });

  const hrefPagina = (alvo: number) => {
    const p = new URLSearchParams(searchParams);
    if (alvo > 1) p.set("page", String(alvo));
    else p.delete("page");
    const qs = p.toString();
    return qs ? `?${qs}` : "?";
  };

  return {
    termo,
    setTermo,
    page,
    clientes: data?.data ?? [],
    meta: data?.meta,
    carregando: isPending,
    atualizando: isFetching && isPlaceholderData,
    erro: isError ? mensagemDeErro(error, "Não foi possível carregar os clientes.") : null,
    tentarNovamente: () => void refetch(),
    mudarPagina,
    hrefPagina,
    meuId: user?.id,
    confirmacao,
    pedirConfirmacao: setConfirmacao,
    fecharConfirmacao: () => {
      if (!mutation.isPending) setConfirmacao(null);
    },
    confirmar: () => {
      if (confirmacao) mutation.mutate(confirmacao);
    },
    salvando: mutation.isPending,
  };
};

export type ClientesViewModel = ReturnType<typeof useClientesViewModel>;
