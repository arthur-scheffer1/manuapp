import 'modelo.dart';

class Setor implements Modelo {
  @override
  final String id;
  final String nome;
  @override
  final bool sincronizado;

  Setor({required this.id, required this.nome, this.sincronizado = false});

  @override
  Map<String, dynamic> toMap() => {'id': id, 'nome': nome};

  factory Setor.fromMap(Map<String, dynamic> map) => Setor(
        id: map['id'],
        nome: map['nome'],
        sincronizado: map['sincronizado'] == 1,
      );
}
