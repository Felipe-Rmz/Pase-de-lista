import 'f/modelos.dart';
import 'f/repositorio_supabase.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
// ---------- DATOS DE EJEMPLO (se pueden borrar cuando ya no se usen) ----------

const List<String> gruposMaestro = [
  'TID 4° "B"',
  'IDIA 1° "A"',
  'ITI 8° "C"',
];

const List<String> fechasMaestro = [
  '12/12/12',
  '12/12/13',
  '12/12/14',
  '12/12/15',
];

const List<String> alumnosMaestro = [
  'alumno 1',
  'alumno 1',
  'alumno 1',
  'alumno 1',
];

List<List<bool>> _asistenciaInicial() {
  return [
    [true, false, true, true],
    [true, true, true, false],
    [true, false, false, true],
    [true, true, true, true],
  ];
}

String grupoSeleccionadoMaestro = 'general';

void seleccionarGrupoMaestro(String grupo) {
  grupoSeleccionadoMaestro = grupo;
}

final Map<String, List<List<bool>>> _asistenciaGuardada = {};

List<List<bool>> cargarAsistenciaMaestro() {
  final guardada =
      _asistenciaGuardada[grupoSeleccionadoMaestro] ?? _asistenciaInicial();

  return _copiar(guardada);
}

void guardarAsistenciaMaestro(List<List<bool>> asistencia) {
  _asistenciaGuardada[grupoSeleccionadoMaestro] = _copiar(asistencia);
}

List<List<bool>> _copiar(List<List<bool>> original) {
  return [
    for (final fila in original) List<bool>.of(fila),
  ];
}

// ---------- DATOS REALES (Supabase) ----------

class AsistenciaGrupo {
  final List<Alumno> alumnos;
  final List<DateTime> fechas;
  final List<List<bool>> matriz; // matriz[alumno][fecha]

  const AsistenciaGrupo({
    required this.alumnos,
    required this.fechas,
    required this.matriz,
  });
}

/// Alumnos de un grupo y su asistencia en los últimos [dias] días
/// (se omiten sábados y domingos).
Future<AsistenciaGrupo> cargarAsistenciaGrupo(
  String grupoId, {
  int dias = 30,
}) async {
  final repo = RepositorioSupabase();
  final hoy = soloFecha(DateTime.now());
  final desde = DateTime(hoy.year, hoy.month, hoy.day - (dias - 1));

  final fechas = <DateTime>[];
  for (var i = 0; i < dias; i++) {
    final d = DateTime(desde.year, desde.month, desde.day + i);
    if (d.weekday <= DateTime.friday) fechas.add(d);
  }

  final alumnos = await repo.obtenerAlumnos(grupoId);
  final presentes = await repo.obtenerAsistencias(
    listaId: grupoId,
    desde: desde,
    hasta: hoy,
  );

  final matriz = [
    for (final a in alumnos)
      [
        for (final f in fechas)
          (presentes[a.id] ?? const <DateTime>{}).contains(f),
      ],
  ];

  return AsistenciaGrupo(alumnos: alumnos, fechas: fechas, matriz: matriz);
}
String _fechaSql(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

/// Guarda en Supabase solo las casillas que cambiaron respecto a [original].
Future<void> guardarCambiosAsistencia({
  required String grupoId,
  required AsistenciaGrupo original,
  required List<List<bool>> editada,
}) async {
  final cambios = <Map<String, dynamic>>[];
  for (var i = 0; i < original.alumnos.length; i++) {
    for (var j = 0; j < original.fechas.length; j++) {
      if (original.matriz[i][j] != editada[i][j]) {
        cambios.add({
          'alumno_id': original.alumnos[i].id,
          'fecha': _fechaSql(original.fechas[j]),
          'presente': editada[i][j],
        });
      }
    }
  }
  if (cambios.isEmpty) return;

  await Supabase.instance.client.rpc('guardar_asistencias', params: {
    'p_grupo_id': grupoId,
    'p_cambios': cambios,
  });
}