// lib/pantalla_carreras.dart
//
// Primera pantalla del root: elegir carrera.
// MVP: solo TID funciona. Al abrir (y al tocar IDIA o ITI) sale un aviso.

import 'package:flutter/material.dart';

import 'pantalla_cuatrimestres.dart';
import 'repositorio.dart';
import 'widgets_navegacion.dart';

class PantallaCarreras extends StatefulWidget {
  final RepositorioAsistencia repositorio;

  /// Pendiente: cerrar sesión y volver al login (ver el ejemplo de main.dart).
  final VoidCallback? onSalir;

  const PantallaCarreras({super.key, required this.repositorio, this.onSalir});

  @override
  State<PantallaCarreras> createState() => _PantallaCarrerasState();
}

class _PantallaCarrerasState extends State<PantallaCarreras> {
  static const String _textoMvp =
      'Producto mínimo viable: solo TID con asistencias de prueba';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _mostrarAvisoMvp());
  }

  void _mostrarAvisoMvp() {
    if (!mounted) return;
    showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Aviso'),
        content: const Text(_textoMvp),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  void _abrirTid() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaCuatrimestres(
          repositorio: widget.repositorio,
          carrera: 'TID',
        ),
      ),
    );
  }

  void _salir() {
    if (widget.onSalir != null) return widget.onSalir!();
    // TODO: cerrar sesión (ServicioAuth().cerrarSesion()) e ir al login.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Pendiente: cerrar sesión e ir al login')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MarcoNavegacion(
      titulo: 'Carreras',
      onSalir: _salir,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(40, 32, 40, 24),
        child: Column(
          children: [
            BotonAzul(texto: 'TID', onPressed: _abrirTid),
            BotonAzul(texto: 'IDIA', onPressed: _mostrarAvisoMvp),
            BotonAzul(texto: 'ITI', onPressed: _mostrarAvisoMvp),
          ],
        ),
      ),
    );
  }
}
