import { RotateCw, ShieldCheck } from "lucide-react";
import { Button } from "@/components/ui/button";
import { useDashboardViewModel } from "./view-model/useDashboardViewModel";
import { IndicadoresView } from "./view/IndicadoresView";
import { CadastrosPorMesView } from "./view/CadastrosPorMesView";

const PageDashboard = () => {
  const vm = useDashboardViewModel();
  return (
    <section className="flex min-w-0 flex-col gap-5 p-4">
      <h1 className="text-2xl font-semibold">Dashboard</h1>
      {vm.erro ? (
        <div
          role="alert"
          className="flex flex-col items-center gap-3 rounded-xl border bg-card p-8"
        >
          <p className="text-sm text-destructive">{vm.erro}</p>
          <Button
            variant="outline"
            onClick={vm.tentarNovamente}
            disabled={vm.recarregando}
          >
            <RotateCw /> Tentar novamente
          </Button>
        </div>
      ) : (
        <>
          <IndicadoresView metricas={vm.metricas} carregando={vm.carregando} />
          <CadastrosPorMesView
            dados={vm.cadastros}
            carregando={vm.carregando}
          />
        </>
      )}
    </section>
  );
};

export default PageDashboard;
