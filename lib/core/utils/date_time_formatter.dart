import 'package:intl/intl.dart';

class DateTimeFormatter {
  const DateTimeFormatter._();

  static final DateFormat _full = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _time = DateFormat('hh:mm a');

  static String full(DateTime dateTime) => _full.format(dateTime);

  static String time(DateTime dateTime) => _time.format(dateTime);
}
