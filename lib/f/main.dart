// lib/main.dart

import 'package:flutter/material.dart';

import 'pantalla_pase_lista.dart';
import 'repositorio.dart';
import 'widgets.dart';
import 'pantalla_inscribir_alumno.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Futuro Supabase:
  // await Supabase.initialize(
  //   url: 'https://TU-PROYECTO.supabase.co',
  //   anonKey: 'TU-ANON-KEY',
  // );

  runApp(const PaseListaApp());
}

class PaseListaApp extends StatelessWidget {
  const PaseListaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Pase de lista',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: AppColores.rojo,
      ),
      // Cambia RepositorioMock() por RepositorioSupabase() cuando esté listo.
      home: PantallaPaseLista(repositorio: RepositorioMock()),
    );
  }
}
