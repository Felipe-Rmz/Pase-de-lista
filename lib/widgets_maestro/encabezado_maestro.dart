import 'package:flutter/material.dart';
import 'boton_maestro.dart';
import 'estilos_maestro.dart';

class EncabezadoMaestro extends StatelessWidget {

  const EncabezadoMaestro({super.key});

  @override
  Widget build(BuildContext context) {

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        EstilosMaestro.margenPagina,
        EstilosMaestro.margenPagina,
        EstilosMaestro.margenPagina,
        0,
      ),

      child: Column(
        children: [

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [

              Padding(
                padding: const EdgeInsets.all(5),
                child: Image.asset(
                  'assets/maestro/logo_upgp.png',
                  height: 100,
                ),
              ),

              BotonMaestro(
                texto: 'Salir',
                fondo: EstilosMaestro.rojo,
                colorTexto: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                onPressed: () {
                  Navigator.of(context).popUntil((ruta) => ruta.isFirst);
                },
              ),
            ],
          ),

          Padding(
            padding: const EdgeInsets.all(5),
            child: Image.asset(
              'assets/maestro/logo_iti.png',
              height: 50,
            ),
          ),

          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 4,
            children: [

              Padding(
                padding: const EdgeInsets.all(5),
                child: Image.asset(
                  'assets/maestro/logo_tid.png',
                  height: 50,
                ),
              ),

              Padding(
                padding: const EdgeInsets.all(5),
                child: Image.asset(
                  'assets/maestro/logo_idia.png',
                  height: 50,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
