import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

/// Abre (e cria, na primeira vez) o banco SQLite local.
/// Usa o padrão Singleton: existe uma única instância no app inteiro.
class DatabaseHelper {
  DatabaseHelper._();
  static final DatabaseHelper instance = DatabaseHelper._();

  Database? _database;

  Future<Database> get database async {
    _database ??= await _abrirBanco();
    return _database!;
  }

  Future<Database> _abrirBanco() async {
    final caminho = join(await getDatabasesPath(), 'manuapp.db');
    return openDatabase(caminho, version: 1, onCreate: _criarTabelas);
  }

  /// Mesmas 4 tabelas do Supabase + as colunas de controle
  /// "sincronizado" e "excluido" (0 = não, 1 = sim).
  Future<void> _criarTabelas(Database db, int version) async {
    await db.execute('''
      CREATE TABLE setor (
        id TEXT PRIMARY KEY,
        nome TEXT NOT NULL,
        sincronizado INTEGER NOT NULL DEFAULT 0,
        excluido INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE equipamento (
        id TEXT PRIMARY KEY,
        nome TEXT NOT NULL,
        codigo TEXT NOT NULL,
        setor_id TEXT NOT NULL REFERENCES setor(id),
        sincronizado INTEGER NOT NULL DEFAULT 0,
        excluido INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE tecnico (
        id TEXT PRIMARY KEY,
        nome TEXT NOT NULL,
        especialidade TEXT NOT NULL,
        telefone TEXT NOT NULL,
        sincronizado INTEGER NOT NULL DEFAULT 0,
        excluido INTEGER NOT NULL DEFAULT 0
      )
    ''');
    await db.execute('''
      CREATE TABLE ordem_servico (
        id TEXT PRIMARY KEY,
        descricao TEXT NOT NULL,
        status TEXT NOT NULL,
        data TEXT NOT NULL,
        foto TEXT,
        equipamento_id TEXT NOT NULL REFERENCES equipamento(id),
        tecnico_id TEXT NOT NULL REFERENCES tecnico(id),
        sincronizado INTEGER NOT NULL DEFAULT 0,
        excluido INTEGER NOT NULL DEFAULT 0
      )
    ''');
  }
}
