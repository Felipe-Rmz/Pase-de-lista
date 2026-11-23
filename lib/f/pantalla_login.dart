import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'servicio_auth.dart';
import 'widgets.dart';
import 'materias.dart';

class PantallaLogin extends StatefulWidget {
  final void Function(String rol)? onSesionIniciada;

  const PantallaLogin({super.key, this.onSesionIniciada});

  @override
  State<PantallaLogin> createState() => _PantallaLoginState();
}

class _PantallaLoginState extends State<PantallaLogin> {
  final _formKey = GlobalKey<FormState>();
  final _idCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _auth = ServicioAuth();

  bool _entrando = false;
  String? _error;

  bool get _esAlumno => ServicioAuth.esMatricula(_idCtrl.text);

  @override
  void initState() {
    super.initState();
    // Reconstruir para mostrar/ocultar la contraseña según lo escrito.
    _idCtrl.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _idCtrl.dispose();
    _passCtrl.dispose();
    super.dispose();
  }

  Future<void> _entrar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _entrando = true;
      _error = null;
    });
    try {
      final rol = await _auth.iniciarSesion(
        identificador: _idCtrl.text,
        contrasena: _passCtrl.text,
      );
      if (!mounted) return;
      if (widget.onSesionIniciada != null) {
        widget.onSesionIniciada!(rol);
      } else if (rol == 'alumno') {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (_) => PantallaMaterias()),
        );
      } else {
        // root / maestro -> pantalla de pase de lista del equipo
        ScaffoldMessenger.of(context)
            .showSnackBar(SnackBar(content: Text('Sesión iniciada: $rol')));
      }
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = 'Error: ${e.message}');
    } catch (e, st) {
      debugPrint('Error login: $e\n$st');
      if (!mounted) return;
      setState(() => _error = 'Error: $e');
    } finally {
      if (mounted) setState(() => _entrando = false);
    }
  }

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
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: LogoPlaceholder(
                  ancho: 56,
                  alto: 90,
                  etiqueta: 'Logo\nprincipal',
                  asset: RutasLogos.principal,
                ),
              ),
            ),
            Container(
              width: double.infinity,
              color: AppColores.barraTitulo,
              padding: const EdgeInsets.symmetric(vertical: 8),
              alignment: Alignment.center,
              child: const Text('Iniciar sesión',
                  style: TextStyle(fontSize: 20)),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(40, 40, 40, 24),
                child: Column(
                  children: [
                    Container(
                      color: AppColores.panel,
                      padding: const EdgeInsets.all(24),
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            TextFormField(
                              controller: _idCtrl,
                              autocorrect: false,
                              textInputAction: _esAlumno
                                  ? TextInputAction.done
                                  : TextInputAction.next,
                              onFieldSubmitted: (_) {
                                if (_esAlumno) _entrar();
                              },
                              style: const TextStyle(color: Colors.white),
                              cursorColor: Colors.white,
                              decoration: _decoracion('Usuario o matrícula:'),
                              validator: (v) =>
                                  (v == null || v.trim().isEmpty)
                                      ? 'Escribe tu usuario o matrícula'
                                      : null,
                            ),
                            if (_idCtrl.text.trim().isNotEmpty &&
                                !_esAlumno) ...[
                              const SizedBox(height: 20),
                              TextFormField(
                                controller: _passCtrl,
                                obscureText: true,
                                textInputAction: TextInputAction.done,
                                onFieldSubmitted: (_) => _entrar(),
                                style: const TextStyle(color: Colors.white),
                                cursorColor: Colors.white,
                                decoration: _decoracion('Contraseña:'),
                                validator: (v) => (v == null || v.isEmpty)
                                    ? 'Escribe tu contraseña'
                                    : null,
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    if (_error != null) ...[
                      const SizedBox(height: 16),
                      Text(
                        _error!,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: Color(0xFFB00020)),
                      ),
                    ],
                    const SizedBox(height: 40),
                    ElevatedButton(
                      onPressed: _entrando ? null : _entrar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColores.verdeClaro,
                        foregroundColor: Colors.black,
                        shape: const RoundedRectangleBorder(
                            borderRadius: BorderRadius.zero),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 36, vertical: 16),
                        textStyle: const TextStyle(fontSize: 20),
                      ),
                      child: _entrando
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child:
                                  CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Text('Entrar'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}