import 'package:flutter/material.dart';
import '../funcionalidad_maestro.dart';
import 'estilos_maestro.dart';

class TablaAsistencia extends StatelessWidget {

  final List<List<bool>> asistencia;
  final void Function(int fila, int columna)? alTocarCasilla;

  const TablaAsistencia({
    super.key,
    required this.asistencia,
    this.alTocarCasilla,
  });

  @override
  Widget build(BuildContext context) {

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,

      child: Container(
        color: EstilosMaestro.grisTabla,
        padding: const EdgeInsets.all(4),

        child: Table(
          defaultColumnWidth: const IntrinsicColumnWidth(),
          defaultVerticalAlignment: TableCellVerticalAlignment.middle,

          children: [

            TableRow(
              children: [
                const SizedBox.shrink(),
                for (final fecha in fechasMaestro) _celdaFecha(fecha),
              ],
            ),

            for (int fila = 0; fila < alumnosMaestro.length; fila++)
              TableRow(
                children: [
                  _celdaNombre(alumnosMaestro[fila]),
                  for (int columna = 0;
                      columna < fechasMaestro.length;
                      columna++)
                    _celdaCasilla(fila, columna),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _celdaFecha(String fecha) {

    return Padding(
      padding: const EdgeInsets.all(9),

      child: RotatedBox(
        quarterTurns: 1,

        child: Text(
          fecha,
          style: const TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: Colors.black,
          ),
        ),
      ),
    );
  }

  Widget _celdaNombre(String nombre) {

    return Padding(
      padding: const EdgeInsets.all(4),

      child: Container(
        color: EstilosMaestro.grisNombre,
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),

        child: Text(
          nombre,
          textAlign: TextAlign.center,
          style: const TextStyle(
            fontSize: 16,
            color: Colors.white,
          ),
        ),
      ),
    );
  }

  Widget _celdaCasilla(int fila, int columna) {

    final presente = asistencia[fila][columna];

    return TableCell(
      verticalAlignment: TableCellVerticalAlignment.fill,

      child: GestureDetector(
        behavior: HitTestBehavior.opaque,

        onTap: alTocarCasilla == null
            ? null
            : () => alTocarCasilla!(fila, columna),

        child: Padding(
          padding: const EdgeInsets.all(4),

          child: ColoredBox(
            color: presente
                ? EstilosMaestro.presente
                : EstilosMaestro.falta,
          ),
        ),
      ),
    );
  }
}
