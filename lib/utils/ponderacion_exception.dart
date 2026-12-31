class PonderacionException implements Exception {
  final String mensaje;
  final String? codigo;

  const PonderacionException(this.mensaje, {this.codigo});

  @override
  String toString() => mensaje;
}
