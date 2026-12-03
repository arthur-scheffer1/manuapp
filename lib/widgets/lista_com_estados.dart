import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../cubits/crud_cubit.dart';
import '../cubits/lista_state.dart';
import '../models/modelo.dart';

/// Widget usado pelas 4 telas de listagem.
/// O BlocBuilder redesenha a tela sempre que o Cubit emite um novo estado,
/// e para cada estado mostramos algo diferente.
class ListaComEstados<C extends CrudCubit<T>, T extends Modelo>
    extends StatelessWidget {
  final String textoVazio;
  final Widget Function(T item) itemBuilder;

  const ListaComEstados({
    super.key,
    required this.textoVazio,
    required this.itemBuilder,
  });

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<C, ListaState<T>>(
      builder: (context, state) {
        // 1) Carregando
        if (state is ListaCarregando<T>) {
          return const Center(child: CircularProgressIndicator());
        }
        // 2) Erro
        if (state is ListaErro<T>) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.error, color: Colors.red, size: 48),
                Text(state.mensagem, textAlign: TextAlign.center),
                TextButton(
                  onPressed: () => context.read<C>().carregar(),
                  child: const Text('Tentar novamente'),
                ),
              ],
            ),
          );
        }
        // 3) Vazio
        if (state is ListaVazia<T>) {
          return Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(Icons.inbox, size: 48, color: Colors.grey),
                Text(textoVazio),
              ],
            ),
          );
        }
        // 4) Carregado
        final itens = (state as ListaCarregada<T>).itens;
        return ListView.builder(
          itemCount: itens.length,
          itemBuilder: (context, i) => itemBuilder(itens[i]),
        );
      },
    );
  }
}

/// Ícone que mostra se o registro já foi para o Supabase.
class IconeSync extends StatelessWidget {
  final bool sincronizado;
  const IconeSync(this.sincronizado, {super.key});

  @override
  Widget build(BuildContext context) => Icon(
        sincronizado ? Icons.cloud_done : Icons.cloud_upload,
        color: sincronizado ? Colors.green : Colors.orange,
        size: 20,
      );
}

/// Pergunta se quer mesmo excluir e mostra o erro caso a regra impeça.
Future<void> confirmarExclusao(
    BuildContext context, CrudCubit cubit, String id) async {
  final confirmou = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      title: const Text('Excluir'),
      content: const Text('Deseja realmente excluir este registro?'),
      actions: [
        TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancelar')),
        TextButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            child: const Text('Excluir')),
      ],
    ),
  );
  if (confirmou != true) return;

  final erro = await cubit.excluir(id);
  if (erro != null && context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(erro)));
  }
}
