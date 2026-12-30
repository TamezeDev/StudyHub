import 'package:tamayo_ezequiel_study_hub/menu/menu_helpers.dart';
import 'package:tamayo_ezequiel_study_hub/models/entidad_academica.dart';
import 'package:tamayo_ezequiel_study_hub/models/matricula.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/curso_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/estudiante_repository.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/matricula_repository.dart';
import 'package:tamayo_ezequiel_study_hub/utils/consola_utils.dart';

class MenuMatriculas {
  final CursoRepository _cursoRepo;
  final EstudianteRepository _estudianteRepo;
  final MatriculaRepository _matriculaRepo;

  MenuMatriculas({
    required this._cursoRepo,
    required this._estudianteRepo,
    required this._matriculaRepo,
  });

  Future<void> mostrar() async {
    while (true) {
      print('\n--- Gestión de matrículas ---');
      print('1. Listar matrículas');
      print('2. Ver detalle por ID');
      print('3. Nueva matrícula');
      print('4. Editar matrícula / calificar');
      print('5. Eliminar matrícula');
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
    final matriculas = await _matriculaRepo.listar();
    MenuHelpers.imprimirListaMatriculas('Listado de matrículas', matriculas);
  }

  Future<void> _verDetalle() async {
    final id = ConsolaUtils.leerEnteroPositivo('ID de la matrícula');
    final matricula = await _matriculaRepo.buscarPorId(id);
    if (matricula == null) {
      print('No existe ninguna matrícula con ID $id.');
      return;
    }
    print('\n${matricula.mostrarDetalle()}');
  }

  Future<void> _crear() async {
    final cursos = await _cursoRepo.listar();
    final estudiantes = await _estudianteRepo.listar();

    if (cursos.isEmpty || estudiantes.isEmpty) {
      print('Necesitas al menos un curso y un estudiante para matricular.');
      return;
    }

    MenuHelpers.imprimirListaCursos('Cursos disponibles', cursos);
    final cursoId = ConsolaUtils.leerEnteroPositivo('ID del curso');

    MenuHelpers.imprimirListaEstudiantes(
      'Estudiantes disponibles',
      estudiantes,
    );
    final estudianteId = ConsolaUtils.leerEnteroPositivo('ID del estudiante');

    final fecha = ConsolaUtils.leerFecha(
      'Fecha de matrícula (DD/MM/AAAA o AAAA-MM-DD, Enter = hoy)',
      valorPorDefecto: DateTime.now(),
    );
    final nota = ConsolaUtils.leerNotaOpcional(
      'Nota final 0-10 (Enter = dejar Activa sin nota)',
    );
    final estado = nota == null
        ? 'Activa'
        : (nota >= 5 ? 'Aprobado' : 'Suspenso');

    final creada = await _matriculaRepo.insertar(
      Matricula(
        cursoId: cursoId,
        estudianteId: estudianteId,
        fechaMatricula: fecha,
        notaFinal: nota,
        estado: estado,
      ),
    );
    print('\nRegistro guardado correctamente.');
    print(creada.mostrarDetalle());
  }

  Future<void> _editar() async {
    final id = ConsolaUtils.leerEnteroPositivo('ID de la matrícula a editar');
    final actual = await _matriculaRepo.buscarPorId(id);
    if (actual == null) {
      print('No existe ninguna matrícula con ID $id.');
      return;
    }

    print('\nDatos actuales:');
    print(actual.mostrarDetalle());

    final fechaActual = EntidadAcademica.formatearFechaEs(
      actual.fechaMatricula,
    );
    actual.fechaMatricula = ConsolaUtils.leerFecha(
      '\nNueva fecha (Enter = mantener $fechaActual)',
      valorPorDefecto: actual.fechaMatricula,
    );

    print('\nEstado / calificación:');
    print(
      '  1. Mantener actual (${actual.estado}, nota: ${actual.notaFormateada})',
    );
    print('  2. Calificar / actualizar nota (0-10)');
    print('  3. Dejar Activa (sin nota)');
    final accionNota = ConsolaUtils.leerOpcionMenu('Opción', 1, 3);

    if (accionNota == 2) {
      double? nota;
      while (nota == null) {
        nota = ConsolaUtils.leerNotaOpcional('Nueva nota final (0-10)');
        if (nota == null) {
          print('Introduce una nota entre 0 y 10.');
        }
      }
      actual.calificar(nota);
    } else if (accionNota == 3) {
      actual.dejarActiva();
    }

    final actualizada = await _matriculaRepo.actualizar(actual);
    if (actualizada == null) {
      print('No se encontró la matrícula al actualizar.');
      return;
    }
    print('\nRegistro actualizado correctamente.');
    print(actualizada.mostrarDetalle());
  }

  Future<void> _eliminar() async {
    final id = ConsolaUtils.leerEnteroPositivo('ID de la matrícula a eliminar');
    final actual = await _matriculaRepo.buscarPorId(id);
    if (actual == null) {
      print('No existe ninguna matrícula con ID $id.');
      return;
    }

    final nombre =
        actual.estudiante?.nombreCompleto ??
        'Estudiante #${actual.estudianteId}';
    final confirmado = ConsolaUtils.confirmar(
      '¿Seguro que deseas eliminar la matrícula #$id de $nombre?',
    );
    if (!confirmado) {
      print('Eliminación cancelada.');
      return;
    }

    final eliminada = await _matriculaRepo.eliminar(id);
    print(
      eliminada
          ? 'Matrícula eliminada correctamente.'
          : 'No se pudo encontrar la matrícula para eliminar.',
    );
  }
}
