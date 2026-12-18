/** Lê uma variável de ambiente obrigatória; falha cedo em vez de conectar no lugar errado. */
export function obrigatoria(nome: string): string {
  const valor = process.env[nome]?.trim();
  if (!valor) throw new Error(`Defina ${nome} no ambiente.`);
  return valor;
}
