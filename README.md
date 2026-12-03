# ManuApp

Controle de manutenção industrial: Flutter + Cubit + SQLite (offline-first) + Supabase + câmera.

## Estrutura

```
lib/
  main.dart                  inicia Supabase, SyncCubit e registra os Cubits
  config.dart                URL e chave do Supabase
  models/                    Setor, Equipamento, Tecnico, OrdemServico (toMap/fromMap)
  data/
    database_helper.dart     cria o banco SQLite (sqflite)
    repositorio.dart         CRUD local + envio ao Supabase (offline-first)
    repositorios.dart        um repositório por tabela
  cubits/
    lista_state.dart         4 estados: Carregando, Vazia, Erro, Carregada
    crud_cubit.dart          carregar / salvar / excluir (base)
    entidade_cubits.dart     SetorCubit, EquipamentoCubit, TecnicoCubit, OrdemServicoCubit
    sync_cubit.dart          escuta a internet (connectivity_plus) e sincroniza
  widgets/lista_com_estados.dart   BlocBuilder que desenha cada estado
  screens/                   telas de lista, formulário (cadastro/edição) e detalhes
supabase_tabelas.sql         script das tabelas no Supabase
```

## Roteiro da apresentação (sugestão de divisão)

1. **Demonstração**: cadastrar setor → equipamento → técnico → ordem com foto. Ligar o
   modo avião, cadastrar/excluir algo (ícone laranja, contador de pendentes), desligar o
   modo avião e ver os ícones ficarem verdes e os dados aparecerem no Supabase.
2. **Arquitetura e estados**: `lista_state.dart` → `crud_cubit.dart` (método `carregar`
   emitindo os estados) → `lista_com_estados.dart` (BlocBuilder) → `main.dart` (MultiBlocProvider).
   Regras de exclusão em `entidade_cubits.dart`.
3. **Dados / offline-first**: `database_helper.dart` (colunas `sincronizado` e `excluido`)
   → `repositorio.dart` (`salvar`, `excluir` lógico, `enviarPendentes`, `enviarExclusoes`)
   → `sync_cubit.dart` (connectivity_plus, ordem pais→filhos e filhos→pais).
4. **Recurso nativo**: `_tirarFoto()` em `ordem_servico_screens.dart` (image_picker com a
   câmera) e a foto exibida em `OrdemDetalheScreen`.

## Fluxo offline-first em uma frase

Toda gravação vai primeiro no SQLite com `sincronizado = 0`; exclusão só marca
`excluido = 1`; quando há internet o `SyncCubit` faz `upsert`/`delete` no Supabase e
marca/apaga localmente.

## Rodar

```
flutter pub get
flutter run
```
(precisa do Android SDK / Android Studio e um celular ou emulador)
