import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'f/materias.dart';
import 'f/pantalla_login.dart';
import 'f/pantalla_pase_lista.dart';
import 'f/repositorio_supabase.dart';
import 'f/widgets.dart';
import 'maestro.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: const String.fromEnvironment('SUPABASE_URL'),
    anonKey: const String.fromEnvironment('SUPABASE_ANON_KEY'),
  );

  runApp(const PaseListaApp());
}

class PaseListaApp extends StatelessWidget {
  const PaseListaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pase de lista',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(useMaterial3: true, colorSchemeSeed: AppColores.rojo),
      home: Builder(
        builder: (context) => PantallaLogin(
          onSesionIniciada: (rol) {
            Widget destino;
            if (rol == 'alumno') {
              destino = PantallaMaterias();
            } else if (rol == 'maestro') {
              destino = const PantallaGruposMaestro();
            } else {
              destino = PantallaPaseLista(repositorio: RepositorioSupabase());
            }
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(builder: (_) => destino),
            );
          },
        ),
      ),
    );
  }
}