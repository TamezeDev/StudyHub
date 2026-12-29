import 'dart:io';

import 'package:supabase/supabase.dart';
import 'package:tamayo_ezequiel_study_hub/services/supabase_service.dart';

Future<void> main(List<String> arguments) async {
  SupabaseClient? cliente;
  print('Prueba de conexión con Supabase');

  try {
    cliente = SupabaseService.crearCliente();
    await SupabaseService.verificarConexion(cliente);
  } on StateError catch (e) {
    stderr.writeln(e.message);
    exitCode = 1;
  } on AuthException catch (e) {
    stderr.writeln('Error de autenticación: ${e.message}');
    exitCode = 1;
  } on PostgrestException catch (e) {
    stderr.writeln('Error de PostgreSQL/Supabase (${e.code}): ${e.message}');
    exitCode = 1;
  } on SocketException {
    stderr.writeln('Error de red: no se pudo conectar con Supabase.');
    exitCode = 1;
  } catch (e) {
    stderr.writeln('Error inesperado: $e');
    exitCode = 1;
  } finally {
    await cliente?.dispose();
  }
}
