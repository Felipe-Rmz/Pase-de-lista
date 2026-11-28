import 'package:flutter/material.dart';
import '../f/modelos.dart';
import '../funcionalidad_maestro.dart';
import '../widgets_maestro/boton_maestro.dart';
import '../widgets_maestro/encabezado_maestro.dart';
import '../widgets_maestro/estilos_maestro.dart';
import '../widgets_maestro/pagina_maestro.dart';
import '../widgets_maestro/tabla_asistencia.dart';
import 'asistencia_abrir.dart';

class PantallaAsistenciaCerrar extends StatefulWidget {
  final Lista? grupo;
  final bool conRegresar;

  const PantallaAsistenciaCerrar({
    super.key,
    this.grupo,
    this.conRegresar = true,
  });

  @override
  State<PantallaAsistenciaCerrar> createState() =>
      _PantallaAsistenciaCerrarState();
}

class _PantallaAsistenciaCerrarState extends State<PantallaAsistenciaCerrar> {
  AsistenciaGrupo? _original;
  List<List<bool>> _editada = [];
  bool _cargando = true;
  bool _guardando = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _cargar();
  }

  Future<void> _cargar() async {
    final grupo = widget.grupo;
    if (grupo == null) {
      setState(() {
        _cargando = false;
        _error = 'No hay grupo seleccionado.';
      });
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final datos = await cargarAsistenciaGrupo(grupo.id);
      if (!mounted) return;
      setState(() {
        _original = datos;
        _editada = [for (final f in datos.matriz) List<bool>.of(f)];
        _cargando = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = 'No se pudo cargar la asistencia.';
      });
    }
  }

  void _alternar(int fila, int columna) {
    setState(() => _editada[fila][columna] = !_editada[fila][columna]);
  }

  Future<void> _cerrar() async {
    final original = _original;
    final grupo = widget.grupo;
    if (_cargando || _error != null || original == null || grupo == null) {
      return;
    }
    if (_guardando) return;

    setState(() => _guardando = true);
    try {
      await guardarCambiosAsistencia(
        grupoId: grupo.id,
        original: original,
        editada: _editada,
      );
    } catch (e) {
      if (!mounted) return;
      setState(() => _guardando = false);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('No se pudo guardar: $e')),
      );
      return;
    }
    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: const Text('Asistencia guardada'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: const Text('Aceptar'),
          ),
        ],
      ),
    );
    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PantallaAsistenciaAbrir(
          grupo: widget.grupo,
          conRegresar: widget.conRegresar,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final datos = _original;

    return PaginaMaestro(
      conRegresar: widget.conRegresar,
      children: [
        const EncabezadoMaestro(),
        Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: EstilosMaestro.margenPagina,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BotonMaestro(
                texto: _guardando ? 'guardando...' : 'cerrar asistencia',
                fondo: EstilosMaestro.naranja,
                onPressed: _cerrar,
              ),
              const SizedBox(height: 20),
              if (_cargando)
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 40),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (_error != null)
                Column(
                  children: [
                    Text(_error!, style: const TextStyle(color: Colors.red)),
                    const SizedBox(height: 12),
                    BotonMaestro(
                      texto: 'Reintentar',
                      fondo: EstilosMaestro.azulGrupo,
                      onPressed: _cargar,
                    ),
                  ],
                )
              else if (datos == null || datos.alumnos.isEmpty)
                const Text('Este grupo no tiene alumnos.')
              else
                TablaAsistencia(
                  nombres: [for (final a in datos.alumnos) a.nombre],
                  fechas: datos.fechas,
                  asistencia: _editada,
                  alTocarCasilla: _alternar,
                ),
            ],
          ),
        ),
      ],
    );
  }
}