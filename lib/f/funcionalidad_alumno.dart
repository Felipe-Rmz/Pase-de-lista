import 'package:supabase_flutter/supabase_flutter.dart';

import 'modelos.dart';
import 'repositorio_supabase.dart';

class Materia {
  final String grupoId;
  final String alumnoId;
  final String nombre;
  final bool abierta;
  bool asistenciaRegistrada;

  Materia({
    required this.grupoId,
    required this.alumnoId,
    required this.nombre,
    this.abierta = true,
    this.asistenciaRegistrada = false,
  });
}

/// Carga el grupo del alumno con sesión iniciada.
/// La matrícula sale del correo (ServicioAuth usa '<matricula>@alumnos.app').
Future<List<Materia>> cargarMaterias() async {
  final db = Supabase.instance.client;
  final correo = db.auth.currentUser?.email ?? '';
  final matricula = correo.split('@').first;

  final alumno = await db
      .from('alumnos')
      .select('id, grupo_id, grupos(nombre)')
      .eq('matricula', matricula)
      .maybeSingle();
  if (alumno == null) return [];

  final hoy = soloFecha(DateTime.now());
  final dia =
      '${hoy.year}-${hoy.month.toString().padLeft(2, '0')}-${hoy.day.toString().padLeft(2, '0')}';

  final yaMarco = await db
      .from('asistencias')
      .select('id')
      .eq('alumno_id', alumno['id'] as String)
      .eq('fecha', dia)
      .limit(1);

  return [
    Materia(
      grupoId: alumno['grupo_id'] as String,
      alumnoId: alumno['id'] as String,
      nombre: (alumno['grupos'] as Map<String, dynamic>)['nombre'] as String,
      asistenciaRegistrada: yaMarco.isNotEmpty,
    ),
  ];
}

/// Registra la asistencia de hoy en Supabase.
Future<void> marcarPresente(Materia materia) async {
  await RepositorioSupabase().marcarAsistencia();
  materia.asistenciaRegistrada = true;
}
