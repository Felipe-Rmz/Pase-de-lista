import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'materias.dart';
import 'pantalla_login.dart';
import 'pantalla_pase_lista.dart';
import 'repositorio_supabase.dart';
import 'widgets.dart';
import 'pantalla_carreras.dart';
import 'servicio_auth.dart';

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
  // Alumno: se queda como lo tiene tu equipo.
  if (rol == 'alumno') {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(builder: (_) => PantallaMaterias()),
    );
    return;
  }

  // Root: ahora empieza en Carreras.
  if (rol == 'root') {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaCarreras(
          repositorio: RepositorioSupabase(),
          onSalir: () async {
            await ServicioAuth().cerrarSesion();
            if (!context.mounted) return;
            Navigator.of(context).popUntil((r) => r.isFirst);
          },
        ),
      ),
    );
    return;
  }

  // Maestro: queda igual que antes.
  Navigator.of(context).pushReplacement(
    MaterialPageRoute(
      builder: (_) => PantallaPaseLista(repositorio: RepositorioSupabase()),
    ),
  );
},
        ),
      ),
    );
  }
}