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
