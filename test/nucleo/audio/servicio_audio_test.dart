import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:jueguitof/caracteristicas/juego/dominio/logica/juego_logica.dart';
import 'package:jueguitof/caracteristicas/juego/presentacion/blocs/juego_turno_bloc/juego_turno_bloc.dart';
import 'package:jueguitof/caracteristicas/juego/presentacion/pantallas/pantalla_juego_turno.dart';
import 'package:jueguitof/caracteristicas/ranked/dominio/entidades/resumen_partida.dart';
import 'package:jueguitof/nucleo/audio/boton_audio.dart';
import 'package:jueguitof/nucleo/audio/efecto_audio.dart';
import 'package:jueguitof/nucleo/audio/servicio_audio.dart';

import 'efectos_espia.dart';

ResumenPartida _resumenConPuesto(int puesto) {
  return ResumenPartida(
    idPartida: 'partida-1',
    codigo: 'ABC123',
    motivoFin: 'finalizada',
    puesto: puesto,
    posicionDesde: 0,
    posicionHasta: 0,
    puntuacion: 0,
    rpAntes: 0,
    rpDelta: 0,
    rpDespues: 0,
    ligaAntes: 'Bronce',
    ligaDespues: 'Bronce',
    cambioLiga: false,
    clasificacion: const [],
  );
}

void main() {
  group('ServicioAudioNulo', () {
    test('alterna el estado y notifica el cambio', () async {
      final ServicioAudioNulo efectos = ServicioAudioNulo();
      final List<bool> estados = <bool>[];
      efectos.mutadoNotifier.addListener(() {
        estados.add(efectos.mutado);
      });

      expect(efectos.mutado, isFalse);

      await efectos.alternarMutado();
      expect(efectos.mutado, isTrue);
      expect(estados, <bool>[true]);

      await efectos.alternarMutado();
      expect(efectos.mutado, isFalse);
      expect(estados, <bool>[true, false]);

      expect(() => efectos.reproducir(EfectoAudio.region), returnsNormally);
      expect(efectos.desbloquear, returnsNormally);
    });
  });

  group('BotonAudio', () {
    testWidgets('alterna mute y reproduce al reactivar', (tester) async {
      final EfectosEspia efectos = EfectosEspia();

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(body: BotonAudio(efectos: efectos)),
        ),
      );

      final Finder boton = find.byKey(const Key('boton-audio'));
      expect(boton, findsOneWidget);
      expect(find.byIcon(Icons.volume_up), findsOneWidget);
      expect(find.byTooltip('Silenciar'), findsOneWidget);

      await tester.tap(boton);
      await tester.pumpAndSettle();

      expect(efectos.mutado, isTrue);
      expect(efectos.desbloqueos, 1);
      expect(efectos.reproducidos, isEmpty);
      expect(find.byIcon(Icons.volume_off), findsOneWidget);
      expect(find.byTooltip('Activar sonido'), findsOneWidget);

      await tester.tap(boton);
      await tester.pumpAndSettle();

      expect(efectos.mutado, isFalse);
      expect(efectos.desbloqueos, 2);
      expect(efectos.reproducidos, <EfectoAudio>[EfectoAudio.listoOn]);
      expect(find.byIcon(Icons.volume_up), findsOneWidget);
    });
  });

  group('EfectoAudio', () {
    test('expone los efectos nuevos y conserva el fallback', () {
      expect(EfectoAudio.dados.archivo, 'dados.wav');
      expect(EfectoAudio.dados.ruta, 'audio/sfx/dados.wav');
      expect(EfectoAudio.victoria.archivo, 'victoria.wav');
      expect(EfectoAudio.victoria.ruta, 'audio/sfx/victoria.wav');
      expect(EfectoAudio.derrota.archivo, 'derrota.wav');
      expect(EfectoAudio.derrota.ruta, 'audio/sfx/derrota.wav');
      expect(EfectoAudio.values, contains(EfectoAudio.fin));
    });
  });

  group('efectoResultadoPartida', () {
    test('selecciona el efecto ranked según el puesto', () {
      expect(
        efectoResultadoPartida(resumen: _resumenConPuesto(1)),
        EfectoAudio.victoria,
      );
      expect(
        efectoResultadoPartida(resumen: _resumenConPuesto(2)),
        EfectoAudio.derrota,
      );
      expect(
        efectoResultadoPartida(resumen: _resumenConPuesto(0)),
        EfectoAudio.fin,
      );
    });

    test('selecciona el efecto casual según el estado terminal', () {
      final Tablero tablero = Tablero(
        alto: 7,
        ancho: 7,
        celdas: const [],
        zonas: const [],
      );

      expect(
        efectoResultadoPartida(
          estado: JuegoGanadoPorAbandono(tablero: tablero),
        ),
        EfectoAudio.victoria,
      );
      expect(
        efectoResultadoPartida(
          estado: JuegoFinalizadoPorPuntos(
            tablero: tablero,
            idSocketGanador: 'socket-ana',
            ganadorUsuario: 'Ana',
            esGanadorLocal: true,
          ),
        ),
        EfectoAudio.victoria,
      );
      expect(
        efectoResultadoPartida(
          estado: JuegoFinalizadoPorPuntos(
            tablero: tablero,
            idSocketGanador: 'socket-ana',
            ganadorUsuario: 'Ana',
            esGanadorLocal: false,
          ),
        ),
        EfectoAudio.derrota,
      );
      expect(
        efectoResultadoPartida(estado: JuegoRendicionLocal(tablero: tablero)),
        EfectoAudio.derrota,
      );
      expect(
        efectoResultadoPartida(
          estado: JuegoCanceladoDesconexion(tablero: tablero),
        ),
        EfectoAudio.fin,
      );
    });
  });
}
