import 'dart:convert';

import 'package:sqflite/sqflite.dart';

typedef Json = Map<String, dynamic>;

class DadosOffline {
  DadosOffline(this._db);

  final Database _db;

  static Future<DadosOffline> abrir() async {
    final diretorio = await getDatabasesPath();
    final db = await openDatabase(
      '$diretorio/rumo-offline.db',
      version: 1,
      onCreate: (db, _) async {
        await db.execute('''
          CREATE TABLE dados (
            escopo TEXT PRIMARY KEY, conteudo TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE fila (
            escopo TEXT NOT NULL, id TEXT NOT NULL, conteudo TEXT NOT NULL,
            criado_em TEXT NOT NULL, erro TEXT, confirmado TEXT,
            PRIMARY KEY (escopo, id)
          )
        ''');
      },
    );
    return DadosOffline(db);
  }

  Future<Json?> ler(String escopo) async {
    final linhas = await _db.query(
      'dados',
      where: 'escopo = ?',
      whereArgs: [escopo],
    );
    return linhas.isEmpty
        ? null
        : jsonDecode(linhas.single['conteudo'] as String) as Json;
  }

  Future<void> atualizar(String escopo, Json dados, List<String> confirmados) =>
      _db.transaction((tx) async {
        await tx.insert('dados', {
          'escopo': escopo,
          'conteudo': jsonEncode(dados),
        }, conflictAlgorithm: ConflictAlgorithm.replace);
        for (final id in confirmados) {
          await tx.delete(
            'fila',
            where: 'escopo = ? AND id = ? AND confirmado IS NOT NULL',
            whereArgs: [escopo, id],
          );
        }
      });

  Future<void> enfileirar(String escopo, Json dados, {String? substituir}) =>
      _db.transaction((tx) async {
        if (substituir != null) {
          final removidos = await tx.delete(
            'fila',
            where: 'escopo = ? AND id = ? AND erro IS NOT NULL',
            whereArgs: [escopo, substituir],
          );
          if (removidos != 1)
            throw StateError('Lançamento indisponível para ajuste.');
        }
        await tx.insert('fila', {
          'escopo': escopo,
          'id': dados['id'],
          'conteudo': jsonEncode(dados),
          'criado_em': DateTime.now().toUtc().toIso8601String(),
        });
      });

  Future<List<Map<String, Object?>>> fila(String escopo) => _db.query(
    'fila',
    where: 'escopo = ?',
    whereArgs: [escopo],
    orderBy: 'rowid',
  );

  Future<void> confirmar(String escopo, String id, Json resposta) async {
    await _db.update(
      'fila',
      {'confirmado': jsonEncode(resposta)},
      where: 'escopo = ? AND id = ?',
      whereArgs: [escopo, id],
    );
  }

  Future<void> rejeitar(String escopo, String id, String erro) async {
    await _db.update(
      'fila',
      {'erro': erro},
      where: 'escopo = ? AND id = ?',
      whereArgs: [escopo, id],
    );
  }

  Future<bool> descartarRejeitado(String escopo, String id) async =>
      await _db.delete(
        'fila',
        where: 'escopo = ? AND id = ? AND erro IS NOT NULL',
        whereArgs: [escopo, id],
      ) ==
      1;

  Future<void> excluirUsuario(String usuario) => _db.transaction((tx) async {
    final prefixo = '$usuario/';
    for (final tabela in ['dados', 'fila']) {
      await tx.delete(
        tabela,
        where: 'substr(escopo, 1, ?) = ?',
        whereArgs: [prefixo.length, prefixo],
      );
    }
  });
}
