import 'package:tamayo_ezequiel_study_hub/menu/menu_clasificacion.dart';
import 'package:tamayo_ezequiel_study_hub/menu/menu_consultas.dart';
import 'package:tamayo_ezequiel_study_hub/menu/menu_cursos.dart';
import 'package:tamayo_ezequiel_study_hub/menu/menu_estudiantes.dart';
import 'package:tamayo_ezequiel_study_hub/menu/menu_helpers.dart';
import 'package:tamayo_ezequiel_study_hub/menu/menu_matriculas.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/curso_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/estudiante_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/evaluacion_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/matricula_repository.dart';
import 'package:tamayo_ezequiel_study_hub/services/clasificacion_service.dart';
import 'package:tamayo_ezequiel_study_hub/services/estadisticas_service.dart';
import 'package:tamayo_ezequiel_study_hub/utils/consola_utils.dart';

class MenuPrincipal {
  final CursoRepository _cursoRepo;
  final EstudianteRepository _estudianteRepo;
  final MatriculaRepository _matriculaRepo;
  final EstadisticasService _estadisticasService;

  final MenuMatriculas _menuMatriculas;
  final MenuCursos _menuCursos;
  final MenuEstudiantes _menuEstudiantes;
  final MenuConsultas _menuConsultas;
  final MenuClasificacion _menuClasificacion;

  MenuPrincipal({
    required CursoRepository cursoRepo,
    required EstudianteRepository estudianteRepo,
    required MatriculaRepository matriculaRepo,
    required this._estadisticasService,
    required EvaluacionRepository evaluacionRepo,
    required ClasificacionService clasificacionService,
  }) : _cursoRepo = cursoRepo,
       _estudianteRepo = estudianteRepo,
       _matriculaRepo = matriculaRepo,
       _menuMatriculas = MenuMatriculas(
         cursoRepo: cursoRepo,
         estudianteRepo: estudianteRepo,
         matriculaRepo: matriculaRepo,
       ),
       _menuCursos = MenuCursos(cursoRepo),
       _menuEstudiantes = MenuEstudiantes(estudianteRepo),
       _menuConsultas = MenuConsultas(
         cursoRepo: cursoRepo,
         estudianteRepo: estudianteRepo,
         matriculaRepo: matriculaRepo,
       ),
       _menuClasificacion = MenuClasificacion(
         cursoRepo: cursoRepo,
         matriculaRepo: matriculaRepo,
         evaluacionRepo: evaluacionRepo,
         clasificacionService: clasificacionService,
       );

  Future<void> iniciar() async {
    while (true) {
      print('\n========================================');
      print('            STUDYHUB — INICIO');
      print('========================================');
      print('1. Panel resumen (Inicio)');
      print('2. Gestión de matrículas (CRUD)');
      print('3. Gestión de cursos (CRUD)');
      print('4. Gestión de estudiantes (CRUD)');
      print('5. Consultas avanzadas');
      print('6. Estadísticas académicas');
      print('7. Clasificación y medias ponderadas');
      print('0. Salir');

      final opcion = ConsolaUtils.leerOpcionMenu('Elige una opción', 0, 7);
      switch (opcion) {
        case 1:
          await MenuHelpers.ejecutarAccion(_mostrarPanelInicio);
        case 2:
          await _menuMatriculas.mostrar();
        case 3:
          await _menuCursos.mostrar();
        case 4:
          await _menuEstudiantes.mostrar();
        case 5:
          await _menuConsultas.mostrar();
        case 6:
          await MenuHelpers.ejecutarAccion(_mostrarEstadisticas);
        case 7:
          await _menuClasificacion.mostrar();
        case 0:
          print('Saliendo de StudyHub. ¡Hasta pronto!');
          return;
      }
    }
  }

