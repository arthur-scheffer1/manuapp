import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../cubits/entidade_cubits.dart';
import '../models/setor.dart';
import '../widgets/lista_com_estados.dart';

/// LISTAGEM de setores
class SetorListaScreen extends StatelessWidget {
  const SetorListaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Setores')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const SetorFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: ListaComEstados<SetorCubit, Setor>(
        textoVazio: 'Nenhum setor cadastrado',
        itemBuilder: (setor) => ListTile(
          leading: IconeSync(setor.sincronizado),
          title: Text(setor.nome),
          // tocar no item = editar
          onTap: () => Navigator.push(context,
              MaterialPageRoute(builder: (_) => SetorFormScreen(setor: setor))),
          trailing: IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () =>
                confirmarExclusao(context, context.read<SetorCubit>(), setor.id),
          ),
        ),
      ),
    );
  }
}

/// CADASTRO e EDIÇÃO de setor (se receber um setor, está editando)
class SetorFormScreen extends StatefulWidget {
  final Setor? setor;
  const SetorFormScreen({super.key, this.setor});

  @override
  State<SetorFormScreen> createState() => _SetorFormScreenState();
}

class _SetorFormScreenState extends State<SetorFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.setor?.nome);

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final setor = Setor(
      id: widget.setor?.id ?? const Uuid().v4(), // novo id se for cadastro
      nome: _nome.text.trim(),
    );
    context.read<SetorCubit>().salvar(setor);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(widget.setor == null ? 'Novo setor' : 'Editar setor')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (v) => v!.trim().isEmpty ? 'Informe o nome' : null,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _salvar, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}
