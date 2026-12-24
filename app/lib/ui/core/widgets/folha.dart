import 'package:flutter/material.dart';

Future<T?> abrirFolha<T>(
  BuildContext context,
  Widget conteudo, {
  bool usarNavegadorRaiz = false,
}) => showModalBottomSheet<T>(
  context: context,
  useRootNavigator: usarNavegadorRaiz,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) => Padding(
    padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
    child: SingleChildScrollView(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 24),
        child: conteudo,
      ),
    ),
  ),
);
Future<bool> confirmar(
  BuildContext context,
  String titulo,
  String mensagem, {
  String acao = 'Excluir',
}) async =>
    await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(titulo),
        content: Text(mensagem),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(acao),
          ),
        ],
      ),
    ) ??
    false;
