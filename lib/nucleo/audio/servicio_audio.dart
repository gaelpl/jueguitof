import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'efecto_audio.dart';

abstract class EfectosAudio {
  bool get mutado;

  ValueListenable<bool> get mutadoNotifier;

  Future<void> inicializar();

  void desbloquear();

  void reproducir(EfectoAudio efecto);

  Future<void> alternarMutado();
}

class ServicioAudioNulo implements EfectosAudio {
  ServicioAudioNulo({bool mutado = false})
    : _mutado = mutado,
      _notificador = ValueNotifier<bool>(mutado);

  final ValueNotifier<bool> _notificador;
  bool _mutado;

  @override
  bool get mutado => _mutado;

  @override
  ValueListenable<bool> get mutadoNotifier => _notificador;

  @override
  Future<void> inicializar() async {}

  @override
  void desbloquear() {}

  @override
  void reproducir(EfectoAudio efecto) {}

  @override
  Future<void> alternarMutado() async {
    _mutado = !_mutado;
    _notificador.value = _mutado;
  }
}

class ServicioAudio implements EfectosAudio {
  ServicioAudio._interno();

  static final ServicioAudio instancia = ServicioAudio._interno();

  static const String claveMutado = 'audio_mutado';
  static const double _volumen = 0.42;

  final Map<EfectoAudio, AudioPlayer> _reproductores = {};
  final ValueNotifier<bool> _mutado = ValueNotifier<bool>(false);

  bool _inicializado = false;
  bool _desbloqueado = false;
  Future<void>? _inicializando;

  @override
  bool get mutado => _mutado.value;

  @override
  ValueListenable<bool> get mutadoNotifier => _mutado;

  @override
  Future<void> inicializar() {
    final Future<void>? enCurso = _inicializando;
    if (enCurso != null) return enCurso;

    final Future<void> futuro = _inicializarInterno();
    _inicializando = futuro;
    return futuro;
  }

  Future<void> _inicializarInterno() async {
    try {
      final SharedPreferences preferencias =
          await SharedPreferences.getInstance();
      _mutado.value = preferencias.getBool(claveMutado) ?? false;
    } catch (_) {
      _mutado.value = false;
    }

    if (_inicializado) return;

    for (final EfectoAudio efecto in EfectoAudio.values) {
      final AudioPlayer reproductor = AudioPlayer();
      _reproductores[efecto] = reproductor;
      try {
        await reproductor.setSource(AssetSource(efecto.ruta));
        await reproductor.setVolume(_volumenPara(efecto));
      } catch (_) {
        continue;
      }
    }

    _inicializado = true;
  }

  @override
  void desbloquear() {
    if (_desbloqueado) return;
    _desbloqueado = true;
    if (_inicializado) _reproducirInterno(EfectoAudio.silencio);
  }

  @override
  void reproducir(EfectoAudio efecto) {
    if (!_inicializado || !_desbloqueado || mutado) return;
    _reproducirInterno(efecto);
  }

  void _reproducirInterno(EfectoAudio efecto) {
    final AudioPlayer? reproductor = _reproductores[efecto];
    if (reproductor == null) return;

    unawaited(reproductor.seek(Duration.zero).catchError((_) {}));
    unawaited(reproductor.resume().catchError((_) {}));
  }

  @override
  Future<void> alternarMutado() async {
    _mutado.value = !_mutado.value;

    for (final MapEntry<EfectoAudio, AudioPlayer> entrada
        in _reproductores.entries) {
      unawaited(
        entrada.value.setVolume(_volumenPara(entrada.key)).catchError((_) {}),
      );
      if (mutado) {
        unawaited(entrada.value.stop().catchError((_) {}));
      }
    }

    try {
      final SharedPreferences preferencias =
          await SharedPreferences.getInstance();
      await preferencias.setBool(claveMutado, _mutado.value);
    } catch (_) {
      return;
    }
  }

  double _volumenPara(EfectoAudio efecto) {
    if (mutado || efecto == EfectoAudio.silencio) return 0;
    return _volumen;
  }
}
