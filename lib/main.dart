
import 'package:flutter/material.dart';
import 'materias.dart';

void main() {
  runApp(MiAplicacion());
}

class MiAplicacion extends StatelessWidget {

  MiAplicacion({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Pase de Lista',

      theme: ThemeData(
        scaffoldBackgroundColor: Colors.white,
      ),

      home: PantallaMaterias(),
    );
  }
}

