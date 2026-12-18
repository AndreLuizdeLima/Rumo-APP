import { Activity, ArrowLeftRight, Landmark, Receipt, Users, Wallet } from "lucide-react";
import CardInfoIcon from "@/components/CardInfoIcon";
import { formatarNumero } from "@/lib/formatos";
import type { Metricas } from "../model/metricas";

type Props = { metricas?: Metricas; carregando: boolean };

export const IndicadoresView = ({ metricas, carregando }: Props) => {
  const valor = (n?: number) => (n === undefined ? "—" : formatarNumero(n));
  return (
    <>
      <div className="grid gap-4 sm:grid-cols-2 xl:grid-cols-4">
        <CardInfoIcon title="Total de clientes" value={valor(metricas?.usuarios.total)} icon={<Users />} color="blue" loading={carregando} />
        <CardInfoIcon title="Ativos em 30 dias" value={valor(metricas?.usuarios.ativos30Dias)} icon={<Activity />} color="green" loading={carregando} />
        <CardInfoIcon title="Carteiras" value={valor(metricas?.uso.carteiras)} icon={<Wallet />} color="amber" loading={carregando} />
        <CardInfoIcon title="Transações em 30 dias" value={valor(metricas?.uso.transacoesUltimos30Dias)} icon={<ArrowLeftRight />} color="gray" loading={carregando} />
      </div>
      <div className="grid gap-4 sm:grid-cols-2">
        <CardInfoIcon title="Contas" value={valor(metricas?.uso.contas)} icon={<Landmark />} color="gray" loading={carregando} detail="Contas cadastradas em todas as carteiras" />
        <CardInfoIcon title="Transações totais" value={valor(metricas?.uso.transacoes)} icon={<Receipt />} color="gray" loading={carregando} detail="Desde o início da plataforma" />
      </div>
    </>
  );
};
