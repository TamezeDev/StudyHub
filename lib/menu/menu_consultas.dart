import 'package:tamayo_ezequiel_study_hub/menu/menu_helpers.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/curso_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/estudiante_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/matricula_repository.dart';
import 'package:tamayo_ezequiel_study_hub/utils/consola_utils.dart';

class MenuConsultas {
  final CursoRepository _cursoRepo;
  final EstudianteRepository _estudianteRepo;
  final MatriculaRepository _matriculaRepo;

  MenuConsultas({
    required this._cursoRepo,
    required this._estudianteRepo,
    required this._matriculaRepo,
  });

  Future<void> mostrar() async {
    while (true) {
      print('\n--- Consultas avanzadas ---');
      print('1. Buscar por nombre (estudiante, curso o matrícula)');
      print('2. Filtrar por propiedad (estado, curso o categoría)');
      print('3. Ordenar registros (ASC / DESC)');
      print('4. Consultar registros relacionados (matrícula completa)');
      print('5. Búsqueda combinada (nombre + curso + estado + orden)');
      print('0. Volver al menú principal');

      final opcion = ConsolaUtils.leerOpcionMenu('Elige una opción', 0, 5);
      switch (opcion) {
        case 1:
          await MenuHelpers.ejecutarAccion(_buscarPorNombre);
        case 2:
          await MenuHelpers.ejecutarAccion(_filtrarPorPropiedad);
        case 3:
          await MenuHelpers.ejecutarAccion(_ordenar);
        case 4:
          await MenuHelpers.ejecutarAccion(_relacionados);
        case 5:
          await MenuHelpers.ejecutarAccion(_combinada);
        case 0:
          return;
      }
    }
  }

  Future<void> _buscarPorNombre() async {
    print('\n1. Buscar estudiantes por nombre/apellido');
    print('2. Buscar cursos por nombre');
    print('3. Buscar matrículas por nombre del estudiante');
    final tipo = ConsolaUtils.leerOpcionMenu('Elige tipo', 1, 3);
    final texto = ConsolaUtils.leerTexto('Texto a buscar');

    switch (tipo) {
      case 1:
        final res = await _estudianteRepo.buscarPorNombre(texto);
        MenuHelpers.imprimirListaEstudiantes('Resultados para "$texto"', res);
      case 2:
        final res = await _cursoRepo.buscarPorNombre(texto);
        MenuHelpers.imprimirListaCursos('Resultados para "$texto"', res);
      case 3:
        final res = await _matriculaRepo.filtrar(nombreEstudiante: texto);
        MenuHelpers.imprimirListaMatriculas('Matrículas para "$texto"', res);
    }
  }

  Future<void> _filtrarPorPropiedad() async {
    print('\n1. Matrículas por estado (Activa / Aprobado / Suspenso)');
    print('2. Matrículas por curso');
    print('3. Cursos por categoría');
    final tipo = ConsolaUtils.leerOpcionMenu('Elige filtro', 1, 3);

    switch (tipo) {
      case 1:
        final estado = MenuHelpers.elegirEstado(permitirTodos: false);
        final res = await _matriculaRepo.filtrar(estado: estado);
        MenuHelpers.imprimirListaMatriculas(
          'Matrículas en estado "$estado"',
          res,
        );
      case 2:
        final cursos = await _cursoRepo.listar();
        MenuHelpers.imprimirListaCursos('Cursos disponibles', cursos);
        final cursoId = ConsolaUtils.leerEnteroPositivo('ID del curso');
        final res = await _matriculaRepo.filtrar(cursoId: cursoId);
        MenuHelpers.imprimirListaMatriculas(
          'Matrículas del curso #$cursoId',
          res,
        );
      case 3:
        final categoria = ConsolaUtils.leerTexto(
          'Categoría (ej.: Programación)',
        );
        final res = await _cursoRepo.filtrarPorCategoria(categoria);
        MenuHelpers.imprimirListaCursos('Cursos de "$categoria"', res);
    }
  }

  Future<void> _ordenar() async {
    print('\n1. Ordenar matrículas');
    print('2. Ordenar cursos');
    final tipo = ConsolaUtils.leerOpcionMenu('Elige entidad', 1, 2);

    if (tipo == 1) {
      final orden = MenuHelpers.elegirOrdenMatriculas();
      final res = await _matriculaRepo.listar(
        ordenarPor: orden.columna,
        ascendente: orden.ascendente,
      );
      final sentido = orden.ascendente ? 'ASC' : 'DESC';
      MenuHelpers.imprimirListaMatriculas(
        'Matrículas ordenadas por ${orden.columna} ($sentido)',
        res,
      );
    } else {
      final orden = MenuHelpers.elegirOrdenCursos();
      final res = await _cursoRepo.listar(
        ordenarPor: orden.columna,
        ascendente: orden.ascendente,
      );
      final sentido = orden.ascendente ? 'ASC' : 'DESC';
      MenuHelpers.imprimirListaCursos(
        'Cursos ordenados por ${orden.columna} ($sentido)',
        res,
      );
    }
  }

  Future<void> _relacionados() async {
    final matriculas = await _matriculaRepo.listar();
    if (matriculas.isEmpty) {
      print('\nNo se encontraron resultados.');
      return;
    }

    print('\n--- Matrículas con datos de curso y estudiante ---');
    for (final m in matriculas) {
      print('\n${m.mostrarDetalle()}');
    }
  }

  Future<void> _combinada() async {
    final texto = ConsolaUtils.leerTexto(
      'Nombre/apellido estudiante (Enter = todos)',
      permitirVacio: true,
    );

    final cursos = await _cursoRepo.listar();
    MenuHelpers.imprimirListaCursos('Cursos disponibles', cursos);
    final cursoId = ConsolaUtils.leerEnteroPositivoOpcional(
      'ID de curso (Enter = todos)',
    );

    final estado = MenuHelpers.elegirEstado(permitirTodos: true);
    final orden = MenuHelpers.elegirOrdenMatriculas();

    final res = await _matriculaRepo.filtrar(
      cursoId: cursoId,
      estado: estado,
      nombreEstudiante: texto.isEmpty ? null : texto,
      ordenarPor: orden.columna,
      ascendente: orden.ascendente,
    );

    MenuHelpers.imprimirListaMatriculas('Resultados combinados', res);
  }
}
