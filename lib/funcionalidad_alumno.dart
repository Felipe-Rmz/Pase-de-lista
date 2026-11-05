
class Materia {

  String nombre;
  bool abierta;
  bool asistenciaRegistrada;

  Materia({
    required this.nombre,
    required this.abierta,
    this.asistenciaRegistrada = false,
  });

}


// LISTA DE MATERIAS

List<Materia> materias = [

  Materia(
    nombre: 'DAM-ES',
    abierta: true,
  ),

  Materia(
    nombre: 'CVV-ES',
    abierta: false,
  ),

  Materia(
    nombre: 'AIV-ES',
    abierta: false,
  ),

];


// REGISTRAR ASISTENCIA

void marcarPresente(Materia materia) {

  materia.asistenciaRegistrada = true;

}
