// lib/pantalla_cuatrimestres.dart
//
// Segunda pantalla: un botón por cada cuatrimestre que tenga grupos en la
// carrera elegida. Los botones se generan con los datos (columna
// `cuatrimestre` de la tabla `grupos`).

import 'package:flutter/material.dart';

import 'modelos.dart';
import 'pantalla_grupos_cuatrimestre.dart';
import 'repositorio.dart';
import 'widgets_navegacion.dart';

class PantallaCuatrimestres extends StatefulWidget {
  final RepositorioAsistencia repositorio;
  final String carrera;

  const PantallaCuatrimestres({
    super.key,
    required this.repositorio,
    required this.carrera,
  });

  @override
  State<PantallaCuatrimestres> createState() => _PantallaCuatrimestresState();
}

class _PantallaCuatrimestresState extends State<PantallaCuatrimestres> {
  List<Lista> _grupos = [];
  bool _cargando = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final grupos =
          await widget.repositorio.obtenerGruposPorCarrera(widget.carrera);
      if (!mounted) return;
      setState(() {
        _grupos = grupos;
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = 'No se pudieron cargar los cuatrimestres.';
      });
    }
  }

  void _abrir(int cuatrimestre) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaGruposCuatrimestre(
          repositorio: widget.repositorio,
          cuatrimestre: cuatrimestre,
          grupos: _grupos.where((g) => g.cuatrimestre == cuatrimestre).toList(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return MarcoNavegacion(
      titulo: 'Cuatrimestre',
      onRegresar: () => Navigator.of(context).maybePop(),
      child: _contenido(),
    );
  }

  Widget _contenido() {
    if (_cargando) return const Center(child: CircularProgressIndicator());

    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 8),
            TextButton(onPressed: _cargar, child: const Text('Reintentar')),
          ],
        ),
      );
    }

    final numeros = {for (final g in _grupos) g.cuatrimestre!}.toList()..sort();
    if (numeros.isEmpty) {
      return const Center(child: Text('No hay grupos registrados.'));
    }

    return ListView(
      padding: const EdgeInsets.fromLTRB(40, 32, 40, 24),
      children: [
        for (final n in numeros)
          BotonAzul(texto: nombreCuatrimestre(n), onPressed: () => _abrir(n)),
      ],
    );
  }
}
