import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../cubits/entidade_cubits.dart';
import '../models/tecnico.dart';
import '../widgets/lista_com_estados.dart';

/// LISTAGEM de técnicos
class TecnicoListaScreen extends StatelessWidget {
  const TecnicoListaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Técnicos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const TecnicoFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: ListaComEstados<TecnicoCubit, Tecnico>(
        textoVazio: 'Nenhum técnico cadastrado',
        itemBuilder: (tecnico) => ListTile(
          leading: IconeSync(tecnico.sincronizado),
          title: Text(tecnico.nome),
          subtitle: Text('${tecnico.especialidade} • ${tecnico.telefone}'),
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => TecnicoFormScreen(tecnico: tecnico))),
          trailing: IconButton(
            icon: const Icon(Icons.delete),
            onPressed: () => confirmarExclusao(
                context, context.read<TecnicoCubit>(), tecnico.id),
          ),
        ),
      ),
    );
  }
}

/// CADASTRO e EDIÇÃO de técnico
class TecnicoFormScreen extends StatefulWidget {
  final Tecnico? tecnico;
  const TecnicoFormScreen({super.key, this.tecnico});

  @override
  State<TecnicoFormScreen> createState() => _TecnicoFormScreenState();
}

class _TecnicoFormScreenState extends State<TecnicoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.tecnico?.nome);
  late final _especialidade =
      TextEditingController(text: widget.tecnico?.especialidade);
  late final _telefone = TextEditingController(text: widget.tecnico?.telefone);

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final tecnico = Tecnico(
      id: widget.tecnico?.id ?? const Uuid().v4(),
      nome: _nome.text.trim(),
      especialidade: _especialidade.text.trim(),
      telefone: _telefone.text.trim(),
    );
    context.read<TecnicoCubit>().salvar(tecnico);
    Navigator.pop(context);
  }

  String? _obrigatorio(String? v) =>
      v!.trim().isEmpty ? 'Campo obrigatório' : null;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title:
              Text(widget.tecnico == null ? 'Novo técnico' : 'Editar técnico')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: _obrigatorio,
            ),
            TextFormField(
              controller: _especialidade,
              decoration: const InputDecoration(labelText: 'Especialidade'),
              validator: _obrigatorio,
            ),
            TextFormField(
              controller: _telefone,
              decoration: const InputDecoration(labelText: 'Telefone'),
              keyboardType: TextInputType.phone,
              validator: _obrigatorio,
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _salvar, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}
