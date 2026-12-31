import 'package:supabase/supabase.dart';
import 'package:tamayo_ezequiel_study_hub/models/entidad_academica.dart';
import 'package:tamayo_ezequiel_study_hub/models/evaluacion.dart';
import 'package:tamayo_ezequiel_study_hub/utils/ponderacion_exception.dart';

class ResultadoRegistroEvaluacion {
  final int evaluacionId;
  final int matriculaId;
  final String concepto;
  final double nota;
  final int pesoPorcentaje;
  final int pesoAcumulado;
  final int pesoRestante;
  final double? mediaProvisional;
  final double? notaFinal;
  final String estado;
  final bool matriculaCerrada;

  const ResultadoRegistroEvaluacion({
    required this.evaluacionId,
    required this.matriculaId,
    required this.concepto,
    required this.nota,
    required this.pesoPorcentaje,
    required this.pesoAcumulado,
    required this.pesoRestante,
    required this.mediaProvisional,
    required this.notaFinal,
    required this.estado,
    required this.matriculaCerrada,
  });

  factory ResultadoRegistroEvaluacion.fromMap(Map<String, dynamic> map) {
    return ResultadoRegistroEvaluacion(
      evaluacionId: (map['evaluacion_id'] as num).toInt(),
      matriculaId: (map['matricula_id'] as num).toInt(),
      concepto: (map['concepto'] as String?) ?? '',
      nota: (map['nota'] as num).toDouble(),
      pesoPorcentaje: (map['peso_porcentaje'] as num).toInt(),
      pesoAcumulado: (map['peso_acumulado'] as num).toInt(),
      pesoRestante: (map['peso_restante'] as num).toInt(),
      mediaProvisional: (map['media_provisional'] as num?)?.toDouble(),
      notaFinal: (map['nota_final'] as num?)?.toDouble(),
      estado: (map['estado'] as String?) ?? 'Activa',
      matriculaCerrada: (map['matricula_cerrada'] as bool?) ?? false,
    );
  }
}

class ResultadoEliminacionEvaluacion {
  final int evaluacionId;
  final int matriculaId;
  final int pesoAcumulado;
  final int pesoRestante;
  final double? mediaProvisional;
  final String estado;

  const ResultadoEliminacionEvaluacion({
    required this.evaluacionId,
    required this.matriculaId,
    required this.pesoAcumulado,
    required this.pesoRestante,
    required this.mediaProvisional,
    required this.estado,
  });

  factory ResultadoEliminacionEvaluacion.fromMap(Map<String, dynamic> map) {
    return ResultadoEliminacionEvaluacion(
      evaluacionId: (map['evaluacion_id'] as num).toInt(),
      matriculaId: (map['matricula_id'] as num).toInt(),
      pesoAcumulado: (map['peso_acumulado'] as num).toInt(),
      pesoRestante: (map['peso_restante'] as num).toInt(),
      mediaProvisional: (map['media_provisional'] as num?)?.toDouble(),
      estado: (map['estado'] as String?) ?? 'Activa',
    );
  }
}

class EvaluacionRepository {
  static const String _tabla = 'evaluaciones';

  final SupabaseClient _client;

  EvaluacionRepository(this._client);

  Future<List<Evaluacion>> listar() async {
    try {
      final filas = await _client
          .from(_tabla)
          .select()
          .order('matricula_id', ascending: true)
          .order('evaluacion_id', ascending: true);
      return filas.map(Evaluacion.fromMap).toList();
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<List<Evaluacion>> listarPorMatricula(int matriculaId) async {
    _validarId(matriculaId, campo: 'matriculaId');
    try {
      final filas = await _client
          .from(_tabla)
          .select()
          .eq('matricula_id', matriculaId)
          .order('evaluacion_id', ascending: true);
      return filas.map(Evaluacion.fromMap).toList();
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  /// Ejecuta la transacción indivisible en PostgreSQL (inserta evaluación y recalcula matrícula).
  Future<ResultadoRegistroEvaluacion> registrarConTransaccion(
    Evaluacion evaluacion,
  ) async {
    evaluacion.validar();
    try {
      final respuesta = await _client.rpc(
        'registrar_evaluacion_ponderada',
        params: {
          'p_matricula_id': evaluacion.matriculaId,
          'p_concepto': evaluacion.concepto,
          'p_nota': evaluacion.nota,
          'p_peso_porcentaje': evaluacion.pesoPorcentaje,
          'p_fecha_evaluacion': EntidadAcademica.formatearFechaIso(
            evaluacion.fechaEvaluacion,
          ),
        },
      );
      return ResultadoRegistroEvaluacion.fromMap(
        Map<String, dynamic>.from(respuesta as Map),
      );
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  /// Elimina una evaluación parcial y reabre la matrícula a 'Activa' en la misma transacción.
  Future<ResultadoEliminacionEvaluacion> eliminarConTransaccion(
    int evaluacionId,
  ) async {
    _validarId(evaluacionId, campo: 'evaluacionId');
    try {
      final respuesta = await _client.rpc(
        'eliminar_evaluacion_ponderada',
        params: {'p_evaluacion_id': evaluacionId},
      );
      return ResultadoEliminacionEvaluacion.fromMap(
        Map<String, dynamic>.from(respuesta as Map),
      );
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  void _validarId(int id, {String campo = 'id'}) {
    if (id <= 0) {
      throw ArgumentError.value(id, campo, 'El ID debe ser mayor que 0.');
    }
  }

  Never _traducirError(PostgrestException e) {
    switch (e.code) {
      case '23514':
      case '23505':
      case '22023':
      case 'P0002':
        throw PonderacionException(e.message, codigo: e.code);
      default:
        throw StateError('Error en evaluaciones (${e.code}): ${e.message}');
    }
  }
}
