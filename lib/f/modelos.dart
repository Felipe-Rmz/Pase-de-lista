// lib/modelos.dart
//
// Modelos de datos de la app. Son simples a propósito:
// cuando conectes Supabase solo tendrás que agregar los `fromMap`.

/// Una lista de asistencia (cada maestro puede tener varias).
class Lista {
  final String id;
  final String nombre;

  const Lista({required this.id, required this.nombre});

  // Futuro Supabase:
  // factory Lista.fromMap(Map<String, dynamic> m) =>
  //     Lista(id: m['id'] as String, nombre: m['nombre'] as String);
}

class Alumno {
  final String id;
  final String nombre;
  final String? matricula;

  const Alumno({required this.id, required this.nombre, this.matricula});

  // Futuro Supabase:
  // factory Alumno.fromMap(Map<String, dynamic> m) =>
  //     Alumno(id: m['id'] as String, nombre: m['nombre'] as String);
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
