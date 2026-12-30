import 'package:supabase/supabase.dart';
import 'package:tamayo_ezequiel_study_hub/models/curso.dart';

class CursoRepository {
  static const String _tabla = 'cursos';
  static const Set<String> _columnasOrden = {
    'curso_id',
    'nombre',
    'categoria',
    'horas',
    'plazas',
  };

  final SupabaseClient _client;

  CursoRepository(this._client);

  Future<List<Curso>> listar({
    String ordenarPor = 'curso_id',
    bool ascendente = true,
  }) async {
    _validarColumnaOrden(ordenarPor);
    try {
      final filas = await _client
          .from(_tabla)
          .select()
          .order(ordenarPor, ascending: ascendente);
      return filas.map(Curso.fromMap).toList();
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Curso?> buscarPorId(int id) async {
    _validarId(id);
    try {
      final fila = await _client
          .from(_tabla)
          .select()
          .eq('curso_id', id)
          .maybeSingle();
      return fila == null ? null : Curso.fromMap(fila);
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<List<Curso>> buscarPorNombre(String texto) async {
    final limpio = texto.trim();
    if (limpio.isEmpty) return listar();
    try {
      final filas = await _client
          .from(_tabla)
          .select()
          .ilike('nombre', '%$limpio%')
          .order('nombre', ascending: true);
      return filas.map(Curso.fromMap).toList();
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<List<Curso>> filtrarPorCategoria(String categoria) async {
    final limpio = categoria.trim();
    if (limpio.isEmpty) return listar();
    try {
      final filas = await _client
          .from(_tabla)
          .select()
          .ilike('categoria', limpio)
          .order('nombre', ascending: true);
      return filas.map(Curso.fromMap).toList();
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Curso> insertar(Curso curso) async {
    final datos = curso.toMap()..remove('curso_id');
    try {
      final fila = await _client.from(_tabla).insert(datos).select().single();
      return Curso.fromMap(fila);
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Curso?> actualizar(Curso curso) async {
    final id = curso.id;
    if (id == null) {
      throw ArgumentError('No se puede actualizar un curso sin ID.');
    }
    final datos = curso.toMap()..remove('curso_id');
    try {
      final fila = await _client
          .from(_tabla)
          .update(datos)
          .eq('curso_id', id)
          .select()
          .maybeSingle();
      return fila == null ? null : Curso.fromMap(fila);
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
          .eq('curso_id', id)
          .select('curso_id')
          .maybeSingle();
      return fila != null;
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  void _validarId(int id) {
    if (id <= 0) {
      throw ArgumentError.value(
        id,
        'id',
        'El ID del curso debe ser mayor que 0.',
      );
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
      '23505' => StateError('Ya existe un curso con ese nombre.'),
      '23503' => StateError(
        'No se puede eliminar el curso porque tiene matrículas asociadas.',
      ),
      '23514' => StateError(
        'Los datos del curso incumplen una regla de la base de datos: ${e.message}',
      ),
      _ => StateError('Error en cursos (${e.code}): ${e.message}'),
    };
  }
}
