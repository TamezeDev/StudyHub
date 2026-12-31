import 'package:tamayo_ezequiel_study_hub/menu/menu_helpers.dart';
import 'package:tamayo_ezequiel_study_hub/models/evaluacion.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/curso_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/evaluacion_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/matricula_repository.dart';
import 'package:tamayo_ezequiel_study_hub/services/clasificacion_service.dart';
import 'package:tamayo_ezequiel_study_hub/utils/consola_utils.dart';

class MenuClasificacion {
  final CursoRepository _cursoRepo;
  final MatriculaRepository _matriculaRepo;
  final EvaluacionRepository _evaluacionRepo;
  final ClasificacionService _clasificacionService;

  MenuClasificacion({
    required CursoRepository cursoRepo,
    required MatriculaRepository matriculaRepo,
    required EvaluacionRepository evaluacionRepo,
    required ClasificacionService clasificacionService,
  }) : _cursoRepo = cursoRepo,
       _matriculaRepo = matriculaRepo,
       _evaluacionRepo = evaluacionRepo,
       _clasificacionService = clasificacionService;

  Future<void> mostrar() async {
    while (true) {
      print('\n--- Clasificación y medias ponderadas ---');
      print('1. Ver clasificación ponderada (todos los cursos)');
      print('2. Ver clasificación ponderada por curso');
      print('3. Ver desglose de evaluaciones de una matrícula');
      print('4. Registrar evaluación parcial (transacción RPC)');
      print('5. Eliminar evaluación parcial (transacción RPC)');
      print('0. Volver al menú principal');

      final opcion = ConsolaUtils.leerOpcionMenu('Elige una opción', 0, 5);
      switch (opcion) {
        case 1:
          await MenuHelpers.ejecutarAccion(
            () => _mostrarClasificacion(cursoId: null),
          );
        case 2:
          await MenuHelpers.ejecutarAccion(_mostrarClasificacionPorCurso);
        case 3:
          await MenuHelpers.ejecutarAccion(_verDesgloseMatricula);
        case 4:
          await MenuHelpers.ejecutarAccion(_registrarEvaluacion);
        case 5:
          await MenuHelpers.ejecutarAccion(_eliminarEvaluacion);
        case 0:
          return;
      }
    }
  }

  Future<void> _mostrarClasificacionPorCurso() async {
    final cursos = await _cursoRepo.listar();
    MenuHelpers.imprimirListaCursos('Cursos disponibles', cursos);
    final cursoId = ConsolaUtils.leerEnteroPositivo('ID del curso');
    final curso = await _cursoRepo.buscarPorId(cursoId);
    if (curso == null) {
      print('No existe ningún curso con ID $cursoId.');
      return;
    }
    await _mostrarClasificacion(cursoId: cursoId, nombreCurso: curso.nombre);
  }

  Future<void> _mostrarClasificacion({
    int? cursoId,
    String? nombreCurso,
  }) async {
    final matriculas = await _matriculaRepo.listar();
    final evaluaciones = await _evaluacionRepo.listar();

    final resultado = _clasificacionService.calcularClasificacion(
      matriculas,
      evaluaciones,
      cursoId: cursoId,
    );
    final res = resultado.resumen;

    final filtroTxt = nombreCurso == null ? 'Todos' : nombreCurso;
    final pctTxt = ConsolaUtils.formatearDecimalEs(
      res.porcentajeAprobados,
      decimales: 0,
    );
    final mediaTxt = res.mediaGlobal == null
        ? 'Sin evaluar'
        : ConsolaUtils.formatearDecimalEs(res.mediaGlobal!, decimales: 2);

    print('\n========================================');
    print('       CLASIFICACIÓN PONDERADA');
    print('========================================');
    print('Curso:     $filtroTxt');
    print('Evaluadas: ${res.evaluadas}');
    print('Aprobados: $pctTxt% (${res.aprobadas}/${res.evaluadas})');
    print('Media:     $mediaTxt');

    print('\nRanking por media ponderada:');
    if (resultado.filas.isEmpty) {
      print('  No se encontraron matrículas para este filtro.');
      return;
    }

    var posicion = 0;
    for (final fila in resultado.filas) {
      if (fila.tieneEvaluadas) {
        posicion++;
        final media = ConsolaUtils.formatearDecimalEs(
          fila.mediaPonderada!,
          decimales: 2,
        );
        final icono = fila.estadoResumen == 'Aprobado' ? '✅' : '❌';
        print(
          '  $posicion. ${fila.nombreEstudiante.padRight(16)} | '
          '${media.padLeft(5)} | '
          '${fila.aprobadas}/${fila.evaluadas} aprob. | '
          '$icono ${fila.estadoResumen}',
        );
      } else {
        final detalleProv = fila.mediaProvisional == null
            ? '(sin evaluar)'
            : '(${ConsolaUtils.formatearDecimalEs(fila.mediaProvisional!, decimales: 2)} prov.)';
        print(
          '  —  ${fila.nombreEstudiante.padRight(16)} | '
          '${'${fila.pesoReferencia}%'.padLeft(5)} | '
          '${detalleProv.padRight(13)} | ○ Activa',
        );
      }
    }
  }

  Future<void> _verDesgloseMatricula() async {
    final matriculas = await _matriculaRepo.listar();
    MenuHelpers.imprimirListaMatriculas('Matrículas disponibles', matriculas);
    final matriculaId = ConsolaUtils.leerEnteroPositivo('ID de la matrícula');
    await _imprimirDesglose(matriculaId);
  }

