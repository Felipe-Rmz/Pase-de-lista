import 'package:flutter/material.dart';
import 'funcionalidad_alumno.dart';

class PantallaAsistencia extends StatefulWidget {
  final Materia materia;

  const PantallaAsistencia({
    super.key,
    required this.materia,
  });

  @override
  State<PantallaAsistencia> createState() => _PantallaAsistenciaState();
}

class _PantallaAsistenciaState extends State<PantallaAsistencia> {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // ENCABEZADO
            Container(
              height: 115,
              width: double.infinity,
              color: Colors.white,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.school,
                        size: 35,
                        color: Colors.blue,
                      ),
                      Text(
                        'UPGOP',
                        style: TextStyle(
                          fontSize: 36,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF444444),
                        ),
                      ),
                      Text(
                        'SISTEMA DE ASISTENCIA ESCOLAR',
                        style: TextStyle(
                          fontSize: 8,
                          color: Colors.blue,
                        ),
                      ),
                    ],
                  ),
                  Positioned(
                    top: 5,
                    right: 10,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.pop(context);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white,
                        minimumSize: Size(40, 28),
                        padding: EdgeInsets.all(5),
                      ),
                      child: Text(
                        'Salir',
                        style: TextStyle(fontSize: 10),
                      ),
                    ),
                  ),
                ],
              ),
            ),

            SizedBox(height: 35),

            // NOMBRE DE MATERIA
            Text(
              widget.materia.nombre,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),

            SizedBox(height: 20),

            // TABLA DE ASISTENCIA (de ejemplo por ahora)
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.all(10),
              color: Color(0xFFE2E2E2),
              child: Column(
                children: [
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          color: Color(0xFF888888),
                          padding: EdgeInsets.all(7),
                          child: Text(
                            'Nombre',
                            style: TextStyle(
                              color: Colors.white,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            fecha('12/12/26'),
                            fecha('12/13/26'),
                            fecha('12/14/26'),
                            fecha('12/15/26'),
                          ],
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 5),
                  Row(
                    children: [
                      Expanded(
                        flex: 2,
                        child: Container(
                          height: 6,
                          color: Color(0xFFBDBDBD),
                        ),
                      ),
                      Expanded(
                        flex: 3,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                          children: [
                            indicador(Colors.green),
                            indicador(Colors.green),
                            indicador(Colors.red),
                            indicador(Colors.amber),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),

            SizedBox(height: 20),

            // LEYENDA
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                leyenda(Colors.green, 'Asistencia'),
                leyenda(Colors.red, 'Falta'),
                leyenda(Colors.amber, 'Pendiente'),
              ],
            ),

            SizedBox(height: 35),

            // BOTON PRESENTE
            ElevatedButton(
              onPressed: widget.materia.asistenciaRegistrada
                  ? null
                  : () async {
                      try {
                        await marcarPresente(widget.materia);
                        if (!mounted) return;
                        setState(() {});
                      } catch (e) {
                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(content: Text('No se pudo registrar: $e')),
                        );
                      }
                    },
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.green,
                disabledBackgroundColor: Color(0xFFBDBDBD),
                foregroundColor: Colors.white,
                disabledForegroundColor: Colors.white,
                minimumSize: Size(175, 45),
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.zero,
                ),
              ),
              child: Text(
                widget.materia.asistenciaRegistrada
                    ? 'Gracias por asistir'
                    : 'Presente :)',
                style: TextStyle(
                  fontSize: 13,
                ),
              ),
            ),

            Spacer(),

            // BOTON REGRESAR
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: EdgeInsets.all(10),
                child: ElevatedButton(
                  onPressed: () {
                    Navigator.pop(context);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.zero,
                    ),
                  ),
                  child: Text('Regresar'),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// FUNCIONES VISUALES

Widget fecha(String texto) {
  return RotatedBox(
    quarterTurns: 3,
    child: Text(
      texto,
      style: TextStyle(
        fontSize: 10,
      ),
    ),
  );
}

Widget indicador(Color color) {
  return Container(
    width: 10,
    height: 10,
    color: color,
  );
}

Widget leyenda(Color color, String texto) {
  return Padding(
    padding: EdgeInsets.symmetric(vertical: 2),
    child: Row(
      children: [
        Container(
          width: 12,
          height: 12,
          color: color,
        ),
        SizedBox(width: 8),
        Text(
          texto,
          style: TextStyle(
            fontSize: 12,
          ),
        ),
      ],
    ),
  );
}