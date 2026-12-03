/// Base de todas as entidades do app.
/// Todo modelo tem um id (texto/UUID) e sabe se transformar em Map
/// para ser gravado no SQLite e no Supabase.
abstract class Modelo {
  String get id;

  /// true quando o registro já foi enviado para o Supabase.
  /// Vem do banco local (coluna "sincronizado").
  bool get sincronizado;

  /// Campos da entidade (sem "sincronizado" e "excluido",
  /// que são controlados pelo Repositorio).
  Map<String, dynamic> toMap();
}
