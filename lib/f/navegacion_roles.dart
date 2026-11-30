// lib/f/navegacion_roles.dart
//
// Navegación según el rol y cierre de sesión. Centraliza lo que antes
// dependía de cómo se abriera la pantalla de login.

import 'package:flutter/material.dart';

import '../maestro.dart';
import 'materias.dart';
import 'pantalla_carreras.dart';
import 'pantalla_login.dart';
import 'repositorio_supabase.dart';
import 'servicio_auth.dart';
import 'widgets.dart';

/// Abre la pantalla que corresponde al rol ('root', 'maestro' o 'alumno').
/// Usa `push` para que el login quede debajo en la navegación.
void irSegunRol(BuildContext context, String rol) {
  final Widget destino = switch (rol) {
    'root' => PantallaCarreras(
        repositorio: RepositorioSupabase(),
        onSalir: () => cerrarSesionYVolverAlLogin(context),
      ),
    'alumno' => PantallaMaterias(),
    _ => const PantallaGruposMaestro(),
  };
  Navigator.of(context).push(MaterialPageRoute(builder: (_) => destino));
}

/// Cierra la sesión de Supabase y deja el login como única pantalla.
/// Úsalo en cualquier botón "Salir":
///   onPressed: () => cerrarSesionYVolverAlLogin(context),
Future<void> cerrarSesionYVolverAlLogin(BuildContext context) async {
  final navegador = Navigator.of(context);
  try {
    await ServicioAuth().cerrarSesion();
  } catch (_) {
    // Si no hay sesión que cerrar, igual se vuelve al login.
  }
  navegador.pushAndRemoveUntil(
    MaterialPageRoute(builder: (_) => const PantallaLogin()),
    (_) => false,
  );
}


class BotonSalir extends StatelessWidget {
  const BotonSalir({super.key});

  @override
  Widget build(BuildContext context) {
    return BotonRojo(
      texto: 'Salir',
      onPressed: () => cerrarSesionYVolverAlLogin(context),
    );
  }
}
