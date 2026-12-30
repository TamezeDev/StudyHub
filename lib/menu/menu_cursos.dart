import 'package:tamayo_ezequiel_study_hub/menu/menu_helpers.dart';
import 'package:tamayo_ezequiel_study_hub/models/curso.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/curso_repository.dart';
import 'package:tamayo_ezequiel_study_hub/utils/consola_utils.dart';

class MenuCursos {
  final CursoRepository _cursoRepo;

  MenuCursos(this._cursoRepo);

  Future<void> mostrar() async {
    while (true) {
      print('\n--- Gestión de cursos ---');
      print('1. Listar cursos');
      print('2. Ver detalle por ID');
      print('3. Nuevo curso');
      print('4. Editar curso');
      print('5. Eliminar curso');
      print('0. Volver al menú principal');

      final opcion = ConsolaUtils.leerOpcionMenu('Elige una opción', 0, 5);
      switch (opcion) {
        case 1:
          await MenuHelpers.ejecutarAccion(_listar);
        case 2:
          await MenuHelpers.ejecutarAccion(_verDetalle);
        case 3:
          await MenuHelpers.ejecutarAccion(_crear);
        case 4:
          await MenuHelpers.ejecutarAccion(_editar);
        case 5:
          await MenuHelpers.ejecutarAccion(_eliminar);
        case 0:
          return;
      }
    }
  }

  Future<void> _listar() async {
    final cursos = await _cursoRepo.listar();
    MenuHelpers.imprimirListaCursos('Listado de cursos', cursos);
  }

  Future<void> _verDetalle() async {
    final id = ConsolaUtils.leerEnteroPositivo('ID del curso');
    final curso = await _cursoRepo.buscarPorId(id);
    if (curso == null) {
      print('No existe ningún curso con ID $id.');
      return;
    }
    print('\n${curso.mostrarDetalle()}');
  }

  Future<void> _crear() async {
    final nombre = ConsolaUtils.leerTexto('Nombre del curso');
    final categoria = ConsolaUtils.leerTexto('Categoría');
    final horas = ConsolaUtils.leerEnteroPositivo('Horas');
    final plazas = ConsolaUtils.leerEnteroPositivo('Plazas');

    final creado = await _cursoRepo.insertar(
      Curso(nombre: nombre, categoria: categoria, horas: horas, plazas: plazas),
    );
    print('\nCurso creado correctamente.');
    print(creado.mostrarDetalle());
  }

  Future<void> _editar() async {
    final id = ConsolaUtils.leerEnteroPositivo('ID del curso a editar');
    final actual = await _cursoRepo.buscarPorId(id);
    if (actual == null) {
      print('No existe ningún curso con ID $id.');
      return;
    }

    print('\nDatos actuales:');
    print(actual.mostrarDetalle());

    final nuevoNombre = ConsolaUtils.leerTexto(
      '\nNuevo nombre (Enter = mantener "${actual.nombre}")',
      permitirVacio: true,
    );
    if (nuevoNombre.isNotEmpty) actual.nombre = nuevoNombre;

    final nuevaCategoria = ConsolaUtils.leerTexto(
      'Nueva categoría (Enter = mantener "${actual.categoria}")',
      permitirVacio: true,
    );
    if (nuevaCategoria.isNotEmpty) actual.categoria = nuevaCategoria;

    final nuevasHoras = ConsolaUtils.leerEnteroPositivoOpcional(
      'Nuevas horas (Enter = mantener ${actual.horas})',
    );
    if (nuevasHoras != null) actual.horas = nuevasHoras;

    final nuevasPlazas = ConsolaUtils.leerEnteroPositivoOpcional(
      'Nuevas plazas (Enter = mantener ${actual.plazas})',
    );
    if (nuevasPlazas != null) actual.plazas = nuevasPlazas;

    final actualizado = await _cursoRepo.actualizar(actual);
    if (actualizado == null) {
      print('No se encontró el curso al actualizar.');
      return;
    }
    print('\nCurso actualizado correctamente.');
    print(actualizado.mostrarDetalle());
  }

  Future<void> _eliminar() async {
    final id = ConsolaUtils.leerEnteroPositivo('ID del curso a eliminar');
    final actual = await _cursoRepo.buscarPorId(id);
    if (actual == null) {
      print('No existe ningún curso con ID $id.');
      return;
    }

    final confirmado = ConsolaUtils.confirmar(
      '¿Seguro que deseas eliminar el curso "${actual.nombre}"?',
    );
    if (!confirmado) {
      print('Eliminación cancelada.');
      return;
    }

    final eliminado = await _cursoRepo.eliminar(id);
    print(
      eliminado
          ? 'Curso eliminado correctamente.'
          : 'No se pudo encontrar el curso para eliminar.',
    );
  }
}
