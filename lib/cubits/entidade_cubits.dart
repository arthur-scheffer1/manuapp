import '../data/repositorios.dart';
import '../models/equipamento.dart';
import '../models/ordem_servico.dart';
import '../models/setor.dart';
import '../models/tecnico.dart';
import 'crud_cubit.dart';
import 'sync_cubit.dart';

/// Um Cubit para cada entidade, como definido no documento de requisitos.

class SetorCubit extends CrudCubit<Setor> {
  SetorCubit(SyncCubit sync) : super(setorRepositorio, sync);

  @override
  Future<String?> motivoParaNaoExcluir(String id) async {
    if (await repositorio.temVinculo('equipamento', 'setor_id', id)) {
      return 'Não é possível excluir: o setor possui equipamentos.';
    }
    return null;
  }
}

class EquipamentoCubit extends CrudCubit<Equipamento> {
  EquipamentoCubit(SyncCubit sync) : super(equipamentoRepositorio, sync);

  @override
  Future<String?> motivoParaNaoExcluir(String id) async {
    if (await repositorio.temVinculo('ordem_servico', 'equipamento_id', id)) {
      return 'Não é possível excluir: o equipamento possui ordens de serviço.';
    }
    return null;
  }
}

class TecnicoCubit extends CrudCubit<Tecnico> {
  TecnicoCubit(SyncCubit sync) : super(tecnicoRepositorio, sync);

  @override
  Future<String?> motivoParaNaoExcluir(String id) async {
    if (await repositorio.temVinculo('ordem_servico', 'tecnico_id', id)) {
      return 'Não é possível excluir: o técnico possui ordens de serviço.';
    }
    return null;
  }
}

class OrdemServicoCubit extends CrudCubit<OrdemServico> {
  OrdemServicoCubit(SyncCubit sync) : super(ordemRepositorio, sync);
}
