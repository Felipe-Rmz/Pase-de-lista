import 'package:flutter/material.dart';
import 'funcionalidad_alumno.dart';
import 'asistencias.dart';
import 'servicio_auth.dart';
import 'pantalla_login.dart';

class PantallaMaterias extends StatefulWidget {
  PantallaMaterias({super.key});

  @override
  State<PantallaMaterias> createState() => _PantallaMateriasState();
}

class _PantallaMateriasState extends State<PantallaMaterias> {
  late Future<List<Materia>> _futuro = cargarMaterias();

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
                      onPressed: () async {
                        await ServicioAuth().cerrarSesion();
                        if (!context.mounted) return;
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const PantallaLogin()),
                          (route) => false,
                        );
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
              child: FutureBuilder<List<Materia>>(
                future: _futuro,
                builder: (context, snap) {
                  if (snap.connectionState != ConnectionState.done) {
                    return const Center(child: CircularProgressIndicator());
                  }
                  if (snap.hasError) {
                    return Center(child: Text('Error: ${snap.error}'));
                  }
                  final materias = snap.data ?? [];
                  if (materias.isEmpty) {
                    return const Center(
                        child: Text('No tienes grupo asignado'));
                  }
                  return ListView.builder(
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
                                        ).then((_) => setState(
                                            () => _futuro = cargarMaterias()));
                                      }
                                    : null,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: materia.abierta
                                      ? Color(0xFF009F59)
                                      : Color(0xFFEF2020),
                                  disabledBackgroundColor: Color(0xFFEF2020),
                                  foregroundColor: Colors.white,
                                  disabledForegroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.zero,
                                  ),
                                ),
                                child: Text(
                                  materia.abierta ? 'Abierta' : 'Cerrada',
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