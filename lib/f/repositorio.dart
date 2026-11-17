// lib/repositorio.dart
//
// Capa de datos. La pantalla SOLO habla con `RepositorioAsistencia`.
// Hoy usa `RepositorioMock` (datos de prueba); cuando tengas Supabase
// crea `RepositorioSupabase` y cámbialo en main.dart. La pantalla no cambia.

import 'modelos.dart';

abstract class RepositorioAsistencia {
  /// Listas de asistencia del maestro que inició sesión.
  Future<List<Lista>> obtenerListas();

  /// Alumnos que pertenecen a una lista.
  Future<List<Alumno>> obtenerAlumnos(String listaId);

  /// Por alumno, el conjunto de días (solo fecha) en que SÍ hubo asistencia.
  /// Un día que no está en el conjunto se pinta como falta (rojo).
  Future<Map<String, Set<DateTime>>> obtenerAsistencias({
    required String listaId,
    required DateTime desde,
    required DateTime hasta,
  });

  /// Inscribe un alumno nuevo en un grupo (lista).
  /// Pendiente al definir la base de datos: qué hacer si la matrícula
  /// ya existe (hoy no se revisa).
  Future<void> agregarAlumno({
    required String nombre,
    required String matricula,
    required String listaId,
  });
}

/// Datos de prueba para ver la pantalla funcionando sin backend.
class RepositorioMock implements RepositorioAsistencia {
  // Alumnos agregados desde la pantalla de inscripción (solo en memoria).
  final Map<String, List<Alumno>> _agregados = {};

  @override
  Future<List<Lista>> obtenerListas() async {
    await Future.delayed(const Duration(milliseconds: 400));
    return const [
      Lista(id: 'l1', nombre: 'Matemáticas - 3A'),
      Lista(id: 'l2', nombre: 'Programación - 5B'),
      Lista(id: 'l3', nombre: 'Inteligencia Artificial - 7A'),
    ];
  }

  @override
  Future<List<Alumno>> obtenerAlumnos(String listaId) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final cantidad = listaId == 'l1' ? 12 : 25;
    final base = List.generate(
      cantidad,
      (i) => Alumno(id: '$listaId-a$i', nombre: 'Alumno ${i + 1}'),
    );
    return [...base, ...(_agregados[listaId] ?? const <Alumno>[])];
  }

  @override
  Future<void> agregarAlumno({
    required String nombre,
    required String matricula,
    required String listaId,
  }) async {
    await Future.delayed(const Duration(milliseconds: 400));
    _agregados.putIfAbsent(listaId, () => []).add(
          Alumno(
            id: '$listaId-m$matricula',
            nombre: nombre,
            matricula: matricula,
          ),
        );
  }

  @override
  Future<Map<String, Set<DateTime>>> obtenerAsistencias({
    required String listaId,
    required DateTime desde,
    required DateTime hasta,
  }) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final alumnos = await obtenerAlumnos(listaId);
    final dias = hasta.difference(desde).inDays;
    final resultado = <String, Set<DateTime>>{};
    for (var i = 0; i < alumnos.length; i++) {
      final presentes = <DateTime>{};
      for (var d = 0; d <= dias; d++) {
        // Patrón pseudo-aleatorio fijo: ~1 de cada 5 es falta.
        if ((i * 7 + d * 3) % 5 != 0) {
          presentes.add(soloFecha(desde.add(Duration(days: d))));
        }
      }
      resultado[alumnos[i].id] = presentes;
    }
    return resultado;
  }
}

// ---------------------------------------------------------------------------
// Esqueleto para cuando conectes Supabase (agrega `supabase_flutter`):
//
// import 'package:supabase_flutter/supabase_flutter.dart';
//
// class RepositorioSupabase implements RepositorioAsistencia {
//   final SupabaseClient _db = Supabase.instance.client;
//
//   @override
//   Future<List<Lista>> obtenerListas() async {
//     final data = await _db.from('listas').select('id, nombre').order('nombre');
//     return data.map<Lista>((m) => Lista.fromMap(m)).toList();
//   }
//
//   @override
//   Future<List<Alumno>> obtenerAlumnos(String listaId) async {
//     final data = await _db
//         .from('lista_alumnos')
//         .select('alumnos(id, nombre)')
//         .eq('lista_id', listaId);
//     return data
//         .map<Alumno>((m) => Alumno.fromMap(m['alumnos']))
//         .toList();
//   }
//
//   @override
//   Future<Map<String, Set<DateTime>>> obtenerAsistencias({
//     required String listaId,
//     required DateTime desde,
//     required DateTime hasta,
//   }) async {
//     final data = await _db
//         .from('asistencias')
//         .select('alumno_id, fecha')
//         .eq('lista_id', listaId)
//         .gte('fecha', desde.toIso8601String().substring(0, 10))
//         .lte('fecha', hasta.toIso8601String().substring(0, 10));
//     final res = <String, Set<DateTime>>{};
//     for (final fila in data) {
//       res
//           .putIfAbsent(fila['alumno_id'] as String, () => <DateTime>{})
//           .add(soloFecha(DateTime.parse(fila['fecha'] as String)));
//     }
//     return res;
//   }
//
//   @override
//   Future<void> agregarAlumno({
//     required String nombre,
//     required String matricula,
//     required String listaId,
//   }) async {
//     // Pendiente: adaptar a la estructura final de la base de datos.
//     // Ej.: insertar en 'alumnos' y vincular con el grupo.
//     final alumno = await _db
//         .from('alumnos')
//         .insert({'nombre': nombre, 'matricula': matricula})
//         .select('id')
//         .single();
//     await _db
//         .from('lista_alumnos')
//         .insert({'lista_id': listaId, 'alumno_id': alumno['id']});
//   }
// }
