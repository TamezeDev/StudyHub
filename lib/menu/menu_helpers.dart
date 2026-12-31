import 'dart:io';

import 'package:tamayo_ezequiel_study_hub/models/curso.dart';
import 'package:tamayo_ezequiel_study_hub/models/estudiante.dart';
import 'package:tamayo_ezequiel_study_hub/models/matricula.dart';
import 'package:tamayo_ezequiel_study_hub/utils/consola_utils.dart';
import 'package:tamayo_ezequiel_study_hub/utils/ponderacion_exception.dart';

class MenuHelpers {
  static Future<void> ejecutarAccion(Future<void> Function() accion) async {
    try {
      await accion();
    } on ArgumentError catch (e) {
      print('\nDato inválido: ${e.message}');
    } on FormatException catch (e) {
      print('\nFormato inválido: ${e.message}');
    } on PonderacionException catch (e) {
      print('\nRegla de ponderación incumplida: ${e.mensaje}');
    } on StateError catch (e) {
      print('\nOperación no completada: ${e.message}');
    } on SocketException {
      print('\nError de conexión: no se pudo contactar con Supabase.');
    } catch (e) {
      print('\nError inesperado: $e');
    }
    ConsolaUtils.pausar();
  }

  static String? elegirEstado({required bool permitirTodos}) {
    print('\nEstado:');
    if (permitirTodos) print('  0. Todos');
    print('  1. Activa');
    print('  2. Aprobado');
    print('  3. Suspenso');
    final min = permitirTodos ? 0 : 1;
    final op = ConsolaUtils.leerOpcionMenu('Elige estado', min, 3);
    return switch (op) {
      1 => 'Activa',
      2 => 'Aprobado',
      3 => 'Suspenso',
      _ => null,
    };
  }

  static ({String columna, bool ascendente}) elegirOrdenMatriculas() {
    print('\nOrdenar matrículas por:');
    print('  1. Fecha de matrícula');
    print('  2. Nota final');
    print('  3. Estado');
    print('  4. ID de matrícula');
    final colOp = ConsolaUtils.leerOpcionMenu('Columna', 1, 4);
    final columna = switch (colOp) {
      2 => 'nota_final',
      3 => 'estado',
      4 => 'matricula_id',
      _ => 'fecha_matricula',
    };
    return (columna: columna, ascendente: _elegirSentidoOrden());
  }

  static ({String columna, bool ascendente}) elegirOrdenCursos() {
    print('\nOrdenar cursos por:');
    print('  1. Nombre');
    print('  2. Categoría');
    print('  3. Horas');
    print('  4. Plazas');
    final colOp = ConsolaUtils.leerOpcionMenu('Columna', 1, 4);
    final columna = switch (colOp) {
      2 => 'categoria',
      3 => 'horas',
      4 => 'plazas',
      _ => 'nombre',
    };
    return (columna: columna, ascendente: _elegirSentidoOrden());
  }

  static bool _elegirSentidoOrden() {
    print('Sentido: 1. Ascendente (ASC) | 2. Descendente (DESC)');
    return ConsolaUtils.leerOpcionMenu('Elige sentido', 1, 2) == 1;
  }

  static String barraAscii(double porcentaje) {
    final llenos = (porcentaje / 5).round().clamp(0, 20);
    final vacios = 20 - llenos;
    return '${'#' * llenos}${'-' * vacios}';
  }

  static void imprimirListaMatriculas(String titulo, List<Matricula> lista) {
    print('\n--- $titulo (${lista.length}) ---');
    if (lista.isEmpty) {
      print('No se encontraron resultados.');
      return;
    }
    for (final m in lista) {
      final curso = m.curso?.nombre ?? 'Curso #${m.cursoId}';
      print('  ${m.resumir()} | $curso');
    }
  }

  static void imprimirListaCursos(String titulo, List<Curso> lista) {
    print('\n--- $titulo (${lista.length}) ---');
    if (lista.isEmpty) {
      print('No se encontraron resultados.');
      return;
    }
    for (final c in lista) {
      print('  ${c.resumir()} · ${c.plazas} plazas');
    }
  }

  static void imprimirListaEstudiantes(String titulo, List<Estudiante> lista) {
    print('\n--- $titulo (${lista.length}) ---');
    if (lista.isEmpty) {
      print('No se encontraron resultados.');
      return;
    }
    for (final e in lista) {
      print('  ${e.resumir()}');
    }
  }
}
