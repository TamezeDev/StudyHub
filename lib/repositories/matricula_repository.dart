import 'package:supabase/supabase.dart';
import 'package:tamayo_ezequiel_study_hub/models/matricula.dart';

class MatriculaRepository {
  static const String _tabla = 'matriculas';
  static const String _selectConRelaciones = '*, cursos(*), estudiantes(*)';
  static const Set<String> _columnasOrden = {
    'matricula_id',
    'fecha_matricula',
    'nota_final',
    'estado',
    'curso_id',
    'estudiante_id',
  };

  final SupabaseClient _client;

  MatriculaRepository(this._client);

  Future<List<Matricula>> listar({
    String ordenarPor = 'fecha_matricula',
    bool ascendente = false,
  }) async {
    _validarColumnaOrden(ordenarPor);
    try {
      final filas = await _client
          .from(_tabla)
          .select(_selectConRelaciones)
          .order(ordenarPor, ascending: ascendente, nullsFirst: false);
      return filas.map(Matricula.fromMap).toList();
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Matricula?> buscarPorId(int id) async {
    _validarId(id);
    try {
      final fila = await _client
          .from(_tabla)
          .select(_selectConRelaciones)
          .eq('matricula_id', id)
          .maybeSingle();
      return fila == null ? null : Matricula.fromMap(fila);
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  /// Combina filtros opcionales de curso, estado, nombre del estudiante y ordenación.
  Future<List<Matricula>> filtrar({
    int? cursoId,
    String? estado,
    String? nombreEstudiante,
    String ordenarPor = 'fecha_matricula',
    bool ascendente = false,
  }) async {
    _validarColumnaOrden(ordenarPor);
    if (cursoId != null) _validarId(cursoId, campo: 'cursoId');
    final estadoLimpio = estado?.trim();
    if (estadoLimpio != null &&
        estadoLimpio.isNotEmpty &&
        !Matricula.estadosValidos.contains(estadoLimpio)) {
      throw ArgumentError.value(
        estado,
        'estado',
        'Estado inválido. Opciones: ${Matricula.estadosValidos.join(', ')}.',
      );
    }

    try {
      var consulta = _client.from(_tabla).select(_selectConRelaciones);
      if (cursoId != null) {
        consulta = consulta.eq('curso_id', cursoId);
      }
      if (estadoLimpio != null && estadoLimpio.isNotEmpty) {
        consulta = consulta.eq('estado', estadoLimpio);
      }

      final filas = await consulta.order(
        ordenarPor,
        ascending: ascendente,
        nullsFirst: false,
      );
      var resultado = filas.map(Matricula.fromMap).toList();

      final busqueda = nombreEstudiante?.trim().toLowerCase() ?? '';
      if (busqueda.isNotEmpty) {
        resultado = resultado
            .where(
              (m) => (m.estudiante?.nombreCompleto ?? '')
                  .toLowerCase()
                  .contains(busqueda),
            )
            .toList();
      }

      return resultado;
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Matricula> insertar(Matricula matricula) async {
    final datos = matricula.toMap()..remove('matricula_id');
    try {
      final fila = await _client
          .from(_tabla)
          .insert(datos)
          .select(_selectConRelaciones)
          .single();
      return Matricula.fromMap(fila);
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Matricula?> actualizar(Matricula matricula) async {
    final id = matricula.id;
    if (id == null) {
      throw ArgumentError('No se puede actualizar una matrícula sin ID.');
    }
    final datos = matricula.toMap()..remove('matricula_id');
    try {
      final fila = await _client
          .from(_tabla)
          .update(datos)
          .eq('matricula_id', id)
          .select(_selectConRelaciones)
          .maybeSingle();
      return fila == null ? null : Matricula.fromMap(fila);
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<bool> eliminar(int id) async {
    _validarId(id);
    try {
      final fila = await _client
          .from(_tabla)
          .delete()
          .eq('matricula_id', id)
          .select('matricula_id')
          .maybeSingle();
      return fila != null;
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  void _validarId(int id, {String campo = 'id'}) {
    if (id <= 0) {
      throw ArgumentError.value(id, campo, 'El ID debe ser mayor que 0.');
    }
  }

  void _validarColumnaOrden(String columna) {
    if (!_columnasOrden.contains(columna)) {
      throw ArgumentError.value(
        columna,
        'ordenarPor',
        'Columna no permitida. Opciones: ${_columnasOrden.join(', ')}.',
      );
    }
  }

  StateError _traducirError(PostgrestException e) {
    return switch (e.code) {
      '23505' => StateError('Ese estudiante ya está matriculado en ese curso.'),
      '23503' => StateError(
        'El curso o el estudiante indicado no existe en la base de datos.',
      ),
      '23514' => StateError(
        'La matrícula incumple una regla de la base de datos: ${e.message}',
      ),
      _ => StateError('Error en matrículas (${e.code}): ${e.message}'),
    };
  }
}
