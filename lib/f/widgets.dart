import 'package:flutter/material.dart';

class AppColores {
  static const Color rojo = Color(0xFFD93A25); 
  static const Color verde = Color(0xFF4C9455);
  static const Color panel = Color(0xFFD9D9D9); 
  static const Color alumno = Color(0xFF737373); 
  static const Color encabezado = Color(0xFFCCCCCC); 
  static const Color barraTitulo = Color(0xFF7FEE4B); 
  static const Color verdeClaro = Color(0xFF7EEE96); 
  static const Color campo = Color(0xFF9A9393); 
}

class RutasLogos {
  static const String? principal = 'assets/logos/upgp.png';
  static const String? carrera1 = 'assets/logos/iti.png';  
  static const String? carrera2 = 'assets/logos/tid.png';  
  static const String? carrera3 = 'assets/logos/idia.png';  
}

class LogoPlaceholder extends StatelessWidget {
  final double ancho;
  final double alto;
  final String etiqueta;
  final String? asset;

  const LogoPlaceholder({
    super.key,
    required this.ancho,
    required this.alto,
    required this.etiqueta,
    this.asset,
  });

  @override
  Widget build(BuildContext context) {
    final placeholder = Container(
      width: ancho,
      height: alto,
      decoration: BoxDecoration(
        color: Colors.grey.shade200,
        border: Border.all(color: Colors.grey.shade400),
        borderRadius: BorderRadius.circular(6),
      ),
      alignment: Alignment.center,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.image_outlined, color: Colors.grey.shade500),
          const SizedBox(height: 2),
          Text(
            etiqueta,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 9, color: Colors.grey.shade600),
          ),
        ],
      ),
    );

    if (asset == null) return placeholder;
    return Image.asset(
      asset!,
      width: ancho,
      height: alto,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => placeholder,
    );
  }
}

/// Botón rojo del diseño (Salir / Regresar).
class BotonRojo extends StatelessWidget {
  final String texto;
  final VoidCallback onPressed;

  const BotonRojo({super.key, required this.texto, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColores.rojo,
        foregroundColor: Colors.white,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
      ),
      child: Text(texto),
    );
  }
}

/// Cuadro de asistencia: verde = asistió, rojo = faltó.
class CeldaAsistencia extends StatelessWidget {
  final bool presente;
  const CeldaAsistencia({super.key, required this.presente});

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: presente ? 'Asistencia' : 'Falta',
      child: Container(
        width: 28,
        height: 28,
        decoration: BoxDecoration(
          color: presente ? AppColores.verde : AppColores.rojo,
          borderRadius: BorderRadius.circular(3),
        ),
      ),
    );
  }
}
