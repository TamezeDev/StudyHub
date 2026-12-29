import 'dart:io';

import 'package:dotenv/dotenv.dart';
import 'package:supabase/supabase.dart';

class SupabaseService {
  static SupabaseClient crearCliente() {
    final env = DotEnv(includePlatformEnvironment: true);
    final archivoEnv = File('.env');

    if (archivoEnv.existsSync()) {
      env.load(['.env']);
    }

    final url = env['SUPABASE_URL']?.trim() ?? '';
    final anonKey = env['SUPABASE_ANON_KEY']?.trim() ?? '';

    if (url.isEmpty || anonKey.isEmpty) {
      throw StateError(
        'No encontrado SUPABASE_URL o SUPABASE_ANNON_KEY. '
        'Configura el archivo .env en la raíz del proyecto',
      );
    }

    return SupabaseClient(url, anonKey);
  }

  static Future<void> verificarConexion(SupabaseClient cliente) async {
    try {
      final recibidoOk = await cliente
          .from('cursos')
          .select('curso_id')
          .limit(1);
      print('Datos de prueba recibidos: $recibidoOk');
    } on AuthException catch (e) {
      throw StateError('Fallo de autenticación con Supabase: ${e.message}');
    } on PostgrestException catch (e) {
      throw StateError(
        'Error de Supabase/PostgresSQL (${e.code}: "${e.message})',
      );
    } on SocketException {
      throw StateError(
        'Sin conexión a internet o no se pudo localizar la url de Supabase',
      );
    }
  }
}
