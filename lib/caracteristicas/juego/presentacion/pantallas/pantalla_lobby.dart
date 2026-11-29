import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../autenticacion/datos/servicios/servicio_autenticacion.dart';
import '../../../autenticacion/presentacion/pantallas/pantalla_login.dart';
import '../../../../nucleo/audio/boton_audio.dart';
import '../../../../nucleo/tema/movimiento.dart';
import '../../datos/mapas_oficiales.dart';
import '../../datos/servicios/servicio_socket.dart';
import '../../dominio/entidades/jugador_partida.dart';
import '../../dominio/entidades/modo_partida.dart';
import '../blocs/lobby_bloc/lobby_bloc.dart';
import 'pantalla_reglas.dart';
import 'pantalla_seleccion_inicial.dart';

const Color _azulProfundo = Color(0xFF312E81);
const Color _cian = Color(0xFF0EA5E9);
const Color _textoPrincipal = Color(0xFF0F172A);
const Color _textoSecundario = Color(0xFF64748B);
const Color _fondoCampo = Color(0xFFF1F5F9);

class PantallaLobby extends StatelessWidget {
  const PantallaLobby({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LobbyBloc(servicioSocket: ServicioSocket.instancia),
      child: const _PantallaLobbyContenido(),
    );
  }
}

class _PantallaLobbyContenido extends StatefulWidget {
  const _PantallaLobbyContenido();

  @override
  State<_PantallaLobbyContenido> createState() =>
      _PantallaLobbyContenidoState();
}

class _PantallaLobbyContenidoState extends State<_PantallaLobbyContenido> {
  final GlobalKey<FormState> _formularioKey = GlobalKey<FormState>();
  final TextEditingController _codigoControlador = TextEditingController();

  ModoPartida _modoSeleccionado = ModoPartida.casual;
  bool _navegacionRealizada = false;
  bool _redirigiendoSesion = false;

