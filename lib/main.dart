import 'package:flutter/material.dart';

import 'aplicacion/aplicacion.dart';
import 'nucleo/audio/servicio_audio.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await ServicioAudio.instancia.inicializar();
  runApp(const BrilliantApp());
}
