import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'pantalla_login.dart';
import 'pantalla_pase_lista.dart';
import 'repositorio_supabase.dart';
import 'widgets.dart';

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
            if (rol == 'alumno') {
              // Pendiente: pantalla del alumno.
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Pantalla de alumno pendiente')),
              );
              return;
            }
            Navigator.of(context).pushReplacement(
              MaterialPageRoute(
                builder: (_) =>
                    PantallaPaseLista(repositorio: RepositorioSupabase()),
              ),
            );
          },
        ),
      ),
    );
  }
}