  Future<void> _manejarSesionExpirada() async {
    if (_redirigiendoSesion) return;
    _redirigiendoSesion = true;

    await ServicioSocket.instancia.desconectar();
    await ServicioAutenticacion().cerrarSesion();

    if (!mounted) return;

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const PantallaLogin()),
      (route) => false,
    );
  }

  @override
  void dispose() {
    _codigoControlador.dispose();
    super.dispose();
  }

  void _mostrarMensaje(String mensaje, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        behavior: SnackBarBehavior.floating,
        backgroundColor: esError
            ? const Color(0xFFDC2626)
            : const Color(0xFF059669),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
    );
  }

  void _irAlJuego(PartidaLista estado) {
    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (_) => PantallaSeleccionInicial(
          tablero: CreadorMapas.obtenerMapa(estado.numeroMapa),
          numeroMapa: estado.numeroMapa,
          codigoSala: estado.codigo,
          jugadores: estado.jugadores,
          puntosParaGanar: estado.puntosParaGanar,
          tuIdSocket: estado.tuIdSocket,
          anfitrion: estado.anfitrion,
          modo: estado.modo,
        ),
      ),
    );
  }

  void _unirseASala() {
    if (!_formularioKey.currentState!.validate()) return;
    final String codigo = _codigoControlador.text.trim().toUpperCase();
    context.read<LobbyBloc>().add(UnirseSalaSolicitada(codigo));
  }

  Future<void> _solicitarCrearSala() async {
    final int? numeroMapa = await showDialog<int>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Elige el mapa'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: List<Widget>.generate(4, (indice) {
              final int numero = indice + 1;
              return ListTile(
                leading: CircleAvatar(
                  backgroundColor: _azulProfundo,
                  child: Text(
                    '$numero',
                    style: const TextStyle(color: Colors.white),
                  ),
                ),
                title: Text('Mapa $numero'),
                onTap: () => Navigator.of(dialogContext).pop(numero),
              );
            }),
          ),
        );
      },
    );

    if (numeroMapa == null || !mounted) return;
    context.read<LobbyBloc>().add(
      CrearSalaSolicitada(numeroMapa: numeroMapa, modo: _modoSeleccionado),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF1E1B4B), _azulProfundo, Color(0xFF0284C7)],
          ),
        ),
        child: Stack(
          children: [
            Positioned(
              top: -90,
              right: -70,
              child: _circuloDecorativo(
                240,
                Colors.white.withValues(alpha: 0.06),
              ),
            ),
            Positioned(
              bottom: -110,
              left: -80,
              child: _circuloDecorativo(280, _cian.withValues(alpha: 0.18)),
            ),
            if (Navigator.of(context).canPop())
              Positioned(
                top: 0,
                left: 0,
                child: SafeArea(
                  child: Padding(
                    padding: const EdgeInsets.all(8),
                    child: IconButton(
                      tooltip: 'Volver',
                      onPressed: () => Navigator.of(context).maybePop(),
                      icon: const Icon(
                        Icons.arrow_back_rounded,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),
            Positioned(
              top: 0,
              right: 0,
              child: SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(8),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BotonAudio(color: Colors.white),
                      IconButton(
                        tooltip: 'Reglas del Juego',
                        onPressed: () {
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => const PantallaReglas(),
                            ),
                          );
                        },
                        icon: const Icon(
                          Icons.menu_book_rounded,
                          color: Colors.white,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 40,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 420),
                    child: BlocConsumer<LobbyBloc, LobbyEstado>(
                      listener: (context, estado) {
                        if (estado is SesionExpiradaLobby) {
                          _manejarSesionExpirada();
                        }

                        if (estado is ErrorLobby) {
                          _mostrarMensaje(estado.mensaje, esError: true);
                        }

                        if (estado is PartidaLista && !_navegacionRealizada) {
                          _navegacionRealizada = true;
                          _irAlJuego(estado);
                        }
                      },
                      builder: (context, estado) {
                        return _construirTarjeta(context, estado);
                      },
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _construirTarjeta(BuildContext context, LobbyEstado estado) {
    final bool creandoSala = estado is CreandoSala;
    final bool uniendoSala = estado is UniendoASala;
    final bool esperandoJugadores = estado is EsperandoJugadores;
    final bool ocupado = creandoSala || uniendoSala;

    return Container(
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF0F172A).withValues(alpha: 0.25),
            blurRadius: 40,
            offset: const Offset(0, 18),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Center(
            child: Container(
              width: 68,
              height: 68,
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [_azulProfundo, _cian],
                ),
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: _azulProfundo.withValues(alpha: 0.3),
                    blurRadius: 18,
                    offset: const Offset(0, 8),
                  ),
                ],
              ),
              child: const Icon(
                Icons.groups_2_rounded,
                color: Colors.white,
                size: 36,
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text(
            'BRILLIANT',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w800,
              letterSpacing: 4,
              color: _cian,
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            'Sala multijugador',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.w800,
              color: _textoPrincipal,
              letterSpacing: -0.5,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Crea una partida y comparte el código con tu rival, o únete a una sala existente.',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 14,
              color: _textoSecundario,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 26),
          if (esperandoJugadores)
            _construirEsperandoJugadores(estado)
          else
            _construirFormulario(
              ocupado: ocupado,
              creandoSala: creandoSala,
              uniendoSala: uniendoSala,
            ),
          if (estado is ErrorLobby) ...[
            const SizedBox(height: 20),
            _construirError(estado.mensaje),
          ],
        ],
      ),
    );
  }

  Widget _construirEsperandoJugadores(EsperandoJugadores estado) {
    final bool iniciando = estado is IniciandoPartida;
    final bool esAnfitrion =
        estado.tuIdSocket != null && estado.tuIdSocket == estado.anfitrion;
    final bool puedeIniciar =
        esAnfitrion &&
        estado.jugadores.length >= 2 &&
        estado.todosListos &&
        !iniciando;
    final bool tuListo = _tuListoEn(estado);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: [
                _azulProfundo.withValues(alpha: 0.08),
                _cian.withValues(alpha: 0.12),
              ],
            ),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: _cian.withValues(alpha: 0.35)),
          ),
          child: Column(
            children: [
              const Text(
                'CÓDIGO DE SALA',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2.4,
                  color: _textoSecundario,
                ),
              ),
              const SizedBox(height: 12),
              SelectableText(
                estado.codigo,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 40,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 8,
                  color: _azulProfundo,
                ),
              ),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () async {
                  await Clipboard.setData(ClipboardData(text: estado.codigo));
                  if (!mounted) return;
                  _mostrarMensaje('Código copiado al portapapeles.');
                },
                icon: const Icon(Icons.copy_rounded, size: 18),
                label: const Text('Copiar código'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Jugadores en la sala',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w800,
                color: _textoPrincipal,
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: _cian.withValues(alpha: 0.12),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                '${estado.jugadores.length}/5',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w800,
                  color: _azulProfundo,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        if (estado.jugadores.isEmpty)
          Container(
            padding: const EdgeInsets.symmetric(vertical: 18),
            alignment: Alignment.center,
            child: const Text(
              'Esperando jugadores...',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w600,
                color: _textoSecundario,
              ),
            ),
          )
        else
          ...estado.jugadores.map(
            (jugador) => _construirFilaJugador(jugador, estado),
          ),
        const SizedBox(height: 16),
        if (esAnfitrion) ...[
          _BotonPrincipal(
            cargando: iniciando,
            texto: 'Iniciar Partida',
            icono: Icons.play_arrow_rounded,
            onPressed: puedeIniciar
                ? () {
                    context.read<LobbyBloc>().add(
                      IniciarPartidaSolicitada(estado.codigo),
                    );
                  }
                : null,
          ),
          if (estado.jugadores.length < 2)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Se necesitan al menos 2 jugadores para iniciar.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _textoSecundario,
                ),
              ),
            ),
          if (estado.jugadores.length >= 2 && !estado.todosListos)
            const Padding(
              padding: EdgeInsets.only(top: 10),
              child: Text(
                'Todos los jugadores deben estar listos para iniciar.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: _textoSecundario,
                ),
              ),
            ),
        ] else
          Column(
            children: [
              AnimatedScale(
                scale: tuListo ? 1.02 : 1,
                duration: Movimiento.rapida,
                curve: Movimiento.suave,
                child: _BotonPrincipal(
                  cargando: iniciando,
                  texto: tuListo ? 'Cancelar Listo' : 'Listo',
                  icono: tuListo
                      ? Icons.cancel_outlined
                      : Icons.check_circle_outline,
                  activo: tuListo,
                  onPressed: iniciando
                      ? null
                      : () {
                          context.read<LobbyBloc>().add(
                            CambiarListoJugador(
                              codigo: estado.codigo,
                              listo: !tuListo,
                            ),
                          );
                        },
                ),
              ),
              const SizedBox(height: 10),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  ),
                  const SizedBox(width: 12),
                  Text(
                    'Esperando a que el anfitrión inicie...',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: _textoSecundario.withValues(alpha: 0.95),
                    ),
                  ),
                ],
              ),
            ],
          ),
      ],
    );
  }

  Widget _construirFilaJugador(
    JugadorPartida jugador,
    EsperandoJugadores estado,
  ) {
    final bool esAnfitrion = jugador.idSocket == estado.anfitrion;
    final bool esTu = jugador.idSocket == estado.tuIdSocket;
    final bool listo =
        jugador.listo || estado.listosIds.contains(jugador.idSocket);
    final String inicial = jugador.usuario.isEmpty
        ? '?'
        : jugador.usuario[0].toUpperCase();

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: esTu ? _cian.withValues(alpha: 0.1) : _fondoCampo,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: esTu ? _cian.withValues(alpha: 0.5) : Colors.transparent,
        ),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 18,
            backgroundColor: _azulProfundo.withValues(alpha: 0.12),
            child: Text(
              inicial,
              style: const TextStyle(
                fontWeight: FontWeight.w800,
                color: _azulProfundo,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              jugador.usuario,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: _textoPrincipal,
              ),
            ),
          ),
          AnimatedContainer(
            duration: Movimiento.rapida,
            curve: Movimiento.suave,
            margin: const EdgeInsets.only(left: 6),
            padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
            decoration: BoxDecoration(
              color: listo ? const Color(0xFFDCFCE7) : const Color(0xFFE2E8F0),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                AnimatedSwitcher(
                  duration: Movimiento.rapida,
                  switchInCurve: Movimiento.suave,
                  switchOutCurve: Movimiento.salida,
                  transitionBuilder: (child, animation) {
                    return ScaleTransition(scale: animation, child: child);
                  },
                  child: Icon(
                    listo ? Icons.check_circle : Icons.schedule,
                    key: ValueKey(listo ? 'listo' : 'esperando'),
                    size: 13,
                    color: listo ? const Color(0xFF15803D) : _textoSecundario,
                  ),
                ),
                const SizedBox(width: 4),
                Text(
                  listo ? 'Listo' : 'Esperando',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    color: listo ? const Color(0xFF15803D) : _textoSecundario,
                  ),
                ),
              ],
            ),
          ),
          if (esAnfitrion)
            Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _azulProfundo.withValues(alpha: 0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Anfitrión',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: _azulProfundo,
                ),
              ),
            ),
          if (esTu)
            Container(
              margin: const EdgeInsets.only(left: 6),
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(
                color: _cian.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Text(
                'Tú',
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                  color: Color(0xFF0369A1),
                ),
              ),
            ),
        ],
      ),
    );
  }

  bool _tuListoEn(EsperandoJugadores estado) {
    final String? id = estado.tuIdSocket;
    if (id == null) return false;
    if (estado.listosIds.contains(id)) return true;
    return estado.jugadores.any(
      (jugador) => jugador.idSocket == id && jugador.listo,
    );
  }

  Widget _construirSelectorModo({required bool ocupado}) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(
          'MODO DE PARTIDA',
          style: TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.w800,
            letterSpacing: 1.6,
            color: _textoSecundario,
          ),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: _fondoCampo,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Row(
            children: [
              for (final modo in ModoPartida.values)
                Expanded(
                  child: GestureDetector(
                    onTap: ocupado
                        ? null
                        : () => setState(() => _modoSeleccionado = modo),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 180),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                      decoration: BoxDecoration(
                        color: _modoSeleccionado == modo
                            ? Colors.white
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: _modoSeleccionado == modo
                            ? [
                                BoxShadow(
                                  color: const Color(0xFF0F172A)
                                      .withValues(alpha: 0.08),
                                  blurRadius: 10,
                                  offset: const Offset(0, 3),
                                ),
                              ]
                            : null,
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            modo == ModoPartida.ranked
                                ? Icons.military_tech_rounded
                                : Icons.sports_esports_rounded,
                            size: 16,
                            color: _modoSeleccionado == modo
                                ? _azulProfundo
                                : _textoSecundario,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            modo.etiqueta,
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w800,
                              color: _modoSeleccionado == modo
                                  ? _azulProfundo
                                  : _textoSecundario,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (_modoSeleccionado == ModoPartida.ranked)
          const Padding(
            padding: EdgeInsets.only(top: 8),
            child: Text(
              'Las partidas ranked otorgan o restan RP y aparecen en la clasificación.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 12,
                color: _textoSecundario,
                height: 1.3,
              ),
            ),
          ),
      ],
    );
  }

  Widget _construirFormulario({
    required bool ocupado,
    required bool creandoSala,
    required bool uniendoSala,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _construirSelectorModo(ocupado: ocupado),
        const SizedBox(height: 18),
        _BotonPrincipal(
          cargando: creandoSala,
          texto: _modoSeleccionado == ModoPartida.ranked
              ? 'Crear Partida Ranked'
              : 'Crear Partida',
          icono: Icons.add_circle_outline_rounded,
          onPressed: _solicitarCrearSala,
        ),
        const SizedBox(height: 24),
        Row(
          children: [
            Expanded(
              child: Divider(color: _textoSecundario.withValues(alpha: 0.25)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: Text(
                'o únete con un código',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: _textoSecundario.withValues(alpha: 0.9),
                ),
              ),
            ),
            Expanded(
              child: Divider(color: _textoSecundario.withValues(alpha: 0.25)),
            ),
          ],
        ),
        const SizedBox(height: 24),
        Form(
          key: _formularioKey,
          child: TextFormField(
            controller: _codigoControlador,
            enabled: !ocupado,
            textCapitalization: TextCapitalization.characters,
            textInputAction: TextInputAction.done,
            maxLength: 6,
            inputFormatters: [
              FilteringTextInputFormatter.allow(RegExp('[a-zA-Z0-9]')),
              LengthLimitingTextInputFormatter(6),
            ],
            onFieldSubmitted: (_) => _unirseASala(),
            decoration: _decoracionCampo(
              etiqueta: 'Código de sala',
              pista: 'Ej. A1B2C3',
              icono: Icons.key_rounded,
            ),
            validator: (valor) {
              final String codigo = valor?.trim() ?? '';
              if (codigo.isEmpty) {
                return 'Ingresa el código de la sala';
              }
              if (codigo.length < 5) {
                return 'El código debe tener al menos 5 caracteres';
              }
              return null;
            },
          ),
        ),
        const SizedBox(height: 8),
        _BotonSecundario(
          cargando: uniendoSala,
          texto: 'Unirse a la Sala',
          onPressed: ocupado ? null : _unirseASala,
        ),
      ],
    );
  }

  Widget _construirError(String mensaje) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFDC2626).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(
          color: const Color(0xFFDC2626).withValues(alpha: 0.3),
        ),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            color: Color(0xFFDC2626),
            size: 22,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              mensaje,
              style: const TextStyle(
                fontSize: 13,
                color: Color(0xFF991B1B),
                height: 1.35,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

InputDecoration _decoracionCampo({
  required String etiqueta,
  required String pista,
  required IconData icono,
  Widget? sufijo,
}) {
  return InputDecoration(
    labelText: etiqueta,
    hintText: pista,
    prefixIcon: Icon(icono, color: _textoSecundario),
    suffixIcon: sufijo,
    filled: true,
    fillColor: _fondoCampo,
    counterText: '',
    labelStyle: const TextStyle(
      color: _textoSecundario,
      fontWeight: FontWeight.w500,
    ),
    hintStyle: TextStyle(color: _textoSecundario.withValues(alpha: 0.7)),
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide.none,
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: _cian, width: 1.6),
    ),
    errorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.2),
    ),
    focusedErrorBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: const BorderSide(color: Color(0xFFDC2626), width: 1.6),
    ),
  );
}

