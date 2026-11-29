import 'package:supabase_flutter/supabase_flutter.dart';

class ServicioAuth {
  static const String dominioMaestros = 'maestros.app';
  static const String dominioAlumnos = 'alumnos.app';

  final SupabaseClient _db = Supabase.instance.client;

  /// true si el texto son solo números (es una matrícula).
  static bool esMatricula(String texto) =>
      RegExp(r'^\d+$').hasMatch(texto.trim());

  /// Inicia sesión y devuelve el rol: 'root', 'maestro' o 'alumno'.
  /// Para alumnos no se usa [contrasena].
  Future<String> iniciarSesion({
    required String identificador,
    String? contrasena,
  }) async {
    final id = identificador.trim().toLowerCase();
    final String email;
    final String password;
    if (esMatricula(id)) {
      email = '$id@$dominioAlumnos';
      password = 'mat-$id';
    } else {
      email = '$id@$dominioMaestros';
      password = contrasena ?? '';
    }

    await _db.auth.signInWithPassword(email: email, password: password);
    return obtenerRol();
  }

  /// Rol del usuario con sesión iniciada (tabla `perfiles`).
  Future<String> obtenerRol() async {
    final fila = await _db
        .from('perfiles')
        .select('rol')
        .eq('id', _db.auth.currentUser!.id)
        .single();
    return fila['rol'] as String;
  }

  /// UUID del usuario con sesión iniciada (null si no hay sesión).
  String? get usuarioId => _db.auth.currentUser?.id;

  Future<void> cerrarSesion() => _db.auth.signOut();

  bool get haySesion => _db.auth.currentSession != null;
}