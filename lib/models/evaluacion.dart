// ignore_for_file: unnecessary_getters_setters

import 'package:tamayo_ezequiel_study_hub/models/entidad_academica.dart';

class Evaluacion extends EntidadAcademica {
  int _matriculaId;
  String _concepto;
  double _nota;
  int _pesoPorcentaje;
  DateTime _fechaEvaluacion;

  Evaluacion({
    super.id,
    required this._matriculaId,
    required this._concepto,
    required this._nota,
    required this._pesoPorcentaje,
    DateTime? fechaEvaluacion,
  }) : _fechaEvaluacion = fechaEvaluacion ?? DateTime.now() {
    _concepto = _concepto.trim();
    validar();
  }

  factory Evaluacion.fromMap(Map<String, dynamic> map) {
    return Evaluacion(
      id: (map['evaluacion_id'] as num?)?.toInt(),
      matriculaId: (map['matricula_id'] as num?)?.toInt() ?? 0,
      concepto: (map['concepto'] as String?) ?? '',
      nota: (map['nota'] as num?)?.toDouble() ?? 0.0,
      pesoPorcentaje: (map['peso_porcentaje'] as num?)?.toInt() ?? 0,
      fechaEvaluacion: EntidadAcademica.parsearFecha(
        map['fecha_evaluacion'],
        'fecha_evaluacion',
      ),
    );
  }

  int get matriculaId => _matriculaId;
  set matriculaId(int value) {
    if (value <= 0) {
      throw ArgumentError.value(
        value,
        'matriculaId',
        'El ID de matrícula debe ser mayor que 0.',
      );
    }
    _matriculaId = value;
  }

  String get concepto => _concepto;
  set concepto(String value) {
    final limpio = value.trim();
    if (limpio.isEmpty) {
      throw ArgumentError('El concepto no puede estar vacío.');
    }
    _concepto = limpio;
  }

  double get nota => _nota;
  set nota(double value) {
    if (!value.isFinite || value < 0 || value > 10) {
      throw ArgumentError.value(
        value,
        'nota',
        'La nota debe estar entre 0 y 10.',
      );
    }
    _nota = value;
  }

  int get pesoPorcentaje => _pesoPorcentaje;
  set pesoPorcentaje(int value) {
    if (value < 1 || value > 100) {
      throw ArgumentError.value(
        value,
        'pesoPorcentaje',
        'El peso porcentual debe estar entre 1 y 100.',
      );
    }
    _pesoPorcentaje = value;
  }

  DateTime get fechaEvaluacion => _fechaEvaluacion;
  set fechaEvaluacion(DateTime value) {
    _fechaEvaluacion = value;
  }

  double get notaPonderada => _nota * _pesoPorcentaje / 100.0;

  @override
  void validar() {
    if (_matriculaId <= 0) {
      throw ArgumentError.value(
        _matriculaId,
        'matriculaId',
        'El ID de matrícula debe ser mayor que 0.',
      );
    }
    if (_concepto.trim().isEmpty) {
      throw ArgumentError('El concepto no puede estar vacío.');
    }
    if (!_nota.isFinite || _nota < 0 || _nota > 10) {
      throw ArgumentError.value(
        _nota,
        'nota',
        'La nota debe estar entre 0 y 10.',
      );
    }
    if (_pesoPorcentaje < 1 || _pesoPorcentaje > 100) {
      throw ArgumentError.value(
        _pesoPorcentaje,
        'pesoPorcentaje',
        'El peso porcentual debe estar entre 1 y 100.',
      );
    }
  }

  @override
  Map<String, dynamic> toMap() {
    validar();
    return {
      if (id != null) 'evaluacion_id': id,
      'matricula_id': _matriculaId,
      'concepto': _concepto,
      'nota': _nota,
      'peso_porcentaje': _pesoPorcentaje,
      'fecha_evaluacion': EntidadAcademica.formatearFechaIso(_fechaEvaluacion),
    };
  }

  @override
  String resumir() {
    final notaTxt = _nota.toStringAsFixed(2).replaceAll('.', ',');
    final pondTxt = notaPonderada.toStringAsFixed(2).replaceAll('.', ',');
    return '[${id ?? 'Nuevo'}] $_concepto: $notaTxt ($_pesoPorcentaje% -> $pondTxt)';
  }

  @override
  String mostrarDetalle() {
    final notaTxt = _nota.toStringAsFixed(2).replaceAll('.', ',');
    final pondTxt = notaPonderada.toStringAsFixed(2).replaceAll('.', ',');
    return '''
Evaluación #${id ?? 'Nuevo'}
  Matrícula ID: $_matriculaId
  Concepto:     $_concepto
  Nota:         $notaTxt / 10
  Peso:         $_pesoPorcentaje%
  Aportación:   $pondTxt
  Fecha:        ${EntidadAcademica.formatearFechaEs(_fechaEvaluacion)}''';
  }
}
