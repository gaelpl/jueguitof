import 'package:flutter/foundation.dart';

import 'package:jueguitof/nucleo/audio/efecto_audio.dart';
import 'package:jueguitof/nucleo/audio/servicio_audio.dart';

class EfectosEspia implements EfectosAudio {
  final List<EfectoAudio> reproducidos = <EfectoAudio>[];
  final ValueNotifier<bool> _mutado = ValueNotifier<bool>(false);

  int desbloqueos = 0;
  int inicializaciones = 0;

  @override
  bool get mutado => _mutado.value;

  @override
  ValueListenable<bool> get mutadoNotifier => _mutado;

  @override
  Future<void> inicializar() async {
    inicializaciones++;
  }

  @override
  void desbloquear() {
    desbloqueos++;
  }

  @override
  void reproducir(EfectoAudio efecto) {
    if (mutado) return;
    reproducidos.add(efecto);
  }

  @override
  Future<void> alternarMutado() async {
    _mutado.value = !_mutado.value;
  }
}
