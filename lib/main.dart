import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'f/materias.dart';
import 'f/pantalla_carreras.dart';
import 'f/pantalla_login.dart';
import 'f/repositorio_supabase.dart';
import 'f/servicio_auth.dart';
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

            // Alumno y maestro: igual que lo tiene el equipo.
            final Widget destino = rol == 'alumno'
                ? PantallaMaterias()
                : const PantallaGruposMaestro();
            Navigator.of(context).push(
              MaterialPageRoute(builder: (_) => destino),
            );
          },
        ),
      ),
    );
  }
}