Widget _circuloDecorativo(double tamanio, Color color) {
  return IgnorePointer(
    child: Container(
      width: tamanio,
      height: tamanio,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    ),
  );
}

class _BotonPrincipal extends StatelessWidget {
  final bool cargando;
  final String texto;
  final IconData icono;
  final VoidCallback? onPressed;
  final bool activo;

  const _BotonPrincipal({
    required this.cargando,
    required this.texto,
    required this.icono,
    required this.onPressed,
    this.activo = false,
  });

  @override
  Widget build(BuildContext context) {
    final List<Color> colores = activo
        ? const [Color(0xFF047857), Color(0xFF10B981)]
        : const [_azulProfundo, _cian];
    final Color colorSombra = activo ? const Color(0xFF047857) : _azulProfundo;

    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: colores,
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: colorSombra.withValues(alpha: 0.3),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: (cargando || onPressed == null) ? null : onPressed,
          child: SizedBox(
            height: 54,
            child: Center(
              child: cargando
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.4,
                        valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                      ),
                    )
                  : Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        AnimatedSwitcher(
                          duration: Movimiento.rapida,
                          switchInCurve: Movimiento.suave,
                          switchOutCurve: Movimiento.salida,
                          transitionBuilder: (child, animation) {
                            return ScaleTransition(
                              scale: animation,
                              child: child,
                            );
                          },
                          child: Icon(
                            icono,
                            key: ValueKey(icono.codePoint),
                            color: Colors.white,
                            size: 20,
                          ),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          texto,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BotonSecundario extends StatelessWidget {
  final bool cargando;
  final String texto;
  final VoidCallback? onPressed;

  const _BotonSecundario({
    required this.cargando,
    required this.texto,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 52,
      child: OutlinedButton(
        onPressed: cargando ? null : onPressed,
        style: OutlinedButton.styleFrom(
          foregroundColor: _azulProfundo,
          side: BorderSide(
            color: _azulProfundo.withValues(alpha: 0.45),
            width: 1.5,
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
        child: cargando
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2.4),
              )
            : Text(
                texto,
                style: const TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 0.2,
                ),
              ),
      ),
    );
  }
}
