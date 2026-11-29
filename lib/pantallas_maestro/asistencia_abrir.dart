import 'package:flutter/material.dart';
import '../f/modelos.dart';
import '../funcionalidad_maestro.dart';
import '../widgets_maestro/boton_maestro.dart';
import '../widgets_maestro/encabezado_maestro.dart';
import '../widgets_maestro/estilos_maestro.dart';
import '../widgets_maestro/pagina_maestro.dart';
import '../widgets_maestro/tabla_asistencia.dart';
import 'asistencia_cerrar.dart';

class PantallaAsistenciaAbrir extends StatefulWidget {
  final Lista? grupo;
  final bool conRegresar;

  const PantallaAsistenciaAbrir({
    super.key,
    this.grupo,
    this.conRegresar = true,
  });

  @override
  State<PantallaAsistenciaAbrir> createState() =>
      _PantallaAsistenciaAbrirState();
}

class _PantallaAsistenciaAbrirState extends State<PantallaAsistenciaAbrir> {
  AsistenciaGrupo? _datos;
  bool _cargando = true;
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
        _datos = datos;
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

  @override
  Widget build(BuildContext context) {
    final datos = _datos;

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
              if (widget.grupo != null)
                Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Text(
                    widget.grupo!.nombre,
                    style: const TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                ),
              BotonMaestro(
                texto: 'abrir asistencia',
                fondo: EstilosMaestro.amarillo,
                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (_) => PantallaAsistenciaCerrar(
                        grupo: widget.grupo,
                        conRegresar: widget.conRegresar,
                      ),
                    ),
                  );
                },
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
                  asistencia: datos.matriz,
                ),
            ],
          ),
        ),
      ],
    );
  }
}