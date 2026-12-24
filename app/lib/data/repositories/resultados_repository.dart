import '../../domain/models/resumo_mes.dart';
import '../../domain/models/lancamento.dart';
import '../../utils/formatadores.dart';
import '../../utils/result.dart';
import '../../utils/erros.dart';
import 'lancamentos_repository.dart';

class ResultadosRepository {
  ResultadosRepository(this.lancamentos);
  final LancamentosRepository lancamentos;
  Future<Result<ResumoMes>> carregar(DateTime mes) async {
    try {
      final itens = <Lancamento>[];
      var pagina = 1;
      while (true) {
        final result = await lancamentos.listar(
          pagina: pagina,
          limite: 100,
          inicio: dataIso(DateTime(mes.year, mes.month)),
          fim: dataIso(DateTime(mes.year, mes.month + 1, 0)),
        );
        switch (result) {
          case Erro(:final falha):
            return Erro(falha);
          case Ok(:final valor):
            itens.addAll(valor.itens.where((item) => !item.pendenteLocal));
            if (!valor.temMais)
              return Ok(ResumoMes(mes: mes, lancamentos: itens));
        }
        pagina++;
      }
    } catch (erro) {
      return Erro(traduzirErro(erro));
    }
  }
}
