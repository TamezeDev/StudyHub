import 'package:tamayo_ezequiel_study_hub/models/entidad_academica.dart';

class Curso extends EntidadAcademica {
  String _nombre;
  String _categoria;
  int _horas;
  int _plazas;

  Curso({
    super.id,
    required this._nombre,
    required this._categoria,
    required this._horas,
    required this._plazas,
  }) {
    _nombre = _nombre.trim();
    _categoria = _categoria.trim();
    validar();
  }

  factory Curso.fromMap(Map<String, dynamic> map) {
    return Curso(
      id: (map['curso_id'] as num?)?.toInt(),
      nombre: (map['nombre'] as String?) ?? '',
      categoria: (map['categoria'] as String?) ?? '',
      horas: (map['horas'] as num?)?.toInt() ?? 0,
      plazas: (map['plazas'] as num?)?.toInt() ?? 0,
    );
  }

  String get nombre => _nombre;
  set nombre(String value) {
    final limpio = value.trim();
    if (limpio.isEmpty) {
      throw ArgumentError('El nombre del curso no puede estar vacío.');
    }
    _nombre = limpio;
  }

  String get categoria => _categoria;
  set categoria(String value) {
    final limpio = value.trim();
    if (limpio.isEmpty) {
      throw ArgumentError('La categoría del curso no puede estar vacía.');
    }
    _categoria = limpio;
  }

  int get horas => _horas;
  set horas(int value) {
    if (value <= 0) {
      throw ArgumentError.value(
        value,
        'horas',
        'Las horas tienen que ser mayores que 0.',
      );
    }
    _horas = value;
  }

  int get plazas => _plazas;
  set plazas(int value) {
    if (value <= 0) {
      throw ArgumentError.value(
        value,
        'plazas',
        'Las plazas tienen que ser mayores que 0.',
      );
    }
    _plazas = value;
  }

  @override
  void validar() {
    if (_nombre.trim().isEmpty) {
      throw ArgumentError('El nombre del curso no puede estar vacío.');
    }
    if (_categoria.trim().isEmpty) {
      throw ArgumentError('La categoría del curso no puede estar vacía.');
    }
    if (_horas <= 0) {
      throw ArgumentError.value(
        _horas,
        'horas',
        'Las horas tienen que ser mayores que 0.',
      );
    }
    if (_plazas <= 0) {
      throw ArgumentError.value(
        _plazas,
        'plazas',
        'Las plazas tienen que ser mayores que 0.',
      );
    }
  }

  @override
  Map<String, dynamic> toMap() {
    validar();
    return {
      if (id != null) 'curso_id': id,
      'nombre': _nombre,
      'categoria': _categoria,
      'horas': _horas,
      'plazas': _plazas,
    };
  }

  @override
  String resumir() => '[${id ?? 'Nuevo'}] $_nombre ($_categoria - $_horas h)';

  @override
  String mostrarDetalle() {
    return '''
Curso #${id ?? 'Nuevo'}
  Nombre: $_nombre
  Categoría: $_categoria
  Duración: $_horas h
  Plazas: $_plazas
''';
  }
}
