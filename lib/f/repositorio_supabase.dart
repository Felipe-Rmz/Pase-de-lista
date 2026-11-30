// lib/repositorio_supabase.dart
//
// Implementación real con Supabase. Requiere `supabase_flutter` y que
// Supabase.initialize(...) se haya llamado en main.dart.
//
// IMPORTANTE: aquí NO se filtra quién ve qué. Eso lo hace la base de datos
// con RLS (ver esquema_supabase.sql): un maestro solo recibe sus grupos y
// alumnos, un alumno solo recibe lo suyo.

import 'package:supabase_flutter/supabase_flutter.dart';

import 'modelos.dart';
import 'repositorio.dart';

class RepositorioSupabase implements RepositorioAsistencia {
  final SupabaseClient _db = Supabase.instance.client;

  @override
  Future<List<Maestro>> obtenerMaestros() async {
    final data =
        await _db.from('maestros').select('id, usuario, nombre').order('nombre');
    return data.map<Maestro>((m) => Maestro.fromMap(m)).toList();
  }

  @override
  Future<List<Lista>> obtenerListas({String? maestroId}) async {
    if (maestroId == null) {
      // Root: todos los grupos. Maestro: solo los suyos (por RLS).
      final data = await _db.from('grupos').select('id, nombre').order('nombre');
      return data.map<Lista>((m) => Lista.fromMap(m)).toList();
    }
    final data = await _db
        .from('grupo_maestros')
        .select('grupos(id, nombre)')
        .eq('maestro_id', maestroId);
    final grupos = data
        .map<Lista>((m) => Lista.fromMap(m['grupos'] as Map<String, dynamic>))
        .toList();
    grupos.sort((a, b) => a.nombre.compareTo(b.nombre));
    return grupos;
  }

  @override
  Future<List<Lista>> obtenerGruposPorCarrera(String carrera) async {
    final data = await _db
        .from('grupos')
        .select('id, nombre, carrera, cuatrimestre, letra')
        .eq('carrera', carrera)
        .order('cuatrimestre')
        .order('letra');
    return data
        .map<Lista>((m) => Lista.fromMap(m))
        .where((g) => g.cuatrimestre != null && g.letra != null)
        .toList();
  }

  @override
  Future<List<Alumno>> obtenerAlumnos(String listaId) async {
    final data = await _db
        .from('alumnos')
        .select('id, matricula, nombre')
        .eq('grupo_id', listaId)
        .order('nombre');
    return data.map<Alumno>((m) => Alumno.fromMap(m)).toList();
  }

  @override
  Future<Map<String, Set<DateTime>>> obtenerAsistencias({
    required String listaId,
    required DateTime desde,
    required DateTime hasta,
  }) async {
    final resultado = <String, Set<DateTime>>{};
    // Supabase devuelve máximo 1000 filas por consulta, así que se pide por
    // páginas (30 días x 40 alumnos ya pasa de 1000).
    const tamanoPagina = 1000;
    var inicio = 0;
    while (true) {
      final data = await _db
          .from('asistencias')
          .select('alumno_id, fecha')
          .eq('grupo_id', listaId)
          .gte('fecha', _dia(desde))
          .lte('fecha', _dia(hasta))
          .order('id')
          .range(inicio, inicio + tamanoPagina - 1);
      for (final fila in data) {
        resultado
            .putIfAbsent(fila['alumno_id'] as String, () => <DateTime>{})
            .add(soloFecha(DateTime.parse(fila['fecha'] as String)));
      }
      if (data.length < tamanoPagina) break;
      inicio += tamanoPagina;
    }
    return resultado;
  }

  @override
  Future<void> marcarAsistencia() async {
    // La función del servidor pone la fecha de hoy y el grupo del alumno.
    await _db.rpc('marcar_asistencia');
  }

  @override
  Future<void> establecerAsistencia({
    required String alumnoId,
    required String listaId,
    required DateTime fecha,
    required bool presente,
  }) async {
    final dia = _dia(fecha);
    if (presente) {
      // Crea la fila (si ya existe ese día, la actualiza). Si el usuario no
      // es root, la base de datos lanza un error por las reglas RLS.
      await _db.from('asistencias').upsert(
        {'alumno_id': alumnoId, 'grupo_id': listaId, 'fecha': dia},
        onConflict: 'alumno_id,fecha',
      );
    } else {
      // Borra la fila. Con RLS, un usuario sin permiso no recibe error sino
      // cero filas borradas, por eso se pide el resultado y se comprueba.
      final borradas = await _db
          .from('asistencias')
          .delete()
          .eq('alumno_id', alumnoId)
          .eq('grupo_id', listaId)
          .eq('fecha', dia)
          .select('id');
      if (borradas.isEmpty) {
        throw StateError('No se pudo quitar la asistencia.');
      }
    }
  }

  @override
  Future<void> agregarAlumno({
    required String nombre,
    required String matricula,
    required String listaId,
  }) async {
    // MVP: los alumnos se crean de antemano (usuario de Auth + fila en
    // `alumnos`). Crear usuarios de Auth desde la app requiere una Edge
    // Function con la llave de administrador, que no debe ir en la app.
    throw UnsupportedError('Los alumnos se crean de antemano en el MVP.');
  }

  /// yyyy-MM-dd
  String _dia(DateTime d) {
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }
}
