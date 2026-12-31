import 'package:tamayo_ezequiel_study_hub/models/evaluacion.dart';
import 'package:tamayo_ezequiel_study_hub/models/matricula.dart';

class ResumenPonderadoMatricula {
  final Matricula matricula;
  final List<Evaluacion> evaluaciones;
  final int pesoAcumulado;
  final int pesoRestante;
  final double? mediaProvisional;
  final double? notaFinalPonderada;
  final String estadoCalculado;

  const ResumenPonderadoMatricula({
    required this.matricula,
    required this.evaluaciones,
    required this.pesoAcumulado,
    required this.pesoRestante,
    required this.mediaProvisional,
    required this.notaFinalPonderada,
    required this.estadoCalculado,
  });

  bool get estaCompleta => pesoAcumulado == 100 && notaFinalPonderada != null;
  bool get estaAprobada => estaCompleta && notaFinalPonderada! >= 5.0;
}

class FilaClasificacionEstudiante {
  final int estudianteId;
  final String nombreEstudiante;
  final int evaluadas;
  final int aprobadas;
  final int totalMatriculas;
  final double? mediaPonderada;
  final int pesoReferencia;
  final double? mediaProvisional;
  final String estadoResumen;

  const FilaClasificacionEstudiante({
    required this.estudianteId,
    required this.nombreEstudiante,
    required this.evaluadas,
    required this.aprobadas,
    required this.totalMatriculas,
    required this.mediaPonderada,
    required this.pesoReferencia,
    required this.mediaProvisional,
    required this.estadoResumen,
  });

  bool get tieneEvaluadas => evaluadas > 0 && mediaPonderada != null;
}

class ResumenClasificacion {
  final int evaluadas;
  final int aprobadas;
  final double porcentajeAprobados;
  final double? mediaGlobal;

  const ResumenClasificacion({
    required this.evaluadas,
    required this.aprobadas,
    required this.porcentajeAprobados,
    required this.mediaGlobal,
  });
}

class ResultadoClasificacion {
  final ResumenClasificacion resumen;
  final List<FilaClasificacionEstudiante> filas;

  const ResultadoClasificacion({required this.resumen, required this.filas});
}

class ClasificacionService {
  /// Calcula el acumulado de peso, media provisional y nota final de una matrícula.
  ResumenPonderadoMatricula calcularResumenMatricula(
    Matricula matricula,
    List<Evaluacion> evaluaciones,
  ) {
    final pesoAcumulado = evaluaciones.fold<int>(
      0,
      (acc, e) => acc + e.pesoPorcentaje,
    );
    final sumaPonderada = evaluaciones.fold<double>(
      0.0,
      (acc, e) => acc + (e.nota * e.pesoPorcentaje),
    );

    final mediaProvisional = pesoAcumulado == 0
        ? null
        : _redondear2(sumaPonderada / pesoAcumulado);

    final notaFinalPonderada = pesoAcumulado == 100
        ? _redondear2(sumaPonderada / 100.0)
        : null;

    final estadoCalculado = notaFinalPonderada == null
        ? 'Activa'
        : (notaFinalPonderada >= 5.0 ? 'Aprobado' : 'Suspenso');

    return ResumenPonderadoMatricula(
      matricula: matricula,
      evaluaciones: evaluaciones,
      pesoAcumulado: pesoAcumulado,
      pesoRestante: 100 - pesoAcumulado,
      mediaProvisional: mediaProvisional,
      notaFinalPonderada: notaFinalPonderada,
      estadoCalculado: estadoCalculado,
    );
  }

