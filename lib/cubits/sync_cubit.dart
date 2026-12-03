import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/repositorio.dart';
import '../data/repositorios.dart';

class SyncState {
  final bool online;
  final bool sincronizando;
  final int pendentes;
  final String? erro;

  SyncState({
    this.online = false,
    this.sincronizando = false,
    this.pendentes = 0,
    this.erro,
  });

  SyncState copyWith({bool? online, bool? sincronizando, int? pendentes, String? erro}) =>
      SyncState(
        online: online ?? this.online,
        sincronizando: sincronizando ?? this.sincronizando,
        pendentes: pendentes ?? this.pendentes,
        erro: erro, // erro é sempre substituído
      );
}

/// Cuida da conexão e da sincronização com o Supabase.
class SyncCubit extends Cubit<SyncState> {
  SyncCubit() : super(SyncState());

  StreamSubscription? _assinatura;

  /// Ordem importa: pais antes dos filhos (setor antes de equipamento etc.)
  final List<Repositorio> _repositorios = [
    setorRepositorio,
    equipamentoRepositorio,
    tecnicoRepositorio,
    ordemRepositorio,
  ];

  /// Começa a "escutar" a internet com o connectivity_plus.
  Future<void> iniciar() async {
    _atualizarConexao(await Connectivity().checkConnectivity());
    _assinatura = Connectivity().onConnectivityChanged.listen(_atualizarConexao);
  }

  void _atualizarConexao(List<ConnectivityResult> resultado) {
    final online = !resultado.contains(ConnectivityResult.none);
    emit(state.copyWith(online: online));
    sincronizar(); // voltou a internet -> envia o que estiver pendente
  }

  Future<void> sincronizar() async {
    if (!state.online || state.sincronizando) {
      await _atualizarPendentes();
      return;
    }

    emit(state.copyWith(sincronizando: true));
    String? erro;
    try {
      // 1) Envia inserções/edições (pais primeiro)
      for (final repo in _repositorios) {
        await repo.enviarPendentes();
      }
      // 2) Envia exclusões (filhos primeiro, por causa das chaves estrangeiras)
      for (final repo in _repositorios.reversed) {
        await repo.enviarExclusoes();
      }
    } catch (e) {
      erro = 'Falha ao sincronizar: $e';
    }
    final pendentes = await _contarPendentes();
    emit(state.copyWith(sincronizando: false, pendentes: pendentes, erro: erro));
  }

  Future<void> _atualizarPendentes() async {
    emit(state.copyWith(pendentes: await _contarPendentes()));
  }

  Future<int> _contarPendentes() async {
    var total = 0;
    for (final repo in _repositorios) {
      total += await repo.contarPendentes();
    }
    return total;
  }

  @override
  Future<void> close() {
    _assinatura?.cancel();
    return super.close();
  }
}
