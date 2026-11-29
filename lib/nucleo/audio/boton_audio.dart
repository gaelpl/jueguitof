import 'dart:async';

import 'package:flutter/material.dart';

import 'efecto_audio.dart';
import 'servicio_audio.dart';

class BotonAudio extends StatelessWidget {
  BotonAudio({super.key, this.color, EfectosAudio? efectos})
    : efectos = efectos ?? ServicioAudio.instancia;

  final Color? color;
  final EfectosAudio efectos;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: efectos.mutadoNotifier,
      builder: (context, mutado, _) {
        return IconButton(
          key: const Key('boton-audio'),
          tooltip: mutado ? 'Activar sonido' : 'Silenciar',
          color: color,
          onPressed: () {
            efectos.desbloquear();
            final bool estabaMutado = efectos.mutado;
            unawaited(efectos.alternarMutado());
            if (estabaMutado) {
              efectos.reproducir(EfectoAudio.listoOn);
            }
          },
          icon: Icon(mutado ? Icons.volume_off : Icons.volume_up),
        );
      },
    );
  }
}
