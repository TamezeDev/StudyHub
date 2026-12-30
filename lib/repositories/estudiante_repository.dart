import 'package:supabase/supabase.dart';
import 'package:tamayo_ezequiel_study_hub/models/estudiante.dart';

class EstudianteRepository {
  static const String _tabla = 'estudiantes';
  static const Set<String> _columnasOrden = {
    'estudiante_id',
    'nombre',
    'primer_apellido',
    'email',
    'fecha_alta',
  };

  final SupabaseClient _client;

  EstudianteRepository(this._client);

  Future<List<Estudiante>> listar({
    String ordenarPor = 'estudiante_id',
    bool ascendente = true,
  }) async {
    _validarColumnaOrden(ordenarPor);
    try {
      final filas = await _client
          .from(_tabla)
          .select()
          .order(ordenarPor, ascending: ascendente);
      return filas.map(Estudiante.fromMap).toList();
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Estudiante?> buscarPorId(int id) async {
    _validarId(id);
    try {
      final fila = await _client
          .from(_tabla)
          .select()
          .eq('estudiante_id', id)
          .maybeSingle();
      return fila == null ? null : Estudiante.fromMap(fila);
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Estudiante?> buscarPorEmail(String email) async {
    final limpio = email.trim().toLowerCase();
    if (limpio.isEmpty) return null;
    try {
      final fila = await _client
          .from(_tabla)
          .select()
          .eq('email', limpio)
          .maybeSingle();
      return fila == null ? null : Estudiante.fromMap(fila);
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<List<Estudiante>> buscarPorNombre(String texto) async {
    final limpio = texto.trim();
    if (limpio.isEmpty) return listar();
    final seguro = limpio.replaceAll(RegExp(r'[,()]'), '');
    if (seguro.isEmpty) return [];

    try {
      if (seguro.contains(' ')) {
        final todos = await listar(ordenarPor: 'primer_apellido');
        final minusculas = seguro.toLowerCase();
        return todos
            .where((e) => e.nombreCompleto.toLowerCase().contains(minusculas))
            .toList();
      }

      final filas = await _client
          .from(_tabla)
          .select()
          .or(
            'nombre.ilike.%$seguro%,'
            'primer_apellido.ilike.%$seguro%,'
            'segundo_apellido.ilike.%$seguro%',
          )
          .order('primer_apellido', ascending: true);
      return filas.map(Estudiante.fromMap).toList();
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Estudiante> insertar(Estudiante estudiante) async {
    final datos = estudiante.toMap()..remove('estudiante_id');
    try {
      final fila = await _client.from(_tabla).insert(datos).select().single();
      return Estudiante.fromMap(fila);
    } on PostgrestException catch (e) {
      throw _traducirError(e);
    }
  }

  Future<Estudiante?> actualizar(Estudiante estudiante) async {
    final id = estudiante.id;
    if (id == null) {
      throw ArgumentError('No se puede actualizar un estudiante sin ID.');
    }
    final datos = estudiante.toMap()..remove('estudiante_id');
    try {
      final fila = await _client
          .from(_tabla)
          .update(datos)
          .eq('estudiante_id', id)
          .select()
          .maybeSingle();
      return fila == null ? null : Estudiante.fromMap(fila);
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
          .eq('estudiante_id', id)
          .select('estudiante_id')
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
        'El ID del estudiante debe ser mayor que 0.',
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
      '23505' => StateError(
        'Ya existe un estudiante con ese correo electrónico.',
      ),
      '23503' => StateError(
        'No se puede eliminar el estudiante porque tiene matrículas asociadas.',
      ),
      '23514' => StateError(
        'Los datos del estudiante incumplen una regla de la base de datos: ${e.message}',
      ),
      _ => StateError('Error en estudiantes (${e.code}): ${e.message}'),
    };
  }
}
