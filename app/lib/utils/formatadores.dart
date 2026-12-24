import 'package:intl/intl.dart';

String dataIso(DateTime data) => DateFormat('yyyy-MM-dd').format(data);
// São Paulo permanece UTC-3; datas de negócio não usam o fuso do aparelho.
DateTime hojeSaoPaulo() {
  final agora = DateTime.now().toUtc().subtract(const Duration(hours: 3));
  return DateTime(agora.year, agora.month, agora.day);
}

String dataCurta(String data) =>
    DateFormat("dd 'de' MMM", 'pt_BR').format(DateTime.parse(data));
String nomeMes(DateTime data) =>
    DateFormat("MMMM 'de' yyyy", 'pt_BR').format(data);
