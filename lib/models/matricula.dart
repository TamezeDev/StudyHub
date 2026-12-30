// ignore_for_file: unnecessary_getters_setters

import 'package:tamayo_ezequiel_study_hub/models/curso.dart';
import 'package:tamayo_ezequiel_study_hub/models/entidad_academica.dart';
import 'package:tamayo_ezequiel_study_hub/models/estudiante.dart';

class Matricula extends EntidadAcademica {
  static const Set<String> estadosValidos = {'Activa', 'Aprobado', 'Suspenso'};

  int _cursoId;
  int _estudianteId;
  DateTime _fechaMatricula;
  double? _notaFinal;
  String _estado;
  Curso? _curso;
  Estudiante? _estudiante;

  Matricula({
    super.id,
    required this._cursoId,
    required this._estudianteId,
    DateTime? fechaMatricula,
    double? notaFinal,
    String estado = 'Activa',
    Curso? curso,
    Estudiante? estudiante,
  }) : _fechaMatricula = fechaMatricula ?? DateTime.now(),
       _estado = estado.trim() {
    validar();
  }

  factory Matricula.fromMap(Map<String, dynamic> map) {
    final cursoRaw = map['cursos'];
    final estudianteRaw = map['estudiantes'];

    return Matricula(
      id: (map['matricula_id'] as num?)?.toInt(),
      cursoId: (map['curso_id'] as num?)?.toInt() ?? 0,
      estudianteId: (map['estudiante_id'] as num?)?.toInt() ?? 0,
      fechaMatricula: EntidadAcademica.parsearFecha(
        map['fecha_matricula'],
        'fecha_matricula',
      ),
      notaFinal: (map['nota_final'] as num?)?.toDouble(),
      estado: (map['estado'] as String?) ?? 'Activa',
      curso: cursoRaw is Map
          ? Curso.fromMap(Map<String, dynamic>.from(cursoRaw))
          : null,
      estudiante: estudianteRaw is Map
          ? Estudiante.fromMap(Map<String, dynamic>.from(estudianteRaw))
          : null,
    );
  }

  int get cursoId => _cursoId;
  set cursoId(int value) {
    if (value <= 0) {
      throw ArgumentError.value(
        value,
        'cursoId',
        'El ID de curso debe ser mayor que 0.',
      );
    }
    _cursoId = value;
  }

  int get estudianteId => _estudianteId;
  set estudianteId(int value) {
    if (value <= 0) {
      throw ArgumentError.value(
        value,
        'estudianteId',
        'El ID de estudiante debe ser mayor que 0.',
      );
    }
    _estudianteId = value;
  }

  DateTime get fechaMatricula => _fechaMatricula;
  set fechaMatricula(DateTime value) {
    _fechaMatricula = value;
  }

  double? get notaFinal => _notaFinal;
  set notaFinal(double? value) {
    if (value != null && (value < 0 || value > 10)) {
      throw ArgumentError.value(
        value,
        'notaFinal',
        'La nota debe estar entre 0 y 10.',
      );
    }
    _notaFinal = value;
  }

  String get estado => _estado;
  set estado(String value) {
    final limpio = value.trim();
    if (!estadosValidos.contains(limpio)) {
      throw ArgumentError.value(
        value,
        'estado',
        'Estado inválido. Valores permitidos: ${estadosValidos.join(', ')}.',
      );
    }
    _estado = limpio;
  }

  Curso? get curso => _curso;
  set curso(Curso? value) {
    _curso = value;
  }

  Estudiante? get estudiante => _estudiante;
  set estudiante(Estudiante? value) {
    _estudiante = value;
  }

  bool get estaEvaluada => _notaFinal != null;
  bool get estaAprobada => _estado == 'Aprobado';

  String get notaFormateada => _notaFinal == null
      ? '-'
      : _notaFinal!.toStringAsFixed(1).replaceAll('.', ',');

  void calificar(double nota) {
    if (nota < 0 || nota > 10) {
      throw ArgumentError.value(
        nota,
        'nota',
        'La nota debe estar entre 0 y 10.',
      );
    }
    _notaFinal = double.parse(nota.toStringAsFixed(2));
    _estado = _notaFinal! >= 5 ? 'Aprobado' : 'Suspenso';
  }

  void dejarActiva() {
    _notaFinal = null;
    _estado = 'Activa';
  }

  @override
  void validar() {
    if (_cursoId <= 0) {
      throw ArgumentError.value(
        _cursoId,
        'cursoId',
        'El ID de curso debe ser mayor que 0.',
      );
    }
    if (_estudianteId <= 0) {
      throw ArgumentError.value(
        _estudianteId,
        'estudianteId',
        'El ID de estudiante debe ser mayor que 0.',
      );
    }
    if (!estadosValidos.contains(_estado)) {
      throw ArgumentError.value(
        _estado,
        'estado',
        'Estado inválido. Valores permitidos: ${estadosValidos.join(', ')}.',
      );
    }
    if (_notaFinal != null && (_notaFinal! < 0 || _notaFinal! > 10)) {
      throw ArgumentError.value(
        _notaFinal,
        'notaFinal',
        'La nota debe estar entre 0 y 10.',
      );
    }
    if (_estado == 'Activa' && _notaFinal != null) {
      throw ArgumentError(
        'Una matrícula en estado "Activa" no puede tener nota final.',
      );
    }
    if (_estado == 'Aprobado' && (_notaFinal == null || _notaFinal! < 5)) {
      throw ArgumentError('Para estar "Aprobado" la nota final debe ser >= 5.');
    }
    if (_estado == 'Suspenso' && (_notaFinal == null || _notaFinal! >= 5)) {
      throw ArgumentError('Para estar "Suspenso" la nota final debe ser < 5.');
    }
  }

  @override
  Map<String, dynamic> toMap() {
    validar();
    return {
      if (id != null) 'matricula_id': id,
      'curso_id': _cursoId,
      'estudiante_id': _estudianteId,
      'fecha_matricula': EntidadAcademica.formatearFechaIso(_fechaMatricula),
      'nota_final': _notaFinal,
      'estado': _estado,
    };
  }

  @override
  String resumir() {
    final nombreEst =
        _estudiante?.nombreListado ?? 'Estudiante #$_estudianteId';
    final icono = switch (_estado) {
      'Aprobado' => '✅',
      'Suspenso' => '❌',
      _ => '○',
    };
    return '[${id ?? 'Nuevo'}] $nombreEst | $notaFormateada | $icono $_estado';
  }

  @override
  String mostrarDetalle() {
    final nombreEst =
        _estudiante?.nombreCompleto ?? 'Estudiante #$_estudianteId';
    final emailEst = _estudiante?.email ?? 'No cargado';
    final nombreCurso = _curso != null
        ? '${_curso!.nombre} (${_curso!.horas} h · ${_curso!.plazas} plazas)'
        : 'Curso #$_cursoId';
    final notaTexto = _notaFinal == null
        ? 'Sin evaluar'
        : '$notaFormateada / 10';
    return '''
Matrícula #${id ?? 'Nuevo'}
  Estudiante: $nombreEst
  Email:      $emailEst
  Curso:      $nombreCurso
  Fecha:      ${EntidadAcademica.formatearFechaEs(_fechaMatricula)}
  Nota final: $notaTexto
  Estado:     $_estado''';
  }
}
