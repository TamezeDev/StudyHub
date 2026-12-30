abstract class EntidadAcademica {
  int? _id;

  EntidadAcademica({this._id}) {
    if (_id != null && _id! <= 0) {
      throw ArgumentError.value(
        _id,
        'id',
        "El identificador debe ser mayor 0.",
      );
    }
  }

  int? get id => _id;

  set id(int? value) {
    if (value != null && value <= 0) {
      throw ArgumentError.value(
        value,
        'id',
        "El identificador debe ser mayor 0.",
      );
    }
    _id = id;
  }

  bool get estaPersistido => _id != null;

  Map<String, dynamic> toMap();
  String resumir();
  String mostrarDetalle();
  void validar();

  @override
  String toString() => resumir();

  static String formatearFechaIso(DateTime fecha) {
    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '$anio-$mes-$dia';
  }

  static String formatearFechaEs(DateTime fecha) {
    final anio = fecha.year.toString().padLeft(4, '0');
    final mes = fecha.month.toString().padLeft(2, '0');
    final dia = fecha.day.toString().padLeft(2, '0');
    return '$dia/$mes/$anio';
  }

  static DateTime parsearFecha(dynamic valor, String campo) {
    if (valor is String) {
      final fecha = DateTime.tryParse(valor.trim());
      if (fecha != null) return fecha;
    }
    throw FormatException('Fecha inválida en "$campo": $valor');
  }
}
