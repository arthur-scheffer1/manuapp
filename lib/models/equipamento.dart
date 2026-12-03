import 'modelo.dart';

class Equipamento implements Modelo {
  @override
  final String id;
  final String nome;
  final String codigo;
  final String setorId; // chave estrangeira -> setor
  @override
  final bool sincronizado;

  Equipamento({
    required this.id,
    required this.nome,
    required this.codigo,
    required this.setorId,
    this.sincronizado = false,
  });

  @override
  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'codigo': codigo,
        'setor_id': setorId,
      };

  factory Equipamento.fromMap(Map<String, dynamic> map) => Equipamento(
        id: map['id'],
        nome: map['nome'],
        codigo: map['codigo'],
        setorId: map['setor_id'],
        sincronizado: map['sincronizado'] == 1,
      );
}
