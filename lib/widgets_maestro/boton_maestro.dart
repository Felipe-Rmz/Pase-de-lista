import 'package:flutter/material.dart';

class BotonMaestro extends StatelessWidget {

  final String texto;
  final Color fondo;
  final Color colorTexto;
  final EdgeInsets padding;
  final VoidCallback onPressed;

  const BotonMaestro({
    super.key,
    required this.texto,
    required this.fondo,
    required this.onPressed,
    this.colorTexto = Colors.black,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
  });

  @override
  Widget build(BuildContext context) {

    return TextButton(
      onPressed: onPressed,

      style: TextButton.styleFrom(
        backgroundColor: fondo,
        foregroundColor: colorTexto,
        padding: padding,
        minimumSize: Size.zero,
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        shape: const RoundedRectangleBorder(),
        textStyle: const TextStyle(fontSize: 13.33),
      ),

      child: Text(texto),
    );
  }
}
