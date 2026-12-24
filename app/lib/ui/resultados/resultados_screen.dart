import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../../utils/formatadores.dart';
import '../core/tema/cores.dart';
import '../core/widgets/erro_com_retry.dart';
import '../core/widgets/estado_vazio.dart';
import '../lancamento/widgets/linha_lancamento.dart';
import 'resultados_viewmodel.dart';
import 'widgets/grafico_tres_meses.dart';

class ResultadosScreen extends StatelessWidget {
  const ResultadosScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ResultadosViewModel>();
    final r = vm.atual;
    final cores = context.cores;
    return Scaffold(
      appBar: AppBar(title: const Text('Resultados')),
      body: RefreshIndicator(
        onRefresh: vm.atualizar,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 100),
          children: [
            Card(
              child: Row(
                children: [
                  IconButton(
                    tooltip: 'Mês anterior',
                    onPressed: () => vm.mudarMes(-1),
                    icon: const Icon(Icons.chevron_left),
                  ),
                  Expanded(
                    child: Text(
                      nomeMes(vm.mes),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    tooltip: 'Próximo mês',
                    onPressed: vm.podeAvancar ? () => vm.mudarMes(1) : null,
                    icon: const Icon(Icons.chevron_right),
                  ),
                ],
              ),
            ),
            if (vm.carregando) const LinearProgressIndicator(),
            if (vm.erro != null)
              ErroComRetry(mensagem: vm.erro!, tentar: vm.carregar),
            if (!vm.carregando &&
                vm.erro == null &&
                (r == null || r.quantidade == 0))
              const EstadoVazio('Nenhuma entrada ou saída neste mês.'),
            if (!vm.carregando &&
                vm.erro == null &&
                r != null &&
                r.quantidade > 0) ...[
              Card(
                color: cores.navy,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Wrap(
                        spacing: 24,
                        runSpacing: 16,
                        children: [
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Entradas',
                                style: TextStyle(color: cores.sobreNavy),
                              ),
                              Text(
                                r.entradas.formatado,
                                style: TextStyle(
                                  color: cores.entrada,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Saídas',
                                style: TextStyle(color: cores.sobreNavy),
                              ),
                              Text(
                                r.saidas.formatado,
                                style: TextStyle(
                                  color: cores.saida,
                                  fontSize: 20,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const Divider(height: 32),
                      Text(
                        'Resultado do mês',
                        style: TextStyle(color: cores.sobreNavy),
                      ),
                      Text(
                        r.resultado.formatado,
                        style: TextStyle(
                          color: r.resultado.centavos < 0
                              ? cores.saida
                              : cores.entrada,
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              Text(
                'Para onde foi o dinheiro',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              if (r.gastos.isEmpty)
                const EstadoVazio('Nenhuma saída neste mês.'),
              ...r.gastosOrdenados.map(
                (g) => Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Wrap(
                          alignment: WrapAlignment.spaceBetween,
                          spacing: 12,
                          children: [
                            Text(vm.nomeTipo(g.key)),
                            Text(
                              '${g.value.formatado} · ${r.percentual(g.value)}%',
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        LinearProgressIndicator(
                          value: r.saidas.centavos == 0
                              ? 0
                              : g.value.centavos / r.saidas.centavos,
                          color: cores.amber,
                          minHeight: 8,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (r.maiores.isNotEmpty) ...[
                const SizedBox(height: 24),
                Text(
                  'Maiores gastos',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                ...r.maiores.map(
                  (l) => LinhaLancamento(
                    lancamento: l,
                    tipoNome: vm.nomeTipo(l.tipoId),
                    onTap: () => context.push('/lancamento/${l.id}'),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              GraficoTresMeses(meses: vm.meses),
            ],
          ],
        ),
      ),
    );
  }
}
