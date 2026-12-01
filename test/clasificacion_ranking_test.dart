import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:jueguitof/caracteristicas/autenticacion/datos/servicios/servicio_autenticacion.dart';
import 'package:jueguitof/caracteristicas/ranked/datos/servicios/servicio_ranked.dart';
import 'package:jueguitof/caracteristicas/ranked/dominio/entidades/jugador_clasificacion.dart';
import 'package:jueguitof/caracteristicas/ranked/presentacion/blocs/clasificacion_bloc/clasificacion_bloc.dart';
import 'package:jueguitof/caracteristicas/ranked/presentacion/pantallas/pantalla_clasificacion.dart';

class _AutenticacionFalsa extends ServicioAutenticacion {
  final String? token;

  _AutenticacionFalsa(this.token);

  @override
  Future<String?> obtenerTokenLocal() async => token;
}

class _BlocClasificacionPrueba extends ClasificacionBloc {
  _BlocClasificacionPrueba(ClasificacionEstado estadoInicial)
    : super(
        servicioRanked: ServicioRanked(
          cliente: MockClient((_) async => http.Response('{}', 500)),
          servicioAutenticacion: _AutenticacionFalsa(null),
        ),
        actualizacionesClasificacion: const Stream<void>.empty(),
      ) {
    emit(estadoInicial);
  }
}

JugadorClasificacion _jugador({
  required int posicion,
  required int idUsuario,
  required String usuario,
  required String liga,
  required String division,
  required int rp,
}) {
  return JugadorClasificacion(
    posicion: posicion,
    idUsuario: idUsuario,
    usuario: usuario,
    liga: liga,
    division: division,
    rp: rp,
    victorias: 1,
    partidas: 2,
  );
}

Widget _envolver(ClasificacionBloc bloc) {
  return MaterialApp(
    home: BlocProvider<ClasificacionBloc>.value(
      value: bloc,
      child: const Scaffold(body: TarjetaTop5Clasificacion()),
    ),
  );
}

void main() {
  group('ServicioRanked.obtenerClasificacion', () {
    test('envía Authorization cuando existe token', () async {
      String? authorization;
      Uri? uriSolicitada;
      final cliente = MockClient((request) async {
        authorization = request.headers['authorization'];
        uriSolicitada = request.url;
        return http.Response(
          jsonEncode({
            'estado': 'exito',
            'total': 0,
            'entradas': [],
            'usuarioActual': null,
          }),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final servicio = ServicioRanked(
        cliente: cliente,
        servicioAutenticacion: _AutenticacionFalsa('token-prueba'),
      );

      await servicio.obtenerClasificacion(limite: 100);

      expect(authorization, 'Bearer token-prueba');
      expect(uriSolicitada?.path, '/clasificacion');
      expect(uriSolicitada?.queryParameters['limite'], '100');
    });

    test('no envía Authorization cuando no hay token', () async {
      String? authorization;
      final cliente = MockClient((request) async {
        authorization = request.headers['authorization'];
        return http.Response(
          jsonEncode({'estado': 'exito', 'total': 0, 'entradas': []}),
          200,
          headers: {'content-type': 'application/json'},
        );
      });

      final servicio = ServicioRanked(
        cliente: cliente,
        servicioAutenticacion: _AutenticacionFalsa(null),
      );

      await servicio.obtenerClasificacion(limite: 5);

      expect(authorization, isNull);
    });
  });

  group('TarjetaTop5Clasificacion', () {
    testWidgets('muestra Tu posición cuando el usuario está fuera del Top 5', (
      WidgetTester tester,
    ) async {
      final usuarioActual = _jugador(
        posicion: 326,
        idUsuario: 99,
        usuario: 'Yo',
        liga: 'Bronce',
        division: 'IV',
        rp: 0,
      );
      final estado = ClasificacionEstado(
        entradas: [
          for (int i = 1; i <= 6; i++)
            _jugador(
              posicion: i,
              idUsuario: i,
              usuario: 'Jugador$i',
              liga: 'Diamante',
              division: 'I',
              rp: 900 - i,
            ),
        ],
        usuarioActual: usuarioActual,
        total: 326,
      );
      final bloc = _BlocClasificacionPrueba(estado);
      addTearDown(bloc.close);

      await tester.pumpWidget(_envolver(bloc));

      expect(find.text('Top 5 Ranked'), findsOneWidget);
      expect(find.text('Tu posición'), findsOneWidget);
      expect(find.text('#326'), findsOneWidget);
      expect(find.text('Yo'), findsOneWidget);
      expect(find.text('Bronce IV'), findsOneWidget);
      expect(find.text('0 RP'), findsOneWidget);
      expect(find.text('TÚ'), findsOneWidget);
      expect(find.text('#6'), findsNothing);
    });

    testWidgets('no duplica al usuario cuando ya está en el Top 5', (
      WidgetTester tester,
    ) async {
      final usuarioActual = _jugador(
        posicion: 3,
        idUsuario: 3,
        usuario: 'YoTop',
        liga: 'Oro',
        division: 'II',
        rp: 450,
      );
      final estado = ClasificacionEstado(
        entradas: [
          _jugador(
            posicion: 1,
            idUsuario: 1,
            usuario: 'A',
            liga: 'Diamante',
            division: 'I',
            rp: 900,
          ),
          _jugador(
            posicion: 2,
            idUsuario: 2,
            usuario: 'B',
            liga: 'Platino',
            division: 'I',
            rp: 700,
          ),
          usuarioActual,
        ],
        usuarioActual: usuarioActual,
        total: 3,
      );
      final bloc = _BlocClasificacionPrueba(estado);
      addTearDown(bloc.close);

      await tester.pumpWidget(_envolver(bloc));

      expect(find.text('Tu posición'), findsNothing);
      expect(find.text('#3'), findsOneWidget);
      expect(find.text('YoTop'), findsOneWidget);
      expect(find.text('TÚ'), findsOneWidget);
    });

    testWidgets('sin usuario autenticado solo muestra el Top 5', (
      WidgetTester tester,
    ) async {
      final estado = ClasificacionEstado(
        entradas: [
          for (int i = 1; i <= 5; i++)
            _jugador(
              posicion: i,
              idUsuario: i,
              usuario: 'Jugador$i',
              liga: 'Plata',
              division: 'III',
              rp: 300 - i,
            ),
        ],
        total: 5,
      );
      final bloc = _BlocClasificacionPrueba(estado);
      addTearDown(bloc.close);

      await tester.pumpWidget(_envolver(bloc));

      expect(find.text('Tu posición'), findsNothing);
      expect(find.text('TÚ'), findsNothing);
      expect(find.text('#1'), findsOneWidget);
      expect(find.text('#5'), findsOneWidget);
    });
  });
}
