import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:intl/intl.dart';
import '../../../domain/models/resumo_mes.dart';
import '../../core/tema/cores.dart';

class GraficoTresMeses extends StatelessWidget {
  const GraficoTresMeses({super.key, required this.meses});
  final List<ResumoMes> meses;
  @override
  Widget build(BuildContext context) {
    final cores = context.cores;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              meses.length == 1
                  ? 'Mês selecionado'
                  : 'Últimos ${meses.length} meses',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Wrap(
              spacing: 16,
              children: [
                Text('● Entradas', style: TextStyle(color: cores.entrada)),
                Text('● Saídas', style: TextStyle(color: cores.saida)),
              ],
            ),
            const SizedBox(height: 20),
            Semantics(
              label: meses
                  .map(
                    (m) =>
                        '${DateFormat('MMMM', 'pt_BR').format(m.mes)}: entradas ${m.entradas.formatado}, saídas ${m.saidas.formatado}',
                  )
                  .join('. '),
              child: ExcludeSemantics(
                child: SizedBox(
                  height: 180,
                  child: BarChart(
                    BarChartData(
                      alignment: BarChartAlignment.spaceAround,
                      barTouchData: BarTouchData(enabled: false),
                      borderData: FlBorderData(show: false),
                      gridData: const FlGridData(show: false),
                      titlesData: const FlTitlesData(show: false),
                      barGroups: [
                        for (var i = 0; i < meses.length; i++)
                          BarChartGroupData(
                            x: i,
                            barsSpace: 8,
                            barRods: [
                              // Somente a geometria do gráfico usa double; os totais continuam inteiros.
                              BarChartRodData(
                                toY: meses[i].entradas.centavos.toDouble(),
                                width: 18,
                                color: cores.entrada.withValues(
                                  alpha: i == meses.length - 1 ? 1 : .35,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                              BarChartRodData(
                                toY: meses[i].saidas.centavos.toDouble(),
                                width: 18,
                                color: cores.saida.withValues(
                                  alpha: i == meses.length - 1 ? 1 : .35,
                                ),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ],
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: meses
                  .map(
                    (m) => Expanded(
                      child: Column(
                        children: [
                          Text(DateFormat('MMM/yy', 'pt_BR').format(m.mes)),
                          Text(
                            m.entradas.formatado,
                            style: TextStyle(
                              color: cores.entrada,
                              fontSize: 11,
                            ),
                            textAlign: TextAlign.center,
                          ),
                          Text(
                            m.saidas.formatado,
                            style: TextStyle(color: cores.saida, fontSize: 11),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ],
        ),
      ),
    );
  }
}
