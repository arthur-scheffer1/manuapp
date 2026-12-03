import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:uuid/uuid.dart';

import '../cubits/entidade_cubits.dart';
import '../models/ordem_servico.dart';
import '../widgets/lista_com_estados.dart';

final _formatoData = DateFormat('dd/MM/yyyy HH:mm');

/// LISTAGEM de ordens de serviço
class OrdemListaScreen extends StatelessWidget {
  const OrdemListaScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final equipamentos = context.watch<EquipamentoCubit>().itens;

    return Scaffold(
      appBar: AppBar(title: const Text('Ordens de Serviço')),
      floatingActionButton: FloatingActionButton(
        onPressed: () => Navigator.push(context,
            MaterialPageRoute(builder: (_) => const OrdemFormScreen())),
        child: const Icon(Icons.add),
      ),
      body: ListaComEstados<OrdemServicoCubit, OrdemServico>(
        textoVazio: 'Nenhuma ordem de serviço cadastrada',
        itemBuilder: (ordem) {
          final equip = equipamentos.where((e) => e.id == ordem.equipamentoId);
          return ListTile(
            leading: IconeSync(ordem.sincronizado),
            title: Text(ordem.descricao,
                maxLines: 1, overflow: TextOverflow.ellipsis),
            subtitle: Text(
                '${equip.isEmpty ? '-' : equip.first.nome} • ${ordem.status}'),
            // tocar no item = abrir detalhes
            onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                    builder: (_) => OrdemDetalheScreen(ordem: ordem))),
            trailing: IconButton(
              icon: const Icon(Icons.delete),
              onPressed: () => confirmarExclusao(
                  context, context.read<OrdemServicoCubit>(), ordem.id),
            ),
          );
        },
      ),
    );
  }
}

/// DETALHES da ordem, mostrando a foto tirada com a câmera
class OrdemDetalheScreen extends StatelessWidget {
  final OrdemServico ordem;
  const OrdemDetalheScreen({super.key, required this.ordem});

  @override
  Widget build(BuildContext context) {
    final equip = context
        .read<EquipamentoCubit>()
        .itens
        .where((e) => e.id == ordem.equipamentoId);
    final tecnico =
        context.read<TecnicoCubit>().itens.where((t) => t.id == ordem.tecnicoId);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalhes da ordem'),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            onPressed: () => Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                    builder: (_) => OrdemFormScreen(ordem: ordem))),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (ordem.foto != null && File(ordem.foto!).existsSync())
            Image.file(File(ordem.foto!), height: 250, fit: BoxFit.cover)
          else
            const SizedBox(
                height: 120,
                child: Center(child: Text('Sem foto'))),
          const SizedBox(height: 16),
          ListTile(title: const Text('Descrição'), subtitle: Text(ordem.descricao)),
          ListTile(title: const Text('Status'), subtitle: Text(ordem.status)),
          ListTile(
              title: const Text('Data'),
              subtitle: Text(_formatoData.format(ordem.data))),
          ListTile(
              title: const Text('Equipamento'),
              subtitle: Text(equip.isEmpty ? '-' : equip.first.nome)),
          ListTile(
              title: const Text('Técnico'),
              subtitle: Text(tecnico.isEmpty ? '-' : tecnico.first.nome)),
        ],
      ),
    );
  }
}

/// CADASTRO e EDIÇÃO de ordem de serviço (com câmera)
class OrdemFormScreen extends StatefulWidget {
  final OrdemServico? ordem;
  const OrdemFormScreen({super.key, this.ordem});

  @override
  State<OrdemFormScreen> createState() => _OrdemFormScreenState();
}

class _OrdemFormScreenState extends State<OrdemFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final _descricao = TextEditingController(text: widget.ordem?.descricao);
  late String _status = widget.ordem?.status ?? OrdemServico.statusPossiveis.first;
  late String? _equipamentoId = widget.ordem?.equipamentoId;
  late String? _tecnicoId = widget.ordem?.tecnicoId;
  late String? _foto = widget.ordem?.foto;

  /// RECURSO NATIVO: abre a câmera do celular com o image_picker.
  Future<void> _tirarFoto() async {
    final imagem = await ImagePicker().pickImage(
      source: ImageSource.camera,
      imageQuality: 60, // reduz o tamanho do arquivo
    );
    if (imagem == null) return; // usuário cancelou

    // A foto vem numa pasta temporária; copiamos para a pasta do app
    // para ela não ser apagada pelo sistema.
    final pasta = await getApplicationDocumentsDirectory();
    final destino = p.join(pasta.path, p.basename(imagem.path));
    await File(imagem.path).copy(destino);

    setState(() => _foto = destino);
  }

  void _salvar() {
    if (!_formKey.currentState!.validate()) return;

    final ordem = OrdemServico(
      id: widget.ordem?.id ?? const Uuid().v4(),
      descricao: _descricao.text.trim(),
      status: _status,
      data: widget.ordem?.data ?? DateTime.now(),
      foto: _foto,
      equipamentoId: _equipamentoId!,
      tecnicoId: _tecnicoId!,
    );
    context.read<OrdemServicoCubit>().salvar(ordem);
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final equipamentos = context.read<EquipamentoCubit>().itens;
    final tecnicos = context.read<TecnicoCubit>().itens;

    return Scaffold(
      appBar: AppBar(
          title: Text(widget.ordem == null ? 'Nova ordem' : 'Editar ordem')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            TextFormField(
              controller: _descricao,
              decoration: const InputDecoration(labelText: 'Descrição do problema'),
              maxLines: 3,
              validator: (v) => v!.trim().isEmpty ? 'Informe a descrição' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _status,
              decoration: const InputDecoration(labelText: 'Status'),
              items: OrdemServico.statusPossiveis
                  .map((s) => DropdownMenuItem(value: s, child: Text(s)))
                  .toList(),
              onChanged: (v) => setState(() => _status = v!),
            ),
            DropdownButtonFormField<String>(
              initialValue: _equipamentoId,
              decoration: const InputDecoration(labelText: 'Equipamento'),
              items: equipamentos
                  .map((e) => DropdownMenuItem(value: e.id, child: Text(e.nome)))
                  .toList(),
              onChanged: (v) => setState(() => _equipamentoId = v),
              validator: (v) => v == null ? 'Selecione o equipamento' : null,
            ),
            DropdownButtonFormField<String>(
              initialValue: _tecnicoId,
              decoration: const InputDecoration(labelText: 'Técnico'),
              items: tecnicos
                  .map((t) => DropdownMenuItem(value: t.id, child: Text(t.nome)))
                  .toList(),
              onChanged: (v) => setState(() => _tecnicoId = v),
              validator: (v) => v == null ? 'Selecione o técnico' : null,
            ),
            const SizedBox(height: 16),
            if (_foto != null && File(_foto!).existsSync())
              Image.file(File(_foto!), height: 200, fit: BoxFit.cover),
            OutlinedButton.icon(
              onPressed: _tirarFoto,
              icon: const Icon(Icons.camera_alt),
              label: Text(_foto == null ? 'Tirar foto do problema' : 'Tirar outra foto'),
            ),
            const SizedBox(height: 24),
            FilledButton(onPressed: _salvar, child: const Text('Salvar')),
          ],
        ),
      ),
    );
  }
}
