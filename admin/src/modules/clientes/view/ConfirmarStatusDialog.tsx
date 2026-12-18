import { Dialog } from "@base-ui/react/dialog";
import { Power, PowerOff } from "lucide-react";
import { Button } from "@/components/ui/button";
import { Spinner } from "@/components/ui/spinner";
import type { Confirmacao } from "../view-model/useClientesViewModel";

type Props = {
  confirmacao: Confirmacao;
  salvando: boolean;
  fechar: () => void;
  confirmar: () => void;
};

export const ConfirmarStatusDialog = ({ confirmacao, salvando, fechar, confirmar }: Props) => {
  const { cliente, ativar } = confirmacao;
  return (
    <Dialog.Root open onOpenChange={(open) => !open && fechar()}>
      <Dialog.Portal>
        <Dialog.Backdrop className="fixed inset-0 z-50 bg-black/40" />
        <Dialog.Popup
          aria-busy={salvando}
          className="fixed top-1/2 left-1/2 z-50 max-h-[90svh] w-[calc(100%-2rem)] max-w-md -translate-x-1/2 -translate-y-1/2 overflow-y-auto rounded-xl border bg-popover p-6 text-popover-foreground shadow-lg"
        >
          <Dialog.Title className="text-lg font-semibold">
            {ativar ? "Reativar cliente" : "Desativar cliente"}
          </Dialog.Title>
          <Dialog.Description className="mt-2 text-sm text-muted-foreground">
            {ativar
              ? "O cliente voltará a conseguir entrar no Rumo."
              : "O cliente não conseguirá mais entrar. Sessões abertas expiram em até 15 minutos."}
          </Dialog.Description>
          <div className="mt-4 flex flex-col gap-1 rounded-lg border bg-muted/30 p-3">
            <span className="font-medium wrap-break-word">{cliente.nome}</span>
            <span className="text-sm break-all text-muted-foreground">{cliente.email}</span>
          </div>
          <div className="mt-5 flex flex-wrap justify-end gap-2">
            <Button type="button" variant="outline" disabled={salvando} onClick={fechar}>
              Voltar
            </Button>
            <Button
              type="button"
              variant={ativar ? "default" : "destructive"}
              disabled={salvando}
              onClick={confirmar}
            >
              {salvando ? <Spinner /> : ativar ? <Power /> : <PowerOff />}
              {salvando ? "Salvando…" : ativar ? "Reativar" : "Desativar"}
            </Button>
          </div>
        </Dialog.Popup>
      </Dialog.Portal>
    </Dialog.Root>
  );
};