  /// Calcula el resumen superior y el ranking ordenado de estudiantes (global o por curso).
  ResultadoClasificacion calcularClasificacion(
    List<Matricula> matriculas,
    List<Evaluacion> evaluaciones, {
    int? cursoId,
  }) {
    final filtradas = cursoId == null
        ? matriculas
        : matriculas.where((m) => m.cursoId == cursoId).toList();

    final evalsPorMatricula = <int, List<Evaluacion>>{};
    for (final ev in evaluaciones) {
      evalsPorMatricula
          .putIfAbsent(ev.matriculaId, () => <Evaluacion>[])
          .add(ev);
    }

    final resumenes = filtradas.map((m) {
      final evs = evalsPorMatricula[m.id] ?? const <Evaluacion>[];
      return calcularResumenMatricula(m, evs);
    }).toList();

    final evaluadasGlobales = resumenes
        .where((r) => r.notaFinalPonderada != null)
        .toList();
    final aprobadasGlobales = evaluadasGlobales
        .where((r) => r.estaAprobada)
        .length;
    final sumaGlobal = evaluadasGlobales.fold<double>(
      0.0,
      (acc, r) => acc + r.notaFinalPonderada!,
    );
    final mediaGlobal = evaluadasGlobales.isEmpty
        ? null
        : _redondear2(sumaGlobal / evaluadasGlobales.length);
    final porcentajeAprobados = evaluadasGlobales.isEmpty
        ? 0.0
        : (aprobadasGlobales * 100.0) / evaluadasGlobales.length;

    final resumenGlobal = ResumenClasificacion(
      evaluadas: evaluadasGlobales.length,
      aprobadas: aprobadasGlobales,
      porcentajeAprobados: porcentajeAprobados,
      mediaGlobal: mediaGlobal,
    );

    final porEstudiante = <int, List<ResumenPonderadoMatricula>>{};
    for (final r in resumenes) {
      porEstudiante.putIfAbsent(r.matricula.estudianteId, () => []).add(r);
    }

    final filas = porEstudiante.entries.map((entry) {
      final estId = entry.key;
      final grupo = entry.value;
      final nombre =
          grupo.first.matricula.estudiante?.nombreListado ??
          'Estudiante #$estId';

      final evalsEst = grupo
          .where((r) => r.notaFinalPonderada != null)
          .toList();
      final aprobEst = evalsEst.where((r) => r.estaAprobada).length;

      if (evalsEst.isNotEmpty) {
        final suma = evalsEst.fold<double>(
          0.0,
          (acc, r) => acc + r.notaFinalPonderada!,
        );
        final media = _redondear2(suma / evalsEst.length);
        return FilaClasificacionEstudiante(
          estudianteId: estId,
          nombreEstudiante: nombre,
          evaluadas: evalsEst.length,
          aprobadas: aprobEst,
          totalMatriculas: grupo.length,
          mediaPonderada: media,
          pesoReferencia: 100,
          mediaProvisional: null,
          estadoResumen: media >= 5.0 ? 'Aprobado' : 'Suspenso',
        );
      }

      final parcialesActivos = grupo.expand((r) => r.evaluaciones).toList();
      final pesoActivas = grupo.fold<int>(0, (acc, r) => acc + r.pesoAcumulado);
      final pesoRef = grupo.isEmpty ? 0 : (pesoActivas / grupo.length).round();

      double? mediaProv;
      if (parcialesActivos.isNotEmpty) {
        final pesoSuma = parcialesActivos.fold<int>(
          0,
          (acc, e) => acc + e.pesoPorcentaje,
        );
        final notaPondSuma = parcialesActivos.fold<double>(
          0.0,
          (acc, e) => acc + (e.nota * e.pesoPorcentaje),
        );
        if (pesoSuma > 0) {
          mediaProv = _redondear2(notaPondSuma / pesoSuma);
        }
      }

      return FilaClasificacionEstudiante(
        estudianteId: estId,
        nombreEstudiante: nombre,
        evaluadas: 0,
        aprobadas: 0,
        totalMatriculas: grupo.length,
        mediaPonderada: null,
        pesoReferencia: pesoRef,
        mediaProvisional: mediaProv,
        estadoResumen: 'Activa',
      );
    }).toList();

    filas.sort((a, b) {
      if (a.tieneEvaluadas != b.tieneEvaluadas) {
        return a.tieneEvaluadas ? -1 : 1;
      }
      if (a.tieneEvaluadas && b.tieneEvaluadas) {
        final cmpMedia = b.mediaPonderada!.compareTo(a.mediaPonderada!);
        if (cmpMedia != 0) return cmpMedia;
        final cmpAprob = b.aprobadas.compareTo(a.aprobadas);
        if (cmpAprob != 0) return cmpAprob;
        return a.nombreEstudiante.toLowerCase().compareTo(
          b.nombreEstudiante.toLowerCase(),
        );
      }
      final cmpPeso = b.pesoReferencia.compareTo(a.pesoReferencia);
      if (cmpPeso != 0) return cmpPeso;
      final cmpProv = (b.mediaProvisional ?? -1).compareTo(
        a.mediaProvisional ?? -1,
      );
      if (cmpProv != 0) return cmpProv;
      return a.nombreEstudiante.toLowerCase().compareTo(
        b.nombreEstudiante.toLowerCase(),
      );
    });

    return ResultadoClasificacion(resumen: resumenGlobal, filas: filas);
  }

  double _redondear2(double valor) => double.parse(valor.toStringAsFixed(2));
}
