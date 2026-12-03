import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/entidade_cubits.dart';
import '../cubits/sync_cubit.dart';
import 'equipamento_screens.dart';
import 'ordem_servico_screens.dart';
import 'setor_screens.dart';
import 'tecnico_screens.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  void _recarregarTudo(BuildContext context) {
    context.read<SetorCubit>().carregar();
    context.read<EquipamentoCubit>().carregar();
    context.read<TecnicoCubit>().carregar();
    context.read<OrdemServicoCubit>().carregar();
  }

  @override
  Widget build(BuildContext context) {
    // Quando uma sincronização termina, recarrega as listas para
    // os ícones de nuvem ficarem verdes.
    return BlocListener<SyncCubit, SyncState>(
      listenWhen: (antes, depois) => antes.sincronizando && !depois.sincronizando,
      listener: (context, state) {
        _recarregarTudo(context);
        if (state.erro != null) {
          ScaffoldMessenger.of(context)
              .showSnackBar(SnackBar(content: Text(state.erro!)));
        }
      },
      child: Scaffold(
        appBar: AppBar(title: const Text('ManuApp')),
        body: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            const _CardSincronizacao(),
            const SizedBox(height: 16),
            _itemMenu(context, Icons.factory, 'Setores', const SetorListaScreen()),
            _itemMenu(context, Icons.precision_manufacturing, 'Equipamentos',
                const EquipamentoListaScreen()),
            _itemMenu(context, Icons.engineering, 'Técnicos',
                const TecnicoListaScreen()),
            _itemMenu(context, Icons.build, 'Ordens de Serviço',
                const OrdemListaScreen()),
          ],
        ),
      ),
    );
  }

  Widget _itemMenu(BuildContext context, IconData icone, String titulo, Widget tela) {
    return Card(
      child: ListTile(
        leading: Icon(icone),
        title: Text(titulo),
        trailing: const Icon(Icons.chevron_right),
        onTap: () =>
            Navigator.push(context, MaterialPageRoute(builder: (_) => tela)),
      ),
    );
  }
}

/// Mostra se está online, quantos registros estão pendentes
/// e um botão para sincronizar manualmente.
class _CardSincronizacao extends StatelessWidget {
  const _CardSincronizacao();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SyncCubit, SyncState>(
      builder: (context, state) {
        return Card(
          color: state.online ? Colors.green.shade50 : Colors.orange.shade50,
          child: ListTile(
            leading: Icon(state.online ? Icons.wifi : Icons.wifi_off),
            title: Text(state.online ? 'Online' : 'Offline'),
            subtitle: Text('${state.pendentes} registro(s) pendente(s)'),
            trailing: state.sincronizando
                ? const SizedBox(
                    width: 24, height: 24, child: CircularProgressIndicator())
                : IconButton(
                    icon: const Icon(Icons.sync),
                    onPressed: () => context.read<SyncCubit>().sincronizar(),
                  ),
          ),
        );
      },
    );
  }
}
