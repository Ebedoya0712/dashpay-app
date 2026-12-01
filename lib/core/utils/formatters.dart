import 'package:intl/intl.dart';

abstract final class Formatters {
  static final NumberFormat _number = NumberFormat('#,##0.00', 'es_VE');
  static final NumberFormat _integer = NumberFormat('#,##0', 'es_VE');
  static final DateFormat _date = DateFormat('dd/MM/yyyy');
  static final DateFormat _time = DateFormat('HH:mm');
  static final DateFormat _dateTime = DateFormat('dd/MM/yyyy HH:mm');

  static String usd(double value) => '\$ ${_number.format(value)}';
  static String ves(double value) => 'Bs. ${_number.format(value)}';
  static String number(double value) => _number.format(value);
  static String integer(num value) => _integer.format(value);
  static String date(DateTime value) => _date.format(value.toLocal());
  static String time(DateTime value) => _time.format(value.toLocal());
  static String dateTime(DateTime value) => _dateTime.format(value.toLocal());

  static String rate(double value) => 'Bs. ${_number.format(value)} / USD';

  static String countdown(DateTime? expiresAt) {
    if (expiresAt == null) return '--:--';
    final remaining = expiresAt.difference(DateTime.now());
    if (remaining.isNegative) return 'EXPIRADO';
    final minutes = remaining.inMinutes.remainder(60).toString().padLeft(2, '0');
    final seconds = remaining.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }
}
