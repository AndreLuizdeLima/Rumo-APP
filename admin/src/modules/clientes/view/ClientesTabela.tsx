import { RotateCw } from "lucide-react";
import { Badge } from "@/components/ui/badge";
import { Button } from "@/components/ui/button";
import { Spinner } from "@/components/ui/spinner";
import {
  Pagination,
  PaginationContent,
  PaginationItem,
  PaginationNext,
  PaginationPrevious,
} from "@/components/ui/pagination";
import { formatarData, formatarNumero, formatarRelativo } from "@/lib/formatos";
import type { ClientesViewModel } from "../view-model/useClientesViewModel";

const COLUNAS = ["Nome", "E-mail", "Papel", "Cadastro", "Último acesso", "Status"];

export const ClientesTabela = ({ vm }: { vm: ClientesViewModel }) => {
  if (vm.carregando)
    return (
      <div role="status" className="flex items-center justify-center gap-2 p-10 text-sm text-muted-foreground">
        <Spinner /> Carregando clientes…
      </div>
    );
  if (vm.erro)
    return (
      <div role="alert" className="flex flex-col items-center gap-3 p-8">
        <p className="text-sm text-destructive">{vm.erro}</p>
        <Button variant="outline" onClick={vm.tentarNovamente}>
          <RotateCw /> Tentar novamente
        </Button>
      </div>
    );

  const temAnterior = vm.page > 1;
  const temProxima = !!vm.meta?.hasNextPage;
  const navegar = (alvo: number, ativo: boolean) => (e: React.MouseEvent) => {
    e.preventDefault();
    if (ativo && !vm.atualizando) vm.mudarPagina(alvo);
  };
  const desativado = "pointer-events-none opacity-50";

  return (
    <>
      <div className="overflow-x-auto" aria-busy={vm.atualizando}>
        <table className="w-full text-left text-sm">
          <thead className="border-b bg-muted">
            <tr>
              {COLUNAS.map((c) => (
                <th key={c} scope="col" className="px-4 py-3 font-medium whitespace-nowrap">{c}</th>
              ))}
              <th scope="col" className="px-4 py-3 font-medium">
                <span className="sr-only">Ações</span>
              </th>
            </tr>
          </thead>
          <tbody>
            {vm.clientes.length ? (
              vm.clientes.map((c) => (
                <tr key={c.id} className="border-b last:border-0">
                  <td className="px-4 py-3 font-medium">{c.nome}</td>
                  <td className="px-4 py-3 break-all">{c.email}</td>
                  <td className="px-4 py-3">
                    <Badge variant={c.papel === "ADMIN" ? "info" : "neutral"}>
                      {c.papel === "ADMIN" ? "Admin" : "Usuário"}
                    </Badge>
                  </td>
                  <td className="px-4 py-3 tabular-nums">{formatarData(c.createDate)}</td>
                  <td className="px-4 py-3 whitespace-nowrap">
                    {c.ultimoAcessoEm ? (
                      <time dateTime={c.ultimoAcessoEm} title={formatarData(c.ultimoAcessoEm)}>
                        {formatarRelativo(c.ultimoAcessoEm)}
                      </time>
                    ) : (
                      <span className="text-muted-foreground">Nunca</span>
                    )}
                  </td>
                  <td className="px-4 py-3">
                    <Badge variant={c.isActive ? "success" : "error"}>
                      {c.isActive ? "Ativo" : "Inativo"}
                    </Badge>
                  </td>
                  <td className="px-4 py-3 text-right">
                    {c.id !== vm.meuId && (
                      <Button
                        size="sm"
                        variant={c.isActive ? "destructive" : "outline"}
                        aria-label={`${c.isActive ? "Desativar" : "Reativar"} ${c.nome}`}
                        onClick={() => vm.pedirConfirmacao({ cliente: c, ativar: !c.isActive })}
                      >
                        {c.isActive ? "Desativar" : "Reativar"}
                      </Button>
                    )}
                  </td>
                </tr>
              ))
            ) : (
              <tr>
                <td colSpan={COLUNAS.length + 1} role="status" className="p-8 text-center text-muted-foreground">
                  Nenhum cliente encontrado
                </td>
              </tr>
            )}
          </tbody>
        </table>
      </div>
      <footer className="flex flex-wrap items-center justify-between gap-3 border-t p-4">
        <span className="text-sm text-muted-foreground">
          Página {vm.page} · {formatarNumero(vm.meta?.total ?? 0)} clientes
        </span>
        <Pagination className="mx-0 w-auto">
          <PaginationContent>
            <PaginationItem>
              <PaginationPrevious
                text="Anterior"
                aria-label="Página anterior"
                href={vm.hrefPagina(vm.page - 1)}
                aria-disabled={!temAnterior}
                className={temAnterior ? undefined : desativado}
                onClick={navegar(vm.page - 1, temAnterior)}
              />
            </PaginationItem>
            <PaginationItem>
              <PaginationNext
                text="Próxima"
                aria-label="Próxima página"
                href={vm.hrefPagina(vm.page + 1)}
                aria-disabled={!temProxima}
                className={temProxima ? undefined : desativado}
                onClick={navegar(vm.page + 1, temProxima)}
              />
            </PaginationItem>
          </PaginationContent>
        </Pagination>
      </footer>
    </>
  );
};
