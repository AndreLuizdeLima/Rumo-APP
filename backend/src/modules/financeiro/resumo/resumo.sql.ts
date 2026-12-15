/**
 * Consultas do resumo. Rodam dentro do CarteiraTransacaoService, então a RLS
 * já restringe à carteira ativa. Transferências e saldo inicial não contam
 * como entrada ou saída.
 */
export const SQL_TOTAIS_PERIODO = `
  SELECT t."tipo" AS "tipo", SUM(t."valor")::text AS "total"
    FROM "transacao" t
   WHERE t."excluidoEm" IS NULL
     AND t."tipo" IN ('ENTRADA', 'SAIDA')
     AND t."origem" <> 'SALDO_INICIAL'
     AND t."data" BETWEEN $1 AND $2
   GROUP BY t."tipo"`;

/** Gastos por categoria raiz, somando as subcategorias. */
export const SQL_GASTOS_POR_CATEGORIA = `
  SELECT raiz."id" AS "categoriaId", raiz."nome" AS "nome",
         raiz."cor" AS "cor", raiz."icone" AS "icone",
         SUM(t."valor")::text AS "valor"
    FROM "transacao" t
    LEFT JOIN "categoria" c ON c."id" = t."categoriaId"
    LEFT JOIN "categoria" raiz ON raiz."id" = COALESCE(c."categoriaPaiId", c."id")
   WHERE t."excluidoEm" IS NULL
     AND t."tipo" = 'SAIDA'
     AND t."origem" <> 'SALDO_INICIAL'
     AND t."data" BETWEEN $1 AND $2
   GROUP BY raiz."id", raiz."nome", raiz."cor", raiz."icone"`;
