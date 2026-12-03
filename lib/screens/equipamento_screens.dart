import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import '../cubits/entidade_cubits.dart';
import '../models/equipamento.dart';
import '../widgets/lista_com_estados.dart';

/// LISTAGEM de equipamentos
class EquipamentoListaScreen extends StatelessWidget {
  const EquipamentoListaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Usado para mostrar o nome do setor em vez do id
    final setores = context.watch<SetorCubit>().itens;

    return Scaffold(
      appBar: AppBar(title: const Text('Equipamentos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const EquipamentoFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: ListaComEstados<EquipamentoCubit, Equipamento>(
        textoVazio: 'Nenhum equipamento cadastrado',
        itemBuilder: (equip) {
          final setor = setores.where((s) => s.id == equip.setorId);
          final nomeSetor = setor.isEmpty ? '-' : setor.first.nome;
          return ListTile(
            leading: IconeSync(equip.sincronizado),
            title: Text('${equip.codigo} - ${equip.nome}'),
            subtitle: Text('Setor: $nomeSetor'),
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => EquipamentoFormScreen(equipamento: equip))),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => confirmarExclusao(
                  context, context.read<EquipamentoCubit>(), equip.id),
            ),
          );
        },
      ),
    );
  }
}

/// CADASTRO e EDIÇÃO de equipamento
class EquipamentoFormScreen extends StatefulWidget {
  final Equipamento? equipamento;
  const EquipamentoFormScreen({super.key, this.equipamento});

  @override
  State<EquipamentoFormScreen> createState() => _EquipamentoFormScreenState();
}

class _EquipamentoFormScreenState extends State<EquipamentoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _nome = TextEditingController(text: widget.equipamento?.nome);
  late final _codigo = TextEditingController(text: widget.equipamento?.codigo);
  late String? _setorId = widget.equipamento?.setorId;

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final equipamento = Equipamento(
      id: widget.equipamento?.id ?? const Uuid().v4(),
      nome: _nome.text.trim(),
      codigo: _codigo.text.trim(),
      setorId: _setorId!,
    );
    context.read<EquipamentoCubit>().salvar(equipamento);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final setores = context.read<SetorCubit>().itens;

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.equipamento == null
              ? 'Novo equipamento'
              : 'Editar equipamento')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _codigo,
              decoration: const InputDecoration(labelText: 'Código'),
              validator: (v) => v!.trim().isEmpty ? 'Informe o código' : null,
            ),
            TextFormField(
              controller: _nome,
              decoration: const InputDecoration(labelText: 'Nome'),
              validator: (v) => v!.trim().isEmpty ? 'Informe o nome' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _setorId,
              decoration: const InputDecoration(labelText: 'Setor'),
              items: setores
                  .map((s) => DropdownMenuItem(value: s.id, child: Text(s.nome)))
                  .toList(),
              onChanged: (v) => setState(() => _setorId = v),
              validator: (v) => v == null ? 'Selecione o setor' : null,
            ),
            if (setores.isEmpty)
              const Padding(
                padding: EdgeInsets.only(top: 8),
                child: Text('Cadastre um setor primeiro.',
                    style: TextStyle(color: Colors.red)),
              ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _salvar, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}
