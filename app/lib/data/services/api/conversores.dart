import '../../../domain/models/usuario.dart';
import '../../../domain/models/carteira.dart';
import '../../../domain/models/tipo.dart';
import '../../../domain/models/lancamento.dart';
import '../../../domain/models/dinheiro.dart';

Usuario usuarioDeJson(Map<String, dynamic> j) => Usuario(
  id: j['id'] as String,
  nome: j['nome'] as String,
  email: j['email'] as String,
);
Carteira carteiraDeJson(Map<String, dynamic> j, {String saldo = '0'}) =>
    Carteira(
      id: j['id'] as String,
      nome: j['nome'] as String,
      tipo: j['tipo'] as String,
      atualizadoEm: j['atualizadoEm'] as String,
      bancoCodigo: j['bancoCodigo'] as String?,
      bancoNome: j['bancoNome'] as String?,
      cor: j['cor'] as String?,
      arquivada: j['arquivada'] == true,
      incluirNoSaldoTotal: j['incluirNoSaldoTotal'] == true,
      saldo: Dinheiro.decimal(saldo),
    );
Tipo tipoDeJson(Map<String, dynamic> j) => Tipo(
  id: j['id'] as String,
  nome: j['nome'] as String,
  sentido: j['tipo'] as String,
  atualizadoEm: j['atualizadoEm'] as String,
  arquivado: j['arquivada'] == true,
  cor: j['cor'] as String?,
);
Lancamento lancamentoDeJson(Map<String, dynamic> j) => Lancamento(
  id: j['id'] as String,
  tipo: j['tipo'] as String,
  descricao: j['descricao'] as String,
  valor: Dinheiro.decimal(j['valor'] as String),
  data: j['data'] as String,
  atualizadoEm: j['atualizadoEm'] as String,
  origem: j['origem'] as String,
  carteiraOrigemId: j['contaOrigemId'] as String?,
  carteiraDestinoId: j['contaDestinoId'] as String?,
  tipoId: j['categoriaId'] as String?,
  pendenteLocal: j['pendenteLocal'] == true,
  erroSincronizacao: j['erroSincronizacao'] as String?,
);
