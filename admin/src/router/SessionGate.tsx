import { useEffect } from "react";
import { Navigate, Outlet } from "react-router";
import { useAuth } from "@/auth/useAuth";
import { MENSAGEM_SO_ADMIN } from "@/auth/user-profile";
import { Loading } from "@/components/loading/Loading";
import { Button } from "@/components/ui/button";

const Centro = ({ children }: { children: React.ReactNode }) => (
  <main className="flex min-h-svh items-center justify-center bg-background">
    {children}
  </main>
);

export function SessionGate({ publicOnly = false }: { publicOnly?: boolean }) {
  const { status, user, userLoading, userError, userRetry, logout } =
    useAuth();
  const naoAdmin = status === "authenticated" && user && user.papel !== "ADMIN";

  useEffect(() => {
    if (naoAdmin) logout(MENSAGEM_SO_ADMIN);
  }, [naoAdmin, logout]);

  if (status === "restoring")
    return (
      <Centro>
        <Loading
          title="Restaurando sessão"
          description="Buscando sua sessão. Aguarde um momento…"
        />
      </Centro>
    );
  if (publicOnly)
    return status === "authenticated" ? <Navigate to="/" replace /> : <Outlet />;
  if (status !== "authenticated") return <Navigate to="/login" replace />;
  if (userError)
    return (
      <Centro>
        <div role="alert" className="flex flex-col items-center gap-3">
          <p className="text-sm text-destructive">{userError}</p>
          <div className="flex gap-2">
            <Button variant="outline" onClick={() => logout()}>
              Sair
            </Button>
            <Button onClick={userRetry}>Tentar novamente</Button>
          </div>
        </div>
      </Centro>
    );
  if (userLoading || !user || naoAdmin)
    return (
      <Centro>
        <Loading title="Carregando perfil" />
      </Centro>
    );
  return <Outlet />;
}
