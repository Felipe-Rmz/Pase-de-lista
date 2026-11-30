// lib/pantalla_pase_lista.dart
//
// Pantalla principal: lista de alumnos (izquierda) + tabla de fechas (derecha).
// - Scroll vertical: alumnos (la lista y la tabla se mueven juntas).
// - Scroll horizontal: fechas (encabezados y cuadros se mueven juntos).
// Solo consulta datos; no modifica asistencias.

import 'package:flutter/material.dart';

import 'modelos.dart';
import 'repositorio.dart';
import 'servicio_auth.dart';
import 'widgets.dart';

class PantallaPaseLista extends StatefulWidget {
  final RepositorioAsistencia repositorio;

  /// Grupo que se selecciona al abrir la pantalla (si viene de la
  /// navegación Carreras > Cuatrimestre > Grupo). Si es null, el primero.
  final Lista? listaInicial;

  /// Si es true, tocar un cuadro alterna asistencia/inasistencia (solo root;
  /// la base de datos rechaza el cambio a los demás roles).
  final bool editable;

  /// Cuántos días hacia atrás (incluyendo hoy) se muestran como columnas.
  final int diasVisibles;

  /// Pendientes: cuando existan las pantallas de login y anterior,
  /// pásalas desde main.dart o navega directamente aquí.
  final VoidCallback? onSalir;
  final VoidCallback? onRegresar;

  const PantallaPaseLista({
    super.key,
    required this.repositorio,
    this.listaInicial,
    this.editable = false,
    this.diasVisibles = 30,
    this.onSalir,
    this.onRegresar,
  });

  @override
  State<PantallaPaseLista> createState() => _PantallaPaseListaState();
}

class _PantallaPaseListaState extends State<PantallaPaseLista> {
  // Medidas compartidas (lista y tabla DEBEN usar las mismas para alinearse).
  static const double _altoFila = 52;
  static const double _anchoColumna = 56;
  static const double _altoEncabezado = 84;

  List<Lista> _listas = [];
  Lista? _listaSeleccionada;
  List<Alumno> _alumnos = [];
  Map<String, Set<DateTime>> _presentes = {};
  late final List<DateTime> _fechas;

  bool _cargando = true;
  String? _error;

  final _vNombres = ScrollController();
  final _vTabla = ScrollController();
  final _hTabla = ScrollController();
  bool _sincronizando = false;

  // Cuadros con un cambio en curso (evita toques repetidos mientras guarda).
  final Set<String> _pendientes = {};

  @override
  void initState() {
    super.initState();
    _fechas = _generarFechas();
    _enlazar(_vNombres, _vTabla);
    _enlazar(_vTabla, _vNombres);
    _cargarListas();
  }

  @override
  void dispose() {
    _vNombres.dispose();
    _vTabla.dispose();
    _hTabla.dispose();
    super.dispose();
  }

  List<DateTime> _generarFechas() {
    final hoy = soloFecha(DateTime.now());
    return List.generate(
      widget.diasVisibles,
      (i) => hoy.subtract(Duration(days: widget.diasVisibles - 1 - i)),
    );
  }

  /// Hace que [destino] siga el scroll de [origen].
  void _enlazar(ScrollController origen, ScrollController destino) {
    origen.addListener(() {
      if (_sincronizando || !destino.hasClients) return;
      _sincronizando = true;
      final max = destino.position.maxScrollExtent;
      destino.jumpTo(origen.offset.clamp(0.0, max).toDouble());
      _sincronizando = false;
    });
  }

