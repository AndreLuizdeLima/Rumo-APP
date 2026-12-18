import { readJson } from "@/lib/http";

export type Papel = "USUARIO" | "ADMIN";

export interface UserProfile {
  id: string;
  nome: string;
  email: string;
  papel: Papel;
}

export const MENSAGEM_SO_ADMIN = "Este acesso é exclusivo para administradores.";

/** Lê o papel do payload do JWT, sem validar a assinatura (o backend valida). */
export function papelDoToken(accessToken: string): string | null {
  try {
    const segmento = accessToken.split(".")[1];
    const base64 = segmento.replace(/-/g, "+").replace(/_/g, "/");
    const payload = JSON.parse(
      atob(base64.padEnd(base64.length + ((4 - (base64.length % 4)) % 4), "=")),
    );
    return typeof payload?.papel === "string" ? payload.papel : null;
  } catch {
    return null;
  }
}

export async function buscarPerfil(
  request: (path: string, init?: RequestInit) => Promise<Response>,
  signal: AbortSignal,
): Promise<UserProfile> {
  const response = await request("/usuarios/me", { signal });
  const perfil = await readJson<UserProfile>(response);
  if (
    !perfil ||
    typeof perfil.id !== "string" ||
    !perfil.id.trim() ||
    typeof perfil.nome !== "string" ||
    !perfil.nome.trim() ||
    typeof perfil.email !== "string" ||
    !perfil.email.trim() ||
    (perfil.papel !== "USUARIO" && perfil.papel !== "ADMIN")
  )
    throw new Error("Resposta inválida do servidor.");
  // Ignora `carteiras` e qualquer outro campo: o admin não lida com dados financeiros.
  return {
    id: perfil.id,
    nome: perfil.nome,
    email: perfil.email,
    papel: perfil.papel,
  };
}