  Future<void> _mostrarPanelInicio() async {
    final cursos = await _cursoRepo.listar();
    final estudiantes = await _estudianteRepo.listar();
    final matriculas = await _matriculaRepo.listar();

    final resumen = _estadisticasService.calcularGlobales(
      matriculas,
      totalCursos: cursos.length,
      totalEstudiantes: estudiantes.length,
    );

    final pctAprob = ConsolaUtils.formatearDecimalEs(
      resumen.porcentajeAprobadosEvaluadas,
      decimales: 0,
    );
    final media = resumen.notaMedia == null
        ? 'Sin evaluar'
        : ConsolaUtils.formatearDecimalEs(resumen.notaMedia!);

    print('\n--- Panel académico ---');
    print('  Cursos:      ${resumen.totalCursos}');
    print('  Estudiantes: ${resumen.totalEstudiantes}');
    print('  Matrículas:  ${resumen.totalMatriculas}');
    print(
      '  Aprobados:   $pctAprob% (${resumen.aprobadas}/${resumen.evaluadas} evaluadas)',
    );
    print('  Nota media:  $media');
  }

  Future<void> _mostrarEstadisticas() async {
    final cursos = await _cursoRepo.listar();
    final estudiantes = await _estudianteRepo.listar();
    final matriculas = await _matriculaRepo.listar();

    final resumen = _estadisticasService.calcularGlobales(
      matriculas,
      totalCursos: cursos.length,
      totalEstudiantes: estudiantes.length,
    );

    final media = resumen.notaMedia == null
        ? 'Sin evaluar'
        : ConsolaUtils.formatearDecimalEs(resumen.notaMedia!);
    final pctAprob = ConsolaUtils.formatearDecimalEs(
      resumen.porcentajeAprobadosEvaluadas,
      decimales: 1,
    );

    print('\n========================================');
    print('       ESTADÍSTICAS ACADÉMICAS');
    print('========================================');
    print(
      'Matrículas totales: ${resumen.totalMatriculas} (${resumen.evaluadas} evaluadas)',
    );
    print(
      'Estudiantes únicos con matrícula: ${resumen.estudiantesMatriculados}/${resumen.totalEstudiantes}',
    );
    print(
      'Cursos con matrículas: ${resumen.cursosConMatriculas}/${resumen.totalCursos}',
    );
    print('Nota media (evaluadas): $media');
    print(
      'Aprobados (sobre evaluadas): $pctAprob% (${resumen.aprobadas}/${resumen.evaluadas})',
    );

    print('\nDistribución de matrículas:');
    for (final entrada in resumen.distribucionPorEstado.entries) {
      final estado = entrada.key;
      final cantidad = entrada.value;
      final pct = resumen.porcentajePorEstado[estado] ?? 0.0;
      final pctTexto = ConsolaUtils.formatearDecimalEs(pct, decimales: 0);
      final barra = MenuHelpers.barraAscii(pct);
      print('  ${estado.padRight(9)} [$barra] $cantidad ($pctTexto%)');
    }

    print('\nDesglose por curso:');
    final porCurso = _estadisticasService.calcularPorCurso(cursos, matriculas);
    if (porCurso.isEmpty) {
      print('  No se encontraron cursos.');
    } else {
      for (final c in porCurso) {
        final mediaCurso = c.notaMedia == null
            ? '-'
            : ConsolaUtils.formatearDecimalEs(c.notaMedia!);
        print(
          '  - ${c.nombreCurso}: ${c.totalMatriculas} matr. '
          '(${c.aprobadas} aprob., ${c.suspensas} susp., ${c.activas} act.) '
          '| Media: $mediaCurso',
        );
      }
    }

    print('\nRanking de mejores matrículas evaluadas:');
    final ranking = _estadisticasService.obtenerRankingEvaluadas(matriculas);
    if (ranking.isEmpty) {
      print('  Todavía no hay matrículas evaluadas.');
    } else {
      for (var i = 0; i < ranking.length; i++) {
        final m = ranking[i];
        final alumno =
            m.estudiante?.nombreListado ?? 'Estudiante #${m.estudianteId}';
        final curso = m.curso?.nombre ?? 'Curso #${m.cursoId}';
        print('  ${i + 1}. $alumno — $curso: ${m.notaFormateada}');
      }
    }
  }
}
