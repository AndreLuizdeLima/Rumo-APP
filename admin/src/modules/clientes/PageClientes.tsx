import { Search } from "lucide-react";
import { Input } from "@/components/ui/input";
import { useClientesViewModel } from "./view-model/useClientesViewModel";
import { ClientesTabela } from "./view/ClientesTabela";
import { ConfirmarStatusDialog } from "./view/ConfirmarStatusDialog";

const PageClientes = () => {
  const vm = useClientesViewModel();
  return (
    <section className="flex min-w-0 flex-col gap-5 p-4">
      <header className="flex flex-wrap items-center justify-between gap-3">
        <h1 className="text-2xl font-semibold">Clientes</h1>
        <div className="relative w-full sm:w-80">
          <Search aria-hidden="true" className="pointer-events-none absolute top-1/2 left-3 size-4 -translate-y-1/2 text-muted-foreground" />
          <Input
            type="search"
            aria-label="Buscar por nome ou e-mail"
            placeholder="Buscar por nome ou e-mail"
            value={vm.termo}
            onChange={(e) => vm.setTermo(e.target.value)}
            className="h-10 bg-card pl-9"
          />
        </div>
      </header>
      <div className="min-w-0 rounded-xl border bg-card">
        <ClientesTabela vm={vm} />
      </div>
      {vm.confirmacao && (
        <ConfirmarStatusDialog
          confirmacao={vm.confirmacao}
          salvando={vm.salvando}
          fechar={vm.fecharConfirmacao}
          confirmar={vm.confirmar}
        />
      )}
    </section>
  );
};

export default PageClientes;
