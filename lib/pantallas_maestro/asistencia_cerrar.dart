import 'package:flutter/material.dart';
import '../funcionalidad_maestro.dart';
import '../widgets_maestro/boton_maestro.dart';
import '../widgets_maestro/encabezado_maestro.dart';
import '../widgets_maestro/estilos_maestro.dart';
import '../widgets_maestro/pagina_maestro.dart';
import '../widgets_maestro/tabla_asistencia.dart';
import 'asistencia_abrir.dart';

class PantallaAsistenciaCerrar extends StatefulWidget {

  const PantallaAsistenciaCerrar({super.key});

  @override
  State<PantallaAsistenciaCerrar> createState() =>
      _PantallaAsistenciaCerrarState();
}

class _PantallaAsistenciaCerrarState extends State<PantallaAsistenciaCerrar> {

  late List<List<bool>> asistencia;

  @override
  void initState() {
    super.initState();

    asistencia = cargarAsistenciaMaestro();
  }

  void alternarCasilla(int fila, int columna) {

    setState(() {
      asistencia[fila][columna] = !asistencia[fila][columna];
    });
  }

  Future<void> cerrarAsistencia() async {

    guardarAsistenciaMaestro(asistencia);

    await showDialog<void>(
      context: context,

      builder: (contextoDialogo) {

        return AlertDialog(
          content: const Text('Asistencia guardada'),

          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(contextoDialogo).pop();
              },
              child: const Text('Aceptar'),
            ),
          ],
        );
      },
    );

    if (!mounted) return;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => const PantallaAsistenciaAbrir(),
      ),
    );
  }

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
                texto: 'cerrar asistencia',
                fondo: EstilosMaestro.naranja,
                onPressed: cerrarAsistencia,
              ),

              const SizedBox(height: 20),

              TablaAsistencia(
                asistencia: asistencia,
                alTocarCasilla: alternarCasilla,
              ),
            ],
          ),
        ),
      ],
    );
  }
}
