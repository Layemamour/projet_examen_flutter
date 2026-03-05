import 'package:intl/intl.dart';

class DateHelper {
  static final DateFormat _formatter = DateFormat('dd/MM/yyyy HH:mm');

  static String format(DateTime? value) {
    if (value == null) {
      return '--';
    }
    return _formatter.format(value.toLocal());
  }
}
