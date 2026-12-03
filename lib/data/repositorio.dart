import 'package:sqflite/sqflite.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/modelo.dart';
import 'database_helper.dart';

/// Repositório genérico: serve para as 4 entidades.
///
/// OFFLINE-FIRST:
/// - Toda leitura e gravação acontece no SQLite (funciona sem internet).
/// - Cada gravação marca o registro com sincronizado = 0 (pendente).
/// - Exclusão não apaga na hora: marca excluido = 1 e esconde das listas.
/// - Quando há internet, o SyncCubit chama enviarPendentes() e
///   enviarExclusoes() para mandar tudo ao Supabase.
class Repositorio<T extends Modelo> {
  final String tabela;
  final T Function(Map<String, dynamic>) fromMap;

  Repositorio({required this.tabela, required this.fromMap});

  Future<Database> get _db => DatabaseHelper.instance.database;
  SupabaseClient get _supabase => Supabase.instance.client;

  // ---------------- Operações locais (SQLite) ----------------

  /// Lista só os registros que não foram excluídos.
  Future<List<T>> listar() async {
    final db = await _db;
    final linhas = await db.query(tabela, where: 'excluido = 0');
    return linhas.map(fromMap).toList();
  }

  /// Insere ou atualiza (replace) e marca como pendente de envio.
  Future<void> salvar(T item) async {
    final db = await _db;
    await db.insert(
      tabela,
      {...item.toMap(), 'sincronizado': 0, 'excluido': 0},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  /// Exclusão lógica: só marca como excluído.
  Future<void> excluir(String id) async {
    final db = await _db;
    await db.update(
      tabela,
      {'excluido': 1, 'sincronizado': 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  /// Verifica se existe algum registro em [tabelaFilha] ligado a este id.
  /// Usado para impedir, por exemplo, excluir setor que tem equipamentos.
  Future<bool> temVinculo(String tabelaFilha, String coluna, String id) async {
    final db = await _db;
    final resultado = await db.query(
      tabelaFilha,
      where: '$coluna = ? AND excluido = 0',
      whereArgs: [id],
      limit: 1,
    );
    return resultado.isNotEmpty;
  }

  /// Quantidade de registros esperando envio (mostrado na tela inicial).
  Future<int> contarPendentes() async {
    final db = await _db;
    final resultado =
        await db.rawQuery('SELECT COUNT(*) AS n FROM $tabela WHERE sincronizado = 0');
    return resultado.first['n'] as int;
  }

  // ---------------- Sincronização (Supabase) ----------------

  /// Envia ao Supabase os registros novos/editados e marca como sincronizados.
  Future<void> enviarPendentes() async {
    final db = await _db;
    final pendentes =
        await db.query(tabela, where: 'sincronizado = 0 AND excluido = 0');

    for (final linha in pendentes) {
      // O Supabase não tem as colunas de controle, então removemos.
      final dados = Map<String, dynamic>.of(linha)
        ..remove('sincronizado')
        ..remove('excluido');

      await _supabase.from(tabela).upsert(dados); // insere ou atualiza
      await db.update(tabela, {'sincronizado': 1},
          where: 'id = ?', whereArgs: [linha['id']]);
    }
  }

  /// Apaga no Supabase o que foi excluído offline e, depois, apaga do SQLite.
  Future<void> enviarExclusoes() async {
    final db = await _db;
    final excluidos = await db.query(tabela, where: 'excluido = 1');

    for (final linha in excluidos) {
      await _supabase.from(tabela).delete().eq('id', linha['id'] as String);
      await db.delete(tabela, where: 'id = ?', whereArgs: [linha['id']]);
    }
  }
}
