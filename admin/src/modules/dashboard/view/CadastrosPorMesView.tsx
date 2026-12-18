import {
  Bar,
  BarChart,
  CartesianGrid,
  LabelList,
  XAxis,
  YAxis,
} from "recharts";
import {
  Card,
  CardContent,
  CardDescription,
  CardHeader,
  CardTitle,
} from "@/components/ui/card";
import {
  ChartContainer,
  ChartTooltip,
  ChartTooltipContent,
  type ChartConfig,
} from "@/components/ui/chart";
import { Skeleton } from "@/components/ui/skeleton";
import { formatarNumero } from "@/lib/formatos";

type Ponto = { mes: string; rotulo: string; total: number };
type Props = { dados: Ponto[]; carregando: boolean };

const config = {
  total: { label: "Cadastros", color: "#f59e0b" },
} satisfies ChartConfig;

const EIXO = "#64748b";

export const CadastrosPorMesView = ({ dados, carregando }: Props) => (
  <Card>
    <CardHeader>
      <CardTitle>Cadastros por mês</CardTitle>
      <CardDescription>Novos clientes nos últimos 12 meses</CardDescription>
    </CardHeader>
    <CardContent>
      {carregando ? (
        <Skeleton
          role="status"
          aria-label="Carregando gráfico"
          className="h-72 w-full"
        />
      ) : (
        <>
          <ChartContainer
            config={config}
            className="h-72 w-full"
            aria-hidden="true"
          >
            <BarChart
              data={dados}
              margin={{ top: 24, left: -16, right: 8 }}
              barCategoryGap={2}
            >
              <CartesianGrid vertical={false} stroke="#e2e8f0" />
              <XAxis
                dataKey="rotulo"
                tickLine={false}
                axisLine={{ stroke: EIXO }}
                tick={{ fill: EIXO, fontSize: 12 }}
              />
              <YAxis
                allowDecimals={false}
                tickLine={false}
                axisLine={false}
                tick={{ fill: EIXO, fontSize: 12 }}
              />
              <ChartTooltip
                cursor={{ fill: "#f1f5f9" }}
                content={<ChartTooltipContent hideIndicator={false} />}
              />
              <Bar
                dataKey="total"
                fill="var(--color-total)"
                radius={[4, 4, 0, 0]}
                maxBarSize={40}
              >
                <LabelList
                  dataKey="total"
                  position="top"
                  fill="#0f172a"
                  fontSize={12}
                  formatter={(v) => formatarNumero(Number(v))}
                />
              </Bar>
            </BarChart>
          </ChartContainer>
          {/* Tabela equivalente para leitores de tela. */}
          <table className="sr-only">
            <caption>Cadastros por mês</caption>
            <thead>
              <tr>
                <th scope="col">Mês</th>
                <th scope="col">Cadastros</th>
              </tr>
            </thead>
            <tbody>
              {dados.map((p) => (
                <tr key={p.mes}>
                  <td>{p.rotulo}</td>
                  <td>{p.total}</td>
                </tr>
              ))}
            </tbody>
          </table>
        </>
      )}
    </CardContent>
  </Card>
);
