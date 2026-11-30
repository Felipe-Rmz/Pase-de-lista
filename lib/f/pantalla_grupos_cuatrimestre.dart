// lib/pantalla_grupos_cuatrimestre.dart
//
// Tercera pantalla: un botón por cada grupo del cuatrimestre elegido
// (Grupo A, Grupo B...). Debajo de la letra se muestra el nombre completo
// (ej. Matematicas4B) para distinguir grupos con la misma letra.
// Al tocar un grupo se abre el pase de lista con ese grupo seleccionado.

import 'package:flutter/material.dart';

import 'modelos.dart';
import 'pantalla_pase_lista.dart';
import 'repositorio.dart';
import 'widgets_navegacion.dart';

class PantallaGruposCuatrimestre extends StatelessWidget {
  final RepositorioAsistencia repositorio;
  final int cuatrimestre;

  /// Grupos de este cuatrimestre (ya filtrados por la pantalla anterior).
  final List<Lista> grupos;

  const PantallaGruposCuatrimestre({
    super.key,
    required this.repositorio,
    required this.cuatrimestre,
    required this.grupos,
  });

  void _abrirGrupo(BuildContext context, Lista grupo) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => PantallaPaseLista(
          repositorio: repositorio,
          listaInicial: grupo,
          editable: true, // el root puede corregir asistencias
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ordenados = [...grupos]..sort((a, b) {
        final porLetra = (a.letra ?? '').compareTo(b.letra ?? '');
        return porLetra != 0 ? porLetra : a.nombre.compareTo(b.nombre);
      });

    return MarcoNavegacion(
      titulo: 'Grupos',
      onRegresar: () => Navigator.of(context).maybePop(),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(40, 24, 40, 24),
        children: [
          Center(
            child: Text(
              nombreCuatrimestre(cuatrimestre),
              style: const TextStyle(fontSize: 14, color: Colors.black54),
            ),
          ),
          const SizedBox(height: 12),
          if (ordenados.isEmpty)
            const Center(child: Text('No hay grupos en este cuatrimestre.')),
          for (final g in ordenados)
            BotonAzul(
              texto: 'Grupo ${g.letra}',
              subtitulo: g.nombre,
              onPressed: () => _abrirGrupo(context, g),
            ),
        ],
      ),
    );
  }
}
