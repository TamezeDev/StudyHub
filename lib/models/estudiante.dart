import 'package:tamayo_ezequiel_study_hub/models/entidad_academica.dart';

class Estudiante extends EntidadAcademica {
  String _nombre;
  String _primerApellido;
  String? _segundoApellido;
  String _email;
  DateTime _fechaAlta;

  Estudiante({
    super.id,
    required this._nombre,
    required this._primerApellido,
    this._segundoApellido,
    required this._email,
    DateTime? fechaAlta,
  }) : _fechaAlta = fechaAlta ?? DateTime.now() {
    _nombre = _nombre.trim();
    _primerApellido = _primerApellido.trim();
    _segundoApellido = _normalizarOpcional(_segundoApellido);
    _email = _email.trim().toLowerCase();
    validar();
  }

  factory Estudiante.fromMap(Map<String, dynamic> map) {
    return Estudiante(
      id: (map['estudiante_id'] as num?)?.toInt(),
      nombre: (map['nombre'] as String?) ?? '',
      primerApellido: (map['primer_apellido'] as String?) ?? '',
      segundoApellido: (map['segundo_apellido'] as String?),
      email: (map['email'] as String?) ?? '',
      fechaAlta: EntidadAcademica.parsearFecha(map['fecha_alta'], 'fecha_alta'),
    );
  }

  static String? _normalizarOpcional(String? valor) {
    final limpio = valor?.trim();
    if (limpio == null || limpio.isEmpty) return null;
    return limpio;
  }

  static bool _esEmailValido(String email) {
    if (email.isEmpty || email.contains(' ')) return false;
    final partes = email.split('@');
    if (partes.length != 2) return false;
    final usuario = partes[0];
    final dominio = partes[1];
    return usuario.isNotEmpty &&
        dominio.contains('.') &&
        !dominio.startsWith('.') &&
        !dominio.endsWith('.');
  }

  String get nombre => _nombre;
  set nombre(String value) {
    final limpio = value.trim();
    if (limpio.isEmpty) {
      throw ArgumentError('El nombre del estudiante no puede estar vacío.');
    }
    _nombre = limpio;
  }

  String get primerApellido => _primerApellido;
  set primerApellido(String value) {
    final limpio = value.trim();
    if (limpio.isEmpty) {
      throw ArgumentError('El primer apellido no puede estar vacío.');
    }
    _primerApellido = limpio;
  }

  String? get segundoApellido => _segundoApellido;
  set segundoApellido(String? value) {
    _segundoApellido = _normalizarOpcional(value);
  }

  String get email => _email;
  set email(String value) {
    final limpio = value.trim().toLowerCase();
    if (!_esEmailValido(limpio)) {
      throw ArgumentError.value(value, 'email', 'Formato de correo inválido.');
    }
    _email = limpio;
  }

  // ignore: unnecessary_getters_setters
  DateTime get fechaAlta => _fechaAlta;
  set fechaAlta(DateTime value) => _fechaAlta = value;

  String get nombreListado => '$nombre $primerApellido';
  String get nombreCompleto => _segundoApellido == null
      ? nombreListado
      : '$nombre $primerApellido $segundoApellido';

  @override
  void validar() {
    if (_nombre.isEmpty) {
      throw ArgumentError('El nombre del estudiante no puede estar vacío.');
    }
    if (_primerApellido.isEmpty) {
      throw ArgumentError('El primer apellido no puede estar vacío.');
    }
    if (!_esEmailValido(_email)) {
      throw ArgumentError.value(_email, 'email', 'Formato de correo inválido.');
    }
  }

  @override
  Map<String, dynamic> toMap() {
    validar();
    return {
      if (id != null) 'estudiante_id': id,
      'nombre': _nombre,
      'primer_apellido': _primerApellido,
      'segundo_apellido': _segundoApellido,
      'email': _email,
      'fecha_alta': EntidadAcademica.formatearFechaIso(_fechaAlta),
    };
  }

  @override
  String resumir() => '[${id ?? 'Nuevo'}] $nombreListado <$_email>';

  @override
  String mostrarDetalle() {
    return '''
Estudiante #${id ?? 'Nuevo'}
  Nombre:     $nombreCompleto
  Email:      $_email
  Fecha alta: ${EntidadAcademica.formatearFechaEs(_fechaAlta)}''';
  }
}
