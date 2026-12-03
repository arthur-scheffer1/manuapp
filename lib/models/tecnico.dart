import 'modelo.dart';

class Tecnico implements Modelo {
  @override
  final String id;
  final String nome;
  final String especialidade;
  final String telefone;
  @override
  final bool sincronizado;

  Tecnico({
    required this.id,
    required this.nome,
    required this.especialidade,
    required this.telefone,
    this.sincronizado = false,
  });

  @override
  Map<String, dynamic> toMap() => {
        'id': id,
        'nome': nome,
        'especialidade': especialidade,
        'telefone': telefone,
      };

  factory Tecnico.fromMap(Map<String, dynamic> map) => Tecnico(
        id: map['id'],
        nome: map['nome'],
        especialidade: map['especialidade'],
        telefone: map['telefone'],
        sincronizado: map['sincronizado'] == 1,
      );
}
