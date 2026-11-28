// lib/widgets_navegacion.dart
//
// Piezas compartidas por las pantallas de navegación del root:
// Carreras > Cuatrimestre > Grupos.

import 'package:flutter/material.dart';

import 'widgets.dart';

/// Azul de los botones de navegación (según el diseño).
const Color kAzulNavegacion = Color(0xFF05C3F5);

/// 1 -> "Primer Cuatrimestre", 4 -> "Cuarto Cuatrimestre", etc.
String nombreCuatrimestre(int n) {
  const ordinales = [
    'Primer',
    'Segundo',
    'Tercer',
    'Cuarto',
    'Quinto',
    'Sexto',
    'Séptimo',
    'Octavo',
    'Noveno',
    'Décimo',
    'Undécimo',
  ];
  if (n >= 1 && n <= ordinales.length) {
    return '${ordinales[n - 1]} Cuatrimestre';
  }
  return 'Cuatrimestre $n';
}

/// Logo principal a la izquierda y 3 logos de carrera en triángulo al centro
/// (ITI arriba, TID y IDIA abajo). Salir solo aparece si se pasa [onSalir].
class EncabezadoLogos extends StatelessWidget {
  final VoidCallback? onSalir;

  const EncabezadoLogos({super.key, this.onSalir});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 130,
      child: Stack(
        children: [
          const Positioned(
            left: 0,
            top: 0,
            child: LogoPlaceholder(
              ancho: 64,
              alto: 110,
              etiqueta: 'Logo\nprincipal',
              asset: RutasLogos.principal,
            ),
          ),
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: const [
                LogoPlaceholder(
                  ancho: 56,
                  alto: 56,
                  etiqueta: 'ITI',
                  asset: RutasLogos.carrera1,
                ),
                SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LogoPlaceholder(
                      ancho: 56,
                      alto: 56,
                      etiqueta: 'TID',
                      asset: RutasLogos.carrera2,
                    ),
                    SizedBox(width: 8),
                    LogoPlaceholder(
                      ancho: 56,
                      alto: 56,
                      etiqueta: 'IDIA',
                      asset: RutasLogos.carrera3,
                    ),
                  ],
                ),
              ],
            ),
          ),
          if (onSalir != null)
            Positioned(
              right: 0,
              top: 0,
              child: BotonRojo(texto: 'Salir', onPressed: onSalir!),
            ),
        ],
      ),
    );
  }
}

/// Barra verde con el título de la pantalla.
class BarraTitulo extends StatelessWidget {
  final String texto;
  const BarraTitulo({super.key, required this.texto});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: AppColores.barraTitulo,
      padding: const EdgeInsets.symmetric(vertical: 6),
      alignment: Alignment.center,
      child: Text(texto, style: const TextStyle(fontSize: 16)),
    );
  }
}

/// Botón azul de ancho completo. [subtitulo] es una segunda línea opcional.
class BotonAzul extends StatelessWidget {
  final String texto;
  final String? subtitulo;
  final VoidCallback onPressed;

  const BotonAzul({
    super.key,
    required this.texto,
    required this.onPressed,
    this.subtitulo,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: SizedBox(
        width: double.infinity,
        child: ElevatedButton(
          onPressed: onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: kAzulNavegacion,
            foregroundColor: Colors.black,
            shape:
                const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
            padding: const EdgeInsets.symmetric(vertical: 16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(texto, style: const TextStyle(fontSize: 16)),
              if (subtitulo != null)
                Text(subtitulo!, style: const TextStyle(fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

/// Estructura común: logos, barra de título, contenido y botón Regresar.
class MarcoNavegacion extends StatelessWidget {
  final String titulo;
  final Widget child;
  final VoidCallback? onSalir;
  final VoidCallback? onRegresar;

  const MarcoNavegacion({
    super.key,
    required this.titulo,
    required this.child,
    this.onSalir,
    this.onRegresar,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: EncabezadoLogos(onSalir: onSalir),
            ),
            BarraTitulo(texto: titulo),
            Expanded(child: child),
            if (onRegresar != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                child: Align(
                  alignment: Alignment.centerLeft,
                  child: BotonRojo(texto: 'Regresar', onPressed: onRegresar!),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
