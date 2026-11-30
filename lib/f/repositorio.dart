// lib/repositorio.dart
//
// Capa de datos. Las pantallas SOLO hablan con `RepositorioAsistencia`.
// `RepositorioMock` = datos de prueba. `RepositorioSupabase` (archivo
// repositorio_supabase.dart) = datos reales. Se cambia en main.dart.

import 'modelos.dart';

abstract class RepositorioAsistencia {
  /// Maestros (para el combobox del root). Un maestro normal solo recibe
  /// su propio registro (lo filtra la base de datos).
  Future<List<Maestro>> obtenerMaestros();

  /// Grupos.
  /// - Root con [maestroId]: los grupos de ese maestro.
  /// - Root sin [maestroId]: todos los grupos.
  /// - Maestro: siempre solo sus grupos (lo filtra la base de datos).
  Future<List<Lista>> obtenerListas({String? maestroId});

  /// Grupos de una carrera ('TID', 'IDIA' o 'ITI') con su cuatrimestre y
  /// letra. Se omiten los grupos que aún no los tengan registrados.
  Future<List<Lista>> obtenerGruposPorCarrera(String carrera);

  /// Alumnos que pertenecen a un grupo.
  Future<List<Alumno>> obtenerAlumnos(String listaId);

  /// Por alumno, el conjunto de días (solo fecha) en que SÍ hubo asistencia.
  /// Un día que no está en el conjunto se pinta como falta (rojo).
  Future<Map<String, Set<DateTime>>> obtenerAsistencias({
    required String listaId,
    required DateTime desde,
    required DateTime hasta,
  });

  /// Fija la asistencia de un alumno en un día: [presente] true = asistencia
  /// (verde), false = inasistencia (rojo). Solo el root puede hacerlo; la
  /// base de datos rechaza el cambio a los demás roles.
  Future<void> establecerAsistencia({
    required String alumnoId,
    required String listaId,
    required DateTime fecha,
    required bool presente,
  });

  /// El alumno con sesión iniciada registra su asistencia de hoy.
  Future<void> marcarAsistencia();

  /// Inscribe un alumno nuevo en un grupo.
  /// En el MVP los alumnos se crean de antemano, así que la versión de
  /// Supabase todavía no lo soporta.
  Future<void> agregarAlumno({
    required String nombre,
    required String matricula,
    required String listaId,
  });
}

/// Datos de prueba para ver las pantallas funcionando sin backend.
class RepositorioMock implements RepositorioAsistencia {
  // Alumnos agregados desde la pantalla de inscripción (solo en memoria).
  final Map<String, List<Alumno>> _agregados = {};

  // Cambios hechos a mano desde el pase de lista (alumno -> día -> presente).
  final Map<String, Map<DateTime, bool>> _cambios = {};

  @override
  Future<List<Maestro>> obtenerMaestros() async {
    await Future.delayed(const Duration(milliseconds: 300));
    return const [
      Maestro(id: 'm1', usuario: 'prof.perez', nombre: 'Profesor Pérez'),
      Maestro(id: 'm2', usuario: 'prof.gomez', nombre: 'Profesora Gómez'),
    ];
  }

  @override
  Future<List<Lista>> obtenerListas({String? maestroId}) async {
    await Future.delayed(const Duration(milliseconds: 400));
    const todas = [
      Lista(id: 'l1', nombre: 'Matemáticas 3A', carrera: 'TID', cuatrimestre: 3, letra: 'A'),
      Lista(id: 'l2', nombre: 'Programación 5B', carrera: 'TID', cuatrimestre: 5, letra: 'B'),
      Lista(id: 'l3', nombre: 'Inteligencia Artificial 7A', carrera: 'TID', cuatrimestre: 7, letra: 'A'),
      Lista(id: 'l4', nombre: 'Matemáticas 4B', carrera: 'TID', cuatrimestre: 4, letra: 'B'),
    ];
    if (maestroId == 'm1') return todas.sublist(0, 2);
    if (maestroId == 'm2') return todas.sublist(1);
    return todas;
  }

  @override
  Future<List<Lista>> obtenerGruposPorCarrera(String carrera) async {
    final todos = await obtenerListas();
    return todos.where((g) => g.carrera == carrera).toList();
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
  Future<void> marcarAsistencia() async {
    await Future.delayed(const Duration(milliseconds: 300));
  }

  @override
  Future<void> establecerAsistencia({
    required String alumnoId,
    required String listaId,
    required DateTime fecha,
    required bool presente,
  }) async {
    await Future.delayed(const Duration(milliseconds: 200));
    _cambios.putIfAbsent(alumnoId, () => {})[soloFecha(fecha)] = presente;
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
      // Aplica los cambios hechos a mano para que se conserven al recargar.
      final cambios = _cambios[alumnos[i].id];
      if (cambios != null) {
        cambios.forEach((dia, presente) {
          if (presente) {
            presentes.add(dia);
          } else {
            presentes.remove(dia);
          }
        });
      }
      resultado[alumnos[i].id] = presentes;
    }
    return resultado;
  }
}
