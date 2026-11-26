import 'package:flutter/material.dart';
import '../funcionalidad_maestro.dart';
import '../widgets_maestro/boton_maestro.dart';
import '../widgets_maestro/encabezado_maestro.dart';
import '../widgets_maestro/estilos_maestro.dart';
import '../widgets_maestro/pagina_maestro.dart';
import 'asistencia_abrir.dart';

class PantallaGruposMaestro extends StatelessWidget {

  const PantallaGruposMaestro({super.key});

  @override
  Widget build(BuildContext context) {

    return PaginaMaestro(
      conRegresar: false,

      children: [

        const EncabezadoMaestro(),

        const SizedBox(height: 20),

        Container(
          color: EstilosMaestro.verdeTitulo,
          padding: const EdgeInsets.all(5),

          child: const Text(
            'Grupos asignados',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 16,
              color: Colors.black,
            ),
          ),
        ),

        const SizedBox(height: 20),

        for (final grupo in gruposMaestro)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              EstilosMaestro.margenPagina,
              0,
              EstilosMaestro.margenPagina,
              10,
            ),

            child: FractionallySizedBox(
              widthFactor: 0.7,

              child: SizedBox(
                width: double.infinity,

                child: BotonMaestro(
                  texto: grupo,
                  fondo: EstilosMaestro.azulGrupo,
                  padding: const EdgeInsets.all(8),

                  onPressed: () {
                    seleccionarGrupoMaestro(grupo);

                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (context) => const PantallaAsistenciaAbrir(),
                      ),
                    );
                  },
                ),
              ),
            ),
          ),
      ],
    );
  }
}
