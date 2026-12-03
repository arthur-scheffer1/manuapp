import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositorio.dart';
import '../models/modelo.dart';
import 'lista_state.dart';
import 'sync_cubit.dart';

/// Cubit base com o CRUD. Cada entidade tem o seu Cubit que herda deste
/// (SetorCubit, EquipamentoCubit, TecnicoCubit, OrdemServicoCubit).
class CrudCubit<T extends Modelo> extends Cubit<ListaState<T>> {
  final Repositorio<T> repositorio;
  final SyncCubit syncCubit;

  CrudCubit(this.repositorio, this.syncCubit) : super(ListaCarregando<T>());

  /// Atalho para pegar os itens atuais (usado nos dropdowns dos formulários).
  List<T> get itens {
    final s = state;
    return s is ListaCarregada<T> ? s.itens : [];
  }

  /// Lê do banco local e emite o estado correspondente.
  Future<void> carregar() async {
    emit(ListaCarregando<T>());
    try {
      final lista = await repositorio.listar();
      if (lista.isEmpty) {
        emit(ListaVazia<T>());
      } else {
        emit(ListaCarregada<T>(lista));
      }
    } catch (e) {
      emit(ListaErro<T>('Erro ao carregar dados: $e'));
    }
  }

  /// Cadastrar e editar usam o mesmo método (o banco faz insert ou replace).
  Future<void> salvar(T item) async {
    await repositorio.salvar(item); // 1) grava local
    await carregar(); // 2) atualiza a tela
    syncCubit.sincronizar(); // 3) tenta enviar (se estiver offline, fica pendente)
  }

  /// Retorna uma mensagem de erro se não puder excluir, ou null se excluiu.
  Future<String?> excluir(String id) async {
    final motivo = await motivoParaNaoExcluir(id);
    if (motivo != null) return motivo;

    await repositorio.excluir(id);
    await carregar();
    syncCubit.sincronizar();
    return null;
  }

  /// Os Cubits filhos sobrescrevem para aplicar as regras de exclusão.
  Future<String?> motivoParaNaoExcluir(String id) async => null;
}
