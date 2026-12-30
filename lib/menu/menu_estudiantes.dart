import 'package:tamayo_ezequiel_study_hub/menu/menu_helpers.dart';
import 'package:tamayo_ezequiel_study_hub/models/entidad_academica.dart';
import 'package:tamayo_ezequiel_study_hub/models/estudiante.dart';
import 'package:tamayo_ezequiel_study_hub/repositories/estudiante_repository.dart';
import 'package:tamayo_ezequiel_study_hub/utils/consola_utils.dart';

class MenuEstudiantes {
  final EstudianteRepository _estudianteRepo;

  MenuEstudiantes(this._estudianteRepo);

  Future<void> mostrar() async {
    while (true) {
      print('\n--- Gestión de estudiantes ---');
      print('1. Listar estudiantes');
      print('2. Ver detalle por ID');
      print('3. Nuevo estudiante');
      print('4. Editar estudiante');
      print('5. Eliminar estudiante');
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
    final estudiantes = await _estudianteRepo.listar();
    MenuHelpers.imprimirListaEstudiantes('Listado de estudiantes', estudiantes);
  }

  Future<void> _verDetalle() async {
    final id = ConsolaUtils.leerEnteroPositivo('ID del estudiante');
    final estudiante = await _estudianteRepo.buscarPorId(id);
    if (estudiante == null) {
      print('No existe ningún estudiante con ID $id.');
      return;
    }
    print('\n${estudiante.mostrarDetalle()}');
  }

  Future<void> _crear() async {
    final nombre = ConsolaUtils.leerTexto('Nombre');
    final primerApellido = ConsolaUtils.leerTexto('Primer apellido');
    final segundoTexto = ConsolaUtils.leerTexto(
      'Segundo apellido (opcional, Enter = omitir)',
      permitirVacio: true,
    );
    final email = ConsolaUtils.leerTexto('Email');
    final fechaAlta = ConsolaUtils.leerFecha(
      'Fecha de alta (DD/MM/AAAA o AAAA-MM-DD, Enter = hoy)',
      valorPorDefecto: DateTime.now(),
    );

    final creado = await _estudianteRepo.insertar(
      Estudiante(
        nombre: nombre,
        primerApellido: primerApellido,
        segundoApellido: segundoTexto.isEmpty ? null : segundoTexto,
        email: email,
        fechaAlta: fechaAlta,
      ),
    );
    print('\nEstudiante creado correctamente.');
    print(creado.mostrarDetalle());
  }

  Future<void> _editar() async {
    final id = ConsolaUtils.leerEnteroPositivo('ID del estudiante a editar');
    final actual = await _estudianteRepo.buscarPorId(id);
    if (actual == null) {
      print('No existe ningún estudiante con ID $id.');
      return;
    }

    print('\nDatos actuales:');
    print(actual.mostrarDetalle());

    final nuevoNombre = ConsolaUtils.leerTexto(
      '\nNuevo nombre (Enter = mantener "${actual.nombre}")',
      permitirVacio: true,
    );
    if (nuevoNombre.isNotEmpty) actual.nombre = nuevoNombre;

    final nuevoPrimer = ConsolaUtils.leerTexto(
      'Nuevo primer apellido (Enter = mantener "${actual.primerApellido}")',
      permitirVacio: true,
    );
    if (nuevoPrimer.isNotEmpty) actual.primerApellido = nuevoPrimer;

    final segundoActual = actual.segundoApellido ?? 'sin especificar';
    final nuevoSegundo = ConsolaUtils.leerTexto(
      'Nuevo segundo apellido (Enter = mantener "$segundoActual", "-" = borrar)',
      permitirVacio: true,
    );
    if (nuevoSegundo == '-') {
      actual.segundoApellido = null;
    } else if (nuevoSegundo.isNotEmpty) {
      actual.segundoApellido = nuevoSegundo;
    }

    final nuevoEmail = ConsolaUtils.leerTexto(
      'Nuevo email (Enter = mantener "${actual.email}")',
      permitirVacio: true,
    );
    if (nuevoEmail.isNotEmpty) actual.email = nuevoEmail;

    final fechaActual = EntidadAcademica.formatearFechaEs(actual.fechaAlta);
    actual.fechaAlta = ConsolaUtils.leerFecha(
      'Nueva fecha de alta (Enter = mantener $fechaActual)',
      valorPorDefecto: actual.fechaAlta,
    );

    final actualizado = await _estudianteRepo.actualizar(actual);
    if (actualizado == null) {
      print('No se encontró el estudiante al actualizar.');
      return;
    }
    print('\nEstudiante actualizado correctamente.');
    print(actualizado.mostrarDetalle());
  }

  Future<void> _eliminar() async {
    final id = ConsolaUtils.leerEnteroPositivo('ID del estudiante a eliminar');
    final actual = await _estudianteRepo.buscarPorId(id);
    if (actual == null) {
      print('No existe ningún estudiante con ID $id.');
      return;
    }

    final confirmado = ConsolaUtils.confirmar(
      '¿Seguro que deseas eliminar a "${actual.nombreCompleto}"?',
    );
    if (!confirmado) {
      print('Eliminación cancelada.');
      return;
    }

    final eliminado = await _estudianteRepo.eliminar(id);
    print(
      eliminado
          ? 'Estudiante eliminado correctamente.'
          : 'No se pudo encontrar el estudiante para eliminar.',
    );
  }
}
