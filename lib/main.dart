import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';
import 'cubits/entidade_cubits.dart';
import 'cubits/sync_cubit.dart';
import 'screens/home_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Conecta no Supabase (a API)
  await Supabase.initialize(url: supabaseUrl, publishableKey: supabaseKey);

  // Cubit da sincronização: começa a escutar a internet
  final syncCubit = SyncCubit();
  await syncCubit.iniciar();

  runApp(ManuApp(syncCubit: syncCubit));
}

class ManuApp extends StatelessWidget {
  final SyncCubit syncCubit;
  const ManuApp({super.key, required this.syncCubit});

  @override
  Widget build(BuildContext context) {
    // Disponibiliza os Cubits para todas as telas do app.
    // "..carregar()" já busca os dados do SQLite ao abrir.
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: syncCubit),
        BlocProvider(create: (_) => SetorCubit(syncCubit)..carregar()),
        BlocProvider(create: (_) => EquipamentoCubit(syncCubit)..carregar()),
        BlocProvider(create: (_) => TecnicoCubit(syncCubit)..carregar()),
        BlocProvider(create: (_) => OrdemServicoCubit(syncCubit)..carregar()),
      ],
      child: MaterialApp(
        title: 'ManuApp',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
        home: const HomeScreen(),
      ),
    );
  }
}
