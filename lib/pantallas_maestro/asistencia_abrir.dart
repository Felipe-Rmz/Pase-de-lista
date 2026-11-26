import 'package:flutter/material.dart';
import '../funcionalidad_maestro.dart';
import '../widgets_maestro/boton_maestro.dart';
import '../widgets_maestro/encabezado_maestro.dart';
import '../widgets_maestro/estilos_maestro.dart';
import '../widgets_maestro/pagina_maestro.dart';
import '../widgets_maestro/tabla_asistencia.dart';
import 'asistencia_cerrar.dart';

class PantallaAsistenciaAbrir extends StatelessWidget {

  const PantallaAsistenciaAbrir({super.key});

  @override
  Widget build(BuildContext context) {

    return PaginaMaestro(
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
                texto: 'abrir asistencia',
                fondo: EstilosMaestro.amarillo,

                onPressed: () {
                  Navigator.of(context).pushReplacement(
                    MaterialPageRoute(
                      builder: (context) => const PantallaAsistenciaCerrar(),
                    ),
                  );
                },
              ),

              const SizedBox(height: 20),

              TablaAsistencia(
                asistencia: cargarAsistenciaMaestro(),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
