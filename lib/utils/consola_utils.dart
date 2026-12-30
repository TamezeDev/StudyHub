import 'dart:io';

class ConsolaUtils {
  static String _leerLinea() {
    final entrada = stdin.readLineSync();
    if (entrada == null) {
      throw StateError('Se cerró la entrada estándar de la consola.');
    }
    return entrada.trim();
  }

  static String leerTexto(String mensaje, {bool permitirVacio = false}) {
    while (true) {
      stdout.write('$mensaje: ');
      final texto = _leerLinea();
      if (texto.isNotEmpty || permitirVacio) return texto;
      print('El valor no puede estar vacío.');
    }
  }

  static int leerOpcionMenu(String mensaje, int min, int max) {
    while (true) {
      stdout.write('$mensaje ($min-$max): ');
      final numero = int.tryParse(_leerLinea());
      if (numero != null && numero >= min && numero <= max) return numero;
      print('Introduce un número entero entre $min y $max.');
    }
  }

  static int leerEnteroPositivo(String mensaje) {
    while (true) {
      stdout.write('$mensaje: ');
      final numero = int.tryParse(_leerLinea());
      if (numero != null && numero > 0) return numero;
      print('Introduce un número entero mayor que 0.');
    }
  }

  static int? leerEnteroPositivoOpcional(String mensaje) {
    while (true) {
      stdout.write('$mensaje: ');
      final texto = _leerLinea();
      if (texto.isEmpty) return null;
      final numero = int.tryParse(texto);
      if (numero != null && numero > 0) return numero;
      print('Introduce un número entero mayor que 0 o deja vacío.');
    }
  }

  static double? leerNotaOpcional(String mensaje) {
    while (true) {
      stdout.write('$mensaje: ');
      final texto = _leerLinea();
      if (texto.isEmpty) return null;
      final nota = double.tryParse(texto.replaceAll(',', '.'));
      if (nota != null && nota.isFinite && nota >= 0 && nota <= 10) {
        return double.parse(nota.toStringAsFixed(2));
      }
      print('Introduce una nota válida entre 0 y 10 (o deja vacío).');
    }
  }

  static DateTime leerFecha(String mensaje, {DateTime? valorPorDefecto}) {
    final patronEs = RegExp(r'^(\d{2})/(\d{2})/(\d{4})$');
    final patronIso = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$');

    while (true) {
      stdout.write('$mensaje: ');
      final texto = _leerLinea();
      if (texto.isEmpty && valorPorDefecto != null) return valorPorDefecto;

      int? dia;
      int? mes;
      int? anio;

      final matchEs = patronEs.firstMatch(texto);
      final matchIso = patronIso.firstMatch(texto);

      if (matchEs != null) {
        dia = int.parse(matchEs.group(1)!);
        mes = int.parse(matchEs.group(2)!);
        anio = int.parse(matchEs.group(3)!);
      } else if (matchIso != null) {
        anio = int.parse(matchIso.group(1)!);
        mes = int.parse(matchIso.group(2)!);
        dia = int.parse(matchIso.group(3)!);
      }

      if (dia != null && mes != null && anio != null) {
        final fecha = DateTime(anio, mes, dia);
        if (fecha.year == anio && fecha.month == mes && fecha.day == dia) {
          return fecha;
        }
      }

      print('Fecha inválida. Usa DD/MM/AAAA o AAAA-MM-DD (ej.: 12/01/2026).');
    }
  }

  static bool confirmar(String mensaje) {
    while (true) {
      stdout.write('$mensaje (s/n): ');
      final respuesta = _leerLinea().toLowerCase();
      if (respuesta == 's' || respuesta == 'si' || respuesta == 'sí') {
        return true;
      }
      if (respuesta == 'n' || respuesta == 'no') {
        return false;
      }
      print('Responde con "s" o "n".');
    }
  }

  static void pausar() {
    stdout.write('\nPulsa Enter para continuar...');
    stdin.readLineSync();
  }

  static String formatearDecimalEs(double valor, {int decimales = 1}) {
    return valor.toStringAsFixed(decimales).replaceAll('.', ',');
  }
}
