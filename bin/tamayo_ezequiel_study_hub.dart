import 'dart:io';

import 'package:supabase/supabase.dart';
import 'package:tamayo_ezequiel_study_hub/menu/menu_principal.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/curso_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/estudiante_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/evaluacion_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/matricula_repository.dart';
import 'package:tamayo_ezequiel_study_hub/services/clasificacion_service.dart';
import 'package:tamayo_ezequiel_study_hub/services/estadisticas_service.dart';
import 'package:tamayo_ezequiel_study_hub/services/supabase_service.dart';

Future<void> main(List<String> arguments) async {
  SupabaseClient? cliente;

  try {
    cliente = SupabaseService.crearCliente();
    await SupabaseService.verificarConexion(cliente);

    final menu = MenuPrincipal(
      evaluacionRepo: EvaluacionRepository(cliente),
      clasificacionService: ClasificacionService(),
      cursoRepo: CursoRepository(cliente),
      estudianteRepo: EstudianteRepository(cliente),
      matriculaRepo: MatriculaRepository(cliente),
      estadisticasService: EstadisticasService(),
    );

    await menu.iniciar();
  } on StateError catch (e) {
    stderr.writeln('Error de configuración/conexión: ${e.message}');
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
