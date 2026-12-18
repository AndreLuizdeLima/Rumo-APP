export type Request = (path: string, init?: RequestInit) => Promise<Response>;
export type Pagina<T> = {
  data: T[];
  meta: { page: number; limit: number; total: number; hasNextPage: boolean };
};
