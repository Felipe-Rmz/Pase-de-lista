// lib/modelos.dart
//
// Modelos de datos de la app.
// Nota: `Lista` representa un GRUPO (tabla `grupos` en Supabase). Se dejó el
// nombre para no romper las pantallas existentes.

/// Un grupo de alumnos (tabla `grupos`).
class Lista {
  final String id;
  final String nombre;

  /// 'TID', 'IDIA' o 'ITI'. Opcional: solo viene en las consultas por carrera.
  final String? carrera;

  /// Número de cuatrimestre (1, 2, 3...) y letra del grupo (A, B...).
  final int? cuatrimestre;
  final String? letra;

  const Lista({
    required this.id,
    required this.nombre,
    this.carrera,
    this.cuatrimestre,
    this.letra,
  });

  factory Lista.fromMap(Map<String, dynamic> m) => Lista(
        id: m['id'] as String,
        nombre: m['nombre'] as String,
        carrera: m['carrera'] as String?,
        cuatrimestre: m['cuatrimestre'] as int?,
        letra: m['letra'] as String?,
      );

  // Necesario para que el combobox compare grupos por id y no por instancia
  // (al recargar la lista, los objetos son nuevos).
  @override
  bool operator ==(Object other) => other is Lista && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class Alumno {
  final String id;
  final String nombre;
  final String? matricula;

  const Alumno({required this.id, required this.nombre, this.matricula});

  factory Alumno.fromMap(Map<String, dynamic> m) => Alumno(
        id: m['id'] as String,
        nombre: m['nombre'] as String,
        matricula: m['matricula'] as String?,
      );
}

class Maestro {
  final String id;
  final String usuario;
  final String nombre;

  const Maestro({
    required this.id,
    required this.usuario,
    required this.nombre,
  });

  factory Maestro.fromMap(Map<String, dynamic> m) => Maestro(
        id: m['id'] as String,
        usuario: m['usuario'] as String,
        nombre: m['nombre'] as String,
      );

  @override
  bool operator ==(Object other) => other is Maestro && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Quita la hora de una fecha para poder comparar solo el día.
DateTime soloFecha(DateTime d) => DateTime(d.year, d.month, d.day);

/// Formato dd/MM/yy (igual que el diseño: 12/12/12).
String formatoFecha(DateTime d) {
  final dd = d.day.toString().padLeft(2, '0');
  final mm = d.month.toString().padLeft(2, '0');
  final yy = (d.year % 100).toString().padLeft(2, '0');
  return '$dd/$mm/$yy';
}
