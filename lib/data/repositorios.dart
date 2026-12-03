import '../models/equipamento.dart';
import '../models/ordem_servico.dart';
import '../models/setor.dart';
import '../models/tecnico.dart';
import 'repositorio.dart';

/// Um repositório para cada tabela.
final setorRepositorio =
    Repositorio<Setor>(tabela: 'setor', fromMap: Setor.fromMap);

final equipamentoRepositorio =
    Repositorio<Equipamento>(tabela: 'equipamento', fromMap: Equipamento.fromMap);

final tecnicoRepositorio =
    Repositorio<Tecnico>(tabela: 'tecnico', fromMap: Tecnico.fromMap);

final ordemRepositorio =
    Repositorio<OrdemServico>(tabela: 'ordem_servico', fromMap: OrdemServico.fromMap);
