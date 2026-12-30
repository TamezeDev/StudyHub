import 'package:tamayo_ezequiel_study_hub/models/curso.dart';
import 'package:tamayo_ezequiel_study_hub/models/matricula.dart';

class ResumenEstadisticas {
  final int totalCursos;
  final int totalEstudiantes;
  final int totalMatriculas;
  final int evaluadas;
  final int aprobadas;
  final int suspensas;
  final int activas;
  final int estudiantesMatriculados;
  final int cursosConMatriculas;
  final double? notaMedia;
  final double porcentajeAprobadosEvaluadas;
  final Map<String, int> distribucionPorEstado;
  final Map<String, double> porcentajePorEstado;

  const ResumenEstadisticas({
    required this.totalCursos,
    required this.totalEstudiantes,
    required this.totalMatriculas,
    required this.evaluadas,
    required this.aprobadas,
    required this.suspensas,
    required this.activas,
    required this.estudiantesMatriculados,
    required this.cursosConMatriculas,
    required this.notaMedia,
    required this.porcentajeAprobadosEvaluadas,
    required this.distribucionPorEstado,
    required this.porcentajePorEstado,
  });
}

class EstadisticasCurso {
  final int cursoId;
  final String nombreCurso;
  final int totalMatriculas;
  final int evaluadas;
  final int aprobadas;
  final int suspensas;
  final int activas;
  final double? notaMedia;

  const EstadisticasCurso({
    required this.cursoId,
    required this.nombreCurso,
    required this.totalMatriculas,
    required this.evaluadas,
    required this.aprobadas,
    required this.suspensas,
    required this.activas,
    required this.notaMedia,
  });
}

class EstadisticasService {
  ResumenEstadisticas calcularGlobales(
    List<Matricula> matriculas, {
    int totalCursos = 0,
    int totalEstudiantes = 0,
  }) {
    final total = matriculas.length;

    final evaluadasLista = matriculas
        .where((m) => m.notaFinal != null)
        .toList();
    final notas = evaluadasLista.map((m) => m.notaFinal!).toList();

    final sumaNotas = notas.fold<double>(0.0, (acc, nota) => acc + nota);
    final notaMedia = notas.isEmpty ? null : sumaNotas / notas.length;

    final distribucion = <String, int>{
      'Aprobado': matriculas.where((m) => m.estado == 'Aprobado').length,
      'Suspenso': matriculas.where((m) => m.estado == 'Suspenso').length,
      'Activa': matriculas.where((m) => m.estado == 'Activa').length,
    };

    final porcentajes = distribucion.map(
      (estado, cantidad) =>
          MapEntry(estado, total == 0 ? 0.0 : (cantidad * 100.0) / total),
    );

    final estudiantesUnicos = matriculas.map((m) => m.estudianteId).toSet();
    final cursosUnicos = matriculas.map((m) => m.cursoId).toSet();

    final aprobadas = distribucion['Aprobado'] ?? 0;
    final evaluadas = evaluadasLista.length;

    return ResumenEstadisticas(
      totalCursos: totalCursos,
      totalEstudiantes: totalEstudiantes,
      totalMatriculas: total,
      evaluadas: evaluadas,
      aprobadas: aprobadas,
      suspensas: distribucion['Suspenso'] ?? 0,
      activas: distribucion['Activa'] ?? 0,
      estudiantesMatriculados: estudiantesUnicos.length,
      cursosConMatriculas: cursosUnicos.length,
      notaMedia: notaMedia,
      porcentajeAprobadosEvaluadas: evaluadas == 0
          ? 0.0
          : (aprobadas * 100.0) / evaluadas,
      distribucionPorEstado: distribucion,
      porcentajePorEstado: porcentajes,
    );
  }

  List<EstadisticasCurso> calcularPorCurso(
    List<Curso> cursos,
    List<Matricula> matriculas,
  ) {
    final agrupadas = <int, List<Matricula>>{};
    for (final matricula in matriculas) {
      agrupadas
          .putIfAbsent(matricula.cursoId, () => <Matricula>[])
          .add(matricula);
    }

    final resultado = cursos.map((curso) {
      final cursoId = curso.id ?? 0;
      final lista = agrupadas[cursoId] ?? const <Matricula>[];
      final notas = lista
          .where((m) => m.notaFinal != null)
          .map((m) => m.notaFinal!)
          .toList();
      final suma = notas.fold<double>(0.0, (acc, n) => acc + n);

      return EstadisticasCurso(
        cursoId: cursoId,
        nombreCurso: curso.nombre,
        totalMatriculas: lista.length,
        evaluadas: notas.length,
        aprobadas: lista.where((m) => m.estado == 'Aprobado').length,
        suspensas: lista.where((m) => m.estado == 'Suspenso').length,
        activas: lista.where((m) => m.estado == 'Activa').length,
        notaMedia: notas.isEmpty ? null : suma / notas.length,
      );
    }).toList();

    resultado.sort((a, b) {
      final porTotal = b.totalMatriculas.compareTo(a.totalMatriculas);
      if (porTotal != 0) return porTotal;
      return a.nombreCurso.toLowerCase().compareTo(b.nombreCurso.toLowerCase());
    });

    return resultado;
  }

  List<Matricula> obtenerRankingEvaluadas(
    List<Matricula> matriculas, {
    int limite = 5,
  }) {
    if (limite <= 0) return const [];
    final evaluadas = matriculas.where((m) => m.notaFinal != null).toList();
    evaluadas.sort((a, b) => b.notaFinal!.compareTo(a.notaFinal!));
    return evaluadas.take(limite).toList();
  }
}
