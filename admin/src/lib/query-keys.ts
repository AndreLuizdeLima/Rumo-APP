export const chaves = {
  perfil: ["me"] as const,
  admin: ["admin"] as const,
  metricas: ["admin", "metricas"] as const,
  usuarios: ["admin", "usuarios"] as const,
  listaUsuarios: (filtro: { page: number; busca: string }) =>
    ["admin", "usuarios", filtro] as const,
};
