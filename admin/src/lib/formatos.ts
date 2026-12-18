import { format, formatDistanceToNow } from "date-fns";
import { ptBR } from "date-fns/locale";

const numero = new Intl.NumberFormat("pt-BR");

export const formatarNumero = (valor: number) => numero.format(valor);

export const formatarData = (iso: string) =>
  format(new Date(iso), "dd/MM/yyyy", { locale: ptBR });

export const formatarRelativo = (iso: string | null) =>
  iso
    ? formatDistanceToNow(new Date(iso), { addSuffix: true, locale: ptBR })
    : "Nunca";

/** "2026-03" → "mar/26" */
export const formatarMes = (mes: string) => {
  const [ano, m] = mes.split("-").map(Number);
  return format(new Date(ano, m - 1, 1), "MMM/yy", { locale: ptBR });
};
