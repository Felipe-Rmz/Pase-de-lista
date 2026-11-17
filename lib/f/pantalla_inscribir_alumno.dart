// lib/pantalla_inscribir_alumno.dart
//
// Pantalla para inscribir un alumno en un grupo.
// Campos: nombre, matrícula (solo números) y grupo (combobox). Todos
// obligatorios. Al agregar: muestra un aviso y vacía nombre y matrícula
// (el grupo se mantiene para inscribir varios seguidos).

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'modelos.dart';
import 'repositorio.dart';
import 'widgets.dart';

class PantallaInscribirAlumno extends StatefulWidget {
  final RepositorioAsistencia repositorio;

  /// Pendientes: cuando existan login y la pantalla anterior,
  /// pásalas desde afuera o navega directamente aquí.
  final VoidCallback? onSalir;
  final VoidCallback? onRegresar;

  const PantallaInscribirAlumno({
    super.key,
    required this.repositorio,
    this.onSalir,
    this.onRegresar,
  });

  @override
  State<PantallaInscribirAlumno> createState() =>
      _PantallaInscribirAlumnoState();
}

class _PantallaInscribirAlumnoState extends State<PantallaInscribirAlumno> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _matriculaCtrl = TextEditingController();

  List<Lista> _grupos = [];
  Lista? _grupo;
  bool _cargandoGrupos = true;
  bool _guardando = false;
  String? _errorGrupos;

  @override
  void initState() {
    super.initState();
    _cargarGrupos();
  }

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _matriculaCtrl.dispose();
    super.dispose();
  }

  Future<void> _cargarGrupos() async {
    setState(() {
      _cargandoGrupos = true;
      _errorGrupos = null;
    });
    try {
      final grupos = await widget.repositorio.obtenerListas();
      if (!mounted) return;
      setState(() {
        _grupos = grupos;
        _cargandoGrupos = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _cargandoGrupos = false;
        _errorGrupos = 'No se pudieron cargar los grupos.';
      });
    }
  }

  Future<void> _agregar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() => _guardando = true);
    try {
      await widget.repositorio.agregarAlumno(
        nombre: _nombreCtrl.text.trim(),
        matricula: _matriculaCtrl.text.trim(),
        listaId: _grupo!.id,
      );
      if (!mounted) return;
      _nombreCtrl.clear();
      _matriculaCtrl.clear();
      _aviso('Alumno agregado');
    } catch (e) {
      if (!mounted) return;
      _aviso('No se pudo agregar el alumno');
    } finally {
      if (mounted) setState(() => _guardando = false);
    }
  }

  void _salir() {
    if (widget.onSalir != null) return widget.onSalir!();
    // TODO: await Supabase.instance.client.auth.signOut();
    // TODO: Navigator.pushReplacement(... PantallaLogin ...);
    _aviso('Pendiente: cerrar sesión e ir al login');
  }

  void _regresar() {
    if (widget.onRegresar != null) return widget.onRegresar!();
    // TODO: cuando exista la pantalla anterior, esto hará el pop.
    if (Navigator.of(context).canPop()) {
      Navigator.of(context).pop();
    } else {
      _aviso('Pendiente: pantalla anterior');
    }
  }

  void _aviso(String texto) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(texto)));
  }

  // ------------------------------------------------------------------ UI

  InputDecoration _decoracion(String etiqueta) {
    return InputDecoration(
      labelText: etiqueta,
      labelStyle: const TextStyle(color: Colors.white),
      floatingLabelStyle: const TextStyle(color: Colors.white),
      filled: true,
      fillColor: AppColores.campo,
      border: InputBorder.none,
      contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 18),
      errorStyle: const TextStyle(color: Color(0xFF8B0000)),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            _encabezado(),
            _barraTitulo(),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(40, 40, 40, 24),
                child: Column(
                  children: [
                    _formulario(),
                    const SizedBox(height: 48),
                    _botonAgregar(),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
              child: Align(
                alignment: Alignment.centerLeft,
                child: BotonRojo(texto: 'Regresar', onPressed: _regresar),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _encabezado() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const LogoPlaceholder(
            ancho: 56,
            alto: 90,
            etiqueta: 'Logo\nprincipal',
            asset: RutasLogos.principal,
          ),
          const Spacer(),
          BotonRojo(texto: 'Salir', onPressed: _salir),
        ],
      ),
    );
  }

  Widget _barraTitulo() {
    return Container(
      width: double.infinity,
      color: AppColores.barraTitulo,
      padding: const EdgeInsets.symmetric(vertical: 8),
      alignment: Alignment.center,
      child: const Text('Inscribir Alumno', style: TextStyle(fontSize: 20)),
    );
  }

  Widget _formulario() {
    return Container(
      color: AppColores.panel,
      padding: const EdgeInsets.all(24),
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            TextFormField(
              controller: _nombreCtrl,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              style: const TextStyle(color: Colors.white),
              cursorColor: Colors.white,
              decoration: _decoracion('Nombre:'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Escribe el nombre'
                  : null,
            ),
            const SizedBox(height: 20),
            TextFormField(
              controller: _matriculaCtrl,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              textInputAction: TextInputAction.done,
              style: const TextStyle(color: Colors.white),
              cursorColor: Colors.white,
              decoration: _decoracion('Matricula:'),
              validator: (v) => (v == null || v.trim().isEmpty)
                  ? 'Escribe la matrícula (solo números)'
                  : null,
            ),
            const SizedBox(height: 20),
            _campoGrupo(),
          ],
        ),
      ),
    );
  }

  Widget _campoGrupo() {
    if (_cargandoGrupos) {
      return Container(
        height: 56,
        color: AppColores.campo,
        alignment: Alignment.center,
        child: const SizedBox(
          width: 22,
          height: 22,
          child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
        ),
      );
    }
    if (_errorGrupos != null) {
      return Row(
        children: [
          Expanded(child: Text(_errorGrupos!)),
          TextButton(onPressed: _cargarGrupos, child: const Text('Reintentar')),
        ],
      );
    }
    return DropdownButtonFormField<Lista>(
      value: _grupo,
      isExpanded: true,
      iconEnabledColor: Colors.white,
      decoration: _decoracion('Grupo:'),
      // Texto blanco en el campo; el menú desplegable usa el color normal.
      selectedItemBuilder: (_) => [
        for (final g in _grupos)
          Text(
            g.nombre,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Colors.white),
          ),
      ],
      items: [
        for (final g in _grupos)
          DropdownMenuItem(
            value: g,
            child: Text(g.nombre, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: (g) => setState(() => _grupo = g),
      validator: (g) => g == null ? 'Elige un grupo' : null,
    );
  }

  Widget _botonAgregar() {
    return ElevatedButton(
      onPressed: _guardando ? null : _agregar,
      style: ElevatedButton.styleFrom(
        backgroundColor: AppColores.verdeClaro,
        foregroundColor: Colors.black,
        shape: const RoundedRectangleBorder(borderRadius: BorderRadius.zero),
        padding: const EdgeInsets.symmetric(horizontal: 36, vertical: 16),
        textStyle: const TextStyle(fontSize: 20),
      ),
      child: _guardando
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : const Text('Agregar'),
    );
  }
}