  Future<void> _imprimirDesglose(int matriculaId) async {
    final matricula = await _matriculaRepo.buscarPorId(matriculaId);
    if (matricula == null) {
      print('No existe ninguna matrícula con ID $matriculaId.');
      return;
    }

    final evaluaciones = await _evaluacionRepo.listarPorMatricula(matriculaId);
    final resumen = _clasificacionService.calcularResumenMatricula(
      matricula,
      evaluaciones,
    );

    final alumno =
        matricula.estudiante?.nombreCompleto ??
        'Estudiante #${matricula.estudianteId}';
    final curso = matricula.curso?.nombre ?? 'Curso #${matricula.cursoId}';

    print('\n--- Evaluaciones de Matrícula #$matriculaId ---');
    print('Estudiante: $alumno');
    print('Curso:      $curso');

    if (evaluaciones.isEmpty) {
      print('No hay evaluaciones parciales registradas (0%).');
    } else {
      for (final ev in evaluaciones) {
        print('  ${ev.resumir()}');
      }
    }

    print(
      'Peso acumulado: ${resumen.pesoAcumulado}% '
      '(restante: ${resumen.pesoRestante}%)',
    );
    if (resumen.mediaProvisional != null) {
      print(
        'Media provisional: '
        '${ConsolaUtils.formatearDecimalEs(resumen.mediaProvisional!, decimales: 2)}',
      );
    }
    if (resumen.notaFinalPonderada != null) {
      print(
        'Nota final ponderada: '
        '${ConsolaUtils.formatearDecimalEs(resumen.notaFinalPonderada!, decimales: 2)} '
        '| Estado: ${resumen.estadoCalculado}',
      );
    } else {
      print('Estado actual: Activa (se cerrará al alcanzar el 100%).');
    }
  }

  Future<void> _registrarEvaluacion() async {
    final matriculas = await _matriculaRepo.listar();
    MenuHelpers.imprimirListaMatriculas('Matrículas disponibles', matriculas);
    final matriculaId = ConsolaUtils.leerEnteroPositivo('ID de la matrícula');

    final matricula = await _matriculaRepo.buscarPorId(matriculaId);
    if (matricula == null) {
      print('No existe ninguna matrícula con ID $matriculaId.');
      return;
    }

    final actuales = await _evaluacionRepo.listarPorMatricula(matriculaId);
    final resumenActual = _clasificacionService.calcularResumenMatricula(
      matricula,
      actuales,
    );
    print(
      '\nPeso acumulado actual: ${resumenActual.pesoAcumulado}% '
      '(disponible: ${resumenActual.pesoRestante}%)',
    );

    final concepto = ConsolaUtils.leerTexto('Concepto (ej.: Práctica 2)');
    double? nota;
    while (nota == null) {
      nota = ConsolaUtils.leerNotaOpcional('Nota (0-10)');
      if (nota == null) {
        print('Introduce una nota válida entre 0 y 10.');
      }
    }
    final peso = ConsolaUtils.leerEnteroPositivo('Peso porcentual (1-100)');
    final fecha = ConsolaUtils.leerFecha(
      'Fecha (DD/MM/AAAA o AAAA-MM-DD, Enter = hoy)',
      valorPorDefecto: DateTime.now(),
    );

    final resultado = await _evaluacionRepo.registrarConTransaccion(
      Evaluacion(
        matriculaId: matriculaId,
        concepto: concepto,
        nota: nota,
        pesoPorcentaje: peso,
        fechaEvaluacion: fecha,
      ),
    );

    if (resultado.matriculaCerrada) {
      final finalTxt = ConsolaUtils.formatearDecimalEs(
        resultado.notaFinal!,
        decimales: 2,
      );
      print(
        '\n✅ Evaluación registrada. Peso acumulado: 100%. '
        'Matrícula cerrada -> Nota final: $finalTxt | Estado: ${resultado.estado}.',
      );
    } else {
      final provTxt = resultado.mediaProvisional == null
          ? '-'
          : ConsolaUtils.formatearDecimalEs(
              resultado.mediaProvisional!,
              decimales: 2,
            );
      print(
        '\n✅ Evaluación registrada. Peso acumulado: ${resultado.pesoAcumulado}% '
        '(falta ${resultado.pesoRestante}% para cerrar la nota final). '
        'Media provisional: $provTxt.',
      );
    }
  }

  Future<void> _eliminarEvaluacion() async {
    final matriculas = await _matriculaRepo.listar();
    MenuHelpers.imprimirListaMatriculas('Matrículas disponibles', matriculas);
    final matriculaId = ConsolaUtils.leerEnteroPositivo('ID de la matrícula');

    final evaluaciones = await _evaluacionRepo.listarPorMatricula(matriculaId);
    if (evaluaciones.isEmpty) {
      print('Esa matrícula no tiene evaluaciones parciales.');
      return;
    }

    print('\nEvaluaciones registradas:');
    for (final ev in evaluaciones) {
      print('  ${ev.resumir()}');
    }

    final evalId = ConsolaUtils.leerEnteroPositivo(
      'ID de la evaluación a eliminar',
    );
    final confirmado = ConsolaUtils.confirmar(
      '¿Eliminar evaluación #$evalId? (Si la matrícula estaba cerrada volverá a Activa)',
    );
    if (!confirmado) {
      print('Eliminación cancelada.');
      return;
    }

    final resultado = await _evaluacionRepo.eliminarConTransaccion(evalId);
    final provTxt = resultado.mediaProvisional == null
        ? 'sin evaluar'
        : ConsolaUtils.formatearDecimalEs(
            resultado.mediaProvisional!,
            decimales: 2,
          );
    print(
      '\nEvaluación eliminada. Peso acumulado: ${resultado.pesoAcumulado}% '
      '(restante: ${resultado.pesoRestante}%). '
      'Media provisional: $provTxt | Estado: ${resultado.estado}.',
    );
  }
}
