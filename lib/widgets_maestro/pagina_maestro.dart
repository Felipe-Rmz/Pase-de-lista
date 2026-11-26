import 'package:flutter/material.dart';
import 'boton_maestro.dart';
import 'estilos_maestro.dart';

class PaginaMaestro extends StatelessWidget {

  final List<Widget> children;
  final bool conRegresar;

  const PaginaMaestro({
    super.key,
    required this.children,
    this.conRegresar = true,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      backgroundColor: Colors.white,

      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(
              maxWidth: EstilosMaestro.anchoMaximo,
            ),

            child: Column(
              children: [

                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: children,
                    ),
                  ),
                ),

                if (conRegresar)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      EstilosMaestro.margenPagina,
                      10,
                      EstilosMaestro.margenPagina,
                      20,
                    ),

                    child: Align(
                      alignment: Alignment.centerLeft,

                      child: BotonMaestro(
                        texto: 'Regresar',
                        fondo: EstilosMaestro.rojo,
                        colorTexto: Colors.white,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 10,
                        ),
                        onPressed: () {
                          Navigator.of(context).pop();
                        },
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
