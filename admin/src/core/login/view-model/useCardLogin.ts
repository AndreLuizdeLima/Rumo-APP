import { useCallback, useRef, useState } from "react";
import { useMutation } from "@tanstack/react-query";
import { useNavigate } from "react-router";
import { useAuth } from "@/auth/useAuth";
import { MENSAGEM_SO_ADMIN, papelDoToken } from "@/auth/user-profile";
import { ApiError } from "@/lib/http";
import { mensagemDeErro } from "@/lib/erros";
import { toast } from "@/components/ui/toast";
import { login } from "../model/login";

type FormValueInputType = { email: string; password: string };

export const useCardLogin = () => {
  const [formValue, setFormValue] = useState<FormValueInputType>({
    email: "",
    password: "",
  });
  const auth = useAuth();
  // Mensagem de saída forçada (ex.: 403 em /admin) ou de login sem papel ADMIN.
  const [aviso, setAviso] = useState<string | null>(() => auth.consumirAviso());
  const pending = useRef(false);
  const navigate = useNavigate();
  const mutation = useMutation({
    meta: { erroInline: true },
    mutationFn: login,
  });
  const handleSetFormValue = useCallback(
    (key: keyof FormValueInputType, value: string) => {
      setFormValue((prev) => ({ ...prev, [key]: value }));
    },
    [],
  );

  async function submitForm() {
    if (pending.current) return;
    pending.current = true;
    setAviso(null);
    const generation = auth.getGeneration();
    try {
      const tokens = await mutation.mutateAsync(formValue);
      if (auth.getGeneration() !== generation) return;
      if (papelDoToken(tokens.accessToken) !== "ADMIN") {
        // Os tokens são descartados: nunca chegam ao armazenamento.
        setAviso(MENSAGEM_SO_ADMIN);
        return;
      }
      if (auth.login(tokens, generation)) navigate("/", { replace: true });
    } catch (cause) {
      if (auth.getGeneration() === generation)
        toast.add({
          type: "error",
          title: "Erro ao fazer login",
          description: mensagemDeErro(
            cause instanceof ApiError ? cause : null,
            "Não foi possível entrar. Tente novamente.",
          ),
        });
    } finally {
      pending.current = false;
    }
  }

  return {
    formValue,
    handleSetFormValue,
    submitForm,
    isSubmitting: mutation.isPending,
    aviso,
  };
};
