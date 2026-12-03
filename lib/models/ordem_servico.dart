import 'modelo.dart';

class OrdemServico implements Modelo {
  static const statusPossiveis = ['Aberta', 'Em andamento', 'Concluída'];

  @override
  final String id;
  final String descricao;
  final String status;
  final DateTime data;
  final String? foto; // caminho da foto tirada com a câmera
  final String equipamentoId; // chave estrangeira -> equipamento
  final String tecnicoId; // chave estrangeira -> tecnico
  @override
  final bool sincronizado;

  OrdemServico({
    required this.id,
    required this.descricao,
    required this.status,
    required this.data,
    this.foto,
    required this.equipamentoId,
    required this.tecnicoId,
    this.sincronizado = false,
  });

  @override
  Map<String, dynamic> toMap() => {
        'id': id,
        'descricao': descricao,
        'status': status,
        'data': data.toIso8601String(), // data salva como texto
        'foto': foto,
        'equipamento_id': equipamentoId,
        'tecnico_id': tecnicoId,
      };

  factory OrdemServico.fromMap(Map<String, dynamic> map) => OrdemServico(
        id: map['id'],
        descricao: map['descricao'],
        status: map['status'],
        data: DateTime.parse(map['data']),
        foto: map['foto'],
        equipamentoId: map['equipamento_id'],
        tecnicoId: map['tecnico_id'],
        sincronizado: map['sincronizado'] == 1,
      );
}
