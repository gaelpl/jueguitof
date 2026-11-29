import 'package:flutter/material.dart';

class Movimiento {
  static const Duration rapida = Duration(milliseconds: 180);
  static const Duration media = Duration(milliseconds: 260);
  static const Duration entrada = Duration(milliseconds: 300);

  static const Curve suave = Curves.easeOutCubic;
  static const Curve salida = Curves.easeInCubic;
}
