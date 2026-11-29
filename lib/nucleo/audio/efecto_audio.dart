enum EfectoAudio {
  listoOn('listo_on.wav'),
  listoOff('listo_off.wav'),
  ancla('ancla.wav'),
  colocar('colocar.wav'),
  saltar('saltar.wav'),
  region('region.wav'),
  dados('dados.wav'),
  victoria('victoria.wav'),
  derrota('derrota.wav'),
  fin('fin.wav'),
  silencio('silencio.wav');

  const EfectoAudio(this.archivo);

  final String archivo;

  String get ruta => 'audio/sfx/$archivo';
}
