

import 'package:flutter/material.dart';
import 'funcionalidad_alumno.dart';
import 'asistencias.dart';

class PantallaMaterias extends StatelessWidget {

  PantallaMaterias({super.key});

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
                      onPressed: () {},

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

            // TITULO MATERIAS

            Container(
              width: double.infinity,
              padding: EdgeInsets.all(8),
              color: Colors.lime,

              child: Text(
                'Materias',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.black,
                ),
              ),
            ),

            SizedBox(height: 18),

            // LISTA DE MATERIAS

            Expanded(
              child: ListView.builder(

                itemCount: materias.length,

                itemBuilder: (context, index) {

                  final materia = materias[index];

                  return Padding(
                    padding: EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 6,
                    ),

                    child: Row(
                      children: [

                        // NOMBRE DE MATERIA

                        Expanded(
                          child: Container(
                            padding: EdgeInsets.all(10),
                            color: Color(0xFF00B8E6),

                            child: Text(
                              materia.nombre,
                              textAlign: TextAlign.center,

                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.black,
                              ),
                            ),
                          ),
                        ),

                        SizedBox(width: 14),

                        // BOTON DE ESTADO

                        Expanded(
                          child: ElevatedButton(

                            onPressed: materia.abierta
                                ? () {

                                    Navigator.push(
                                      context,

                                      MaterialPageRoute(
                                        builder: (context) =>
                                            PantallaAsistencia(
                                              materia: materia,
                                            ),
                                      ),
                                    );

                                  }
                                : null,

                            style: ElevatedButton.styleFrom(

                              backgroundColor: materia.abierta
                                  ? Color(0xFF009F59)
                                  : Color(0xFFEF2020),

                              disabledBackgroundColor:
                                  Color(0xFFEF2020),

                              foregroundColor: Colors.white,
                              disabledForegroundColor: Colors.white,
                              elevation: 0,

                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.zero,
                              ),
                            ),

                            child: Text(
                              materia.abierta
                                  ? 'Abierta'
                                  : 'Cerrada',

                              style: TextStyle(
                                fontSize: 12,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