  Future<void> _cargarListas() async {
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final listas = await widget.repositorio.obtenerListas();
      if (!mounted) return;
      _listas = listas;
      final inicial = widget.listaInicial;
      _listaSeleccionada = listas.isEmpty
          ? null
          : listas.firstWhere(
              (l) => inicial != null && l.id == inicial.id,
              orElse: () => listas.first,
            );
      await _cargarDatos();
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = 'No se pudieron cargar las listas.';
      });
    }
  }

  Future<void> _cargarDatos() async {
    final lista = _listaSeleccionada;
    if (lista == null) {
      setState(() {
        _alumnos = [];
        _presentes = {};
        _cargando = false;
      });
      return;
    }
    setState(() {
      _cargando = true;
      _error = null;
    });
    try {
      final alumnos = await widget.repositorio.obtenerAlumnos(lista.id);
      final presentes = await widget.repositorio.obtenerAsistencias(
        listaId: lista.id,
        desde: _fechas.first,
        hasta: _fechas.last,
      );
      if (!mounted) return;
      setState(() {
        _alumnos = alumnos;
        _presentes = presentes;
        _cargando = false;
      });
      // Mostrar primero los días más recientes (extremo derecho).
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (_hTabla.hasClients) {
          _hTabla.jumpTo(_hTabla.position.maxScrollExtent);
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargando = false;
        _error = 'No se pudo cargar la asistencia.';
      });
    }
  }

  /// Cierra la sesión y vuelve a la primera pantalla (el login), que queda
  /// debajo en la navegación porque se abre con `push`.
  Future<void> _salir() async {
    if (widget.onSalir != null) return widget.onSalir!();
    try {
      await ServicioAuth().cerrarSesion();
    } catch (_) {
      // Sin Supabase (modo prueba con RepositorioMock) no hay sesión que
      // cerrar; igual se vuelve al inicio.
    }
    if (!mounted) return;
    Navigator.of(context).popUntil((r) => r.isFirst);
  }

  void _regresar() {
    if (widget.onRegresar != null) return widget.onRegresar!();
    Navigator.of(context).maybePop();
  }

  // ------------------------------------------------------------------ UI

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            children: [
              _encabezadoLogos(),
              const SizedBox(height: 12),
              Expanded(child: _contenido()),
              const SizedBox(height: 12),
              Align(
                alignment: Alignment.centerLeft,
                child: BotonRojo(texto: 'Regresar', onPressed: _regresar),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// Logo principal a la izquierda, 3 logos de carrera en triángulo al
  /// centro y el botón Salir arriba a la derecha.
  Widget _encabezadoLogos() {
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
                  etiqueta: 'Carrera 1',
                  asset: RutasLogos.carrera1,
                ),
                SizedBox(height: 6),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    LogoPlaceholder(
                      ancho: 56,
                      alto: 56,
                      etiqueta: 'Carrera 2',
                      asset: RutasLogos.carrera2,
                    ),
                    SizedBox(width: 8),
                    LogoPlaceholder(
                      ancho: 56,
                      alto: 56,
                      etiqueta: 'Carrera 3',
                      asset: RutasLogos.carrera3,
                    ),
                  ],
                ),
              ],
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: BotonRojo(texto: 'Salir', onPressed: _salir),
          ),
        ],
      ),
    );
  }

  Widget _contenido() {
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(_error!),
            const SizedBox(height: 8),
            TextButton(
              onPressed: _cargarListas,
              child: const Text('Reintentar'),
            ),
          ],
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, c) {
        final anchoIzq = (c.maxWidth * 0.4).clamp(120.0, 220.0).toDouble();
        return Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(width: anchoIzq, child: _panelAlumnos()),
            const SizedBox(width: 8),
            Expanded(child: _panelTabla()),
          ],
        );
      },
    );
  }

  /// Panel izquierdo: combobox + nombres de alumnos.
  Widget _panelAlumnos() {
    return Container(
      color: AppColores.panel,
      child: Column(
        children: [
          SizedBox(
            height: _altoEncabezado,
            child: Padding(
              padding: const EdgeInsets.all(8),
              child: Container(
                color: AppColores.encabezado,
                padding: const EdgeInsets.symmetric(horizontal: 8),
                alignment: Alignment.center,
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<Lista>(
                    isExpanded: true,
                    value: _listaSeleccionada,
                    hint: const Text('Maestro (lista)'),
                    items: [
                      for (final l in _listas)
                        DropdownMenuItem(
                          value: l,
                          child: Text(l.nombre, overflow: TextOverflow.ellipsis),
                        ),
                    ],
                    onChanged: (l) {
                      if (l == null || l == _listaSeleccionada) return;
                      _listaSeleccionada = l;
                      _cargarDatos();
                    },
                  ),
                ),
              ),
            ),
          ),
          Expanded(
            child: _cargando
                ? const Center(child: CircularProgressIndicator())
                : Scrollbar(
                    controller: _vNombres,
                    thumbVisibility: true,
                    child: ListView.builder(
                      controller: _vNombres,
                      itemExtent: _altoFila,
                      itemCount: _alumnos.length,
                      itemBuilder: (_, i) => Padding(
                        padding: const EdgeInsets.fromLTRB(8, 6, 12, 6),
                        child: Container(
                          color: AppColores.alumno,
                          alignment: Alignment.center,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Text(
                            _alumnos[i].nombre,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  /// Panel derecho: fechas (encabezado) + cuadros de asistencia.
  Widget _panelTabla() {
    if (_cargando) {
      return Container(
        color: AppColores.panel,
        child: const Center(child: CircularProgressIndicator()),
      );
    }

    return Container(
      color: AppColores.panel,
      child: Scrollbar(
        controller: _hTabla,
        thumbVisibility: true,
        child: SingleChildScrollView(
          controller: _hTabla,
          scrollDirection: Axis.horizontal,
          child: SizedBox(
            width: _fechas.length * _anchoColumna,
            child: Column(
              children: [
                _filaEncabezadoFechas(),
                Expanded(
                  child: ListView.builder(
                    controller: _vTabla,
                    itemExtent: _altoFila,
                    itemCount: _alumnos.length,
                    itemBuilder: (_, i) => _filaAsistencia(_alumnos[i]),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _filaEncabezadoFechas() {
    return SizedBox(
      height: _altoEncabezado,
      child: Row(
        children: [
          for (final f in _fechas)
            SizedBox(
              width: _anchoColumna,
              child: Center(
                child: Container(
                  width: 36,
                  height: _altoEncabezado - 16,
                  color: AppColores.encabezado,
                  alignment: Alignment.center,
                  child: RotatedBox(
                    quarterTurns: 3, // texto vertical, como en el diseño
                    child: Text(
                      formatoFecha(f),
                      style: const TextStyle(fontSize: 14),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// Alterna asistencia <-> inasistencia de un cuadro. Cambia primero en
  /// pantalla y guarda después; si falla, lo revierte y avisa.
  Future<void> _alternar(Alumno alumno, DateTime fecha) async {
    final lista = _listaSeleccionada;
    if (lista == null) return;
    final clave = '${alumno.id}|$fecha';
    if (!_pendientes.add(clave)) return;

    final presenteAhora = !(_presentes[alumno.id]?.contains(fecha) ?? false);

    void aplicar(bool presente) {
      final nuevo = {...(_presentes[alumno.id] ?? const <DateTime>{})};
      if (presente) {
        nuevo.add(fecha);
      } else {
        nuevo.remove(fecha);
      }
      _presentes = {..._presentes, alumno.id: nuevo};
    }

    setState(() => aplicar(presenteAhora));
    try {
      await widget.repositorio.establecerAsistencia(
        alumnoId: alumno.id,
        listaId: lista.id,
        fecha: fecha,
        presente: presenteAhora,
      );
    } catch (e) {
      if (!mounted) return;
      if (_listaSeleccionada?.id == lista.id) {
        setState(() => aplicar(!presenteAhora));
      }
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo guardar el cambio')),
      );
    } finally {
      _pendientes.remove(clave);
    }
  }

  Widget _filaAsistencia(Alumno alumno) {
    final dias = _presentes[alumno.id] ?? const <DateTime>{};
    return Row(
      children: [
        for (final f in _fechas)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: widget.editable ? () => _alternar(alumno, f) : null,
            child: SizedBox(
              width: _anchoColumna,
              height: _altoFila,
              child:
                  Center(child: CeldaAsistencia(presente: dias.contains(f))),
            ),
          ),
      ],
    );
  }
}
