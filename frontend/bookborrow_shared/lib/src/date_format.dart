String formatDate(DateTime date) => '${_twoDigits(date.day)}.${_twoDigits(date.month)}.${date.year}.';

String formatDateTime(DateTime date) => '${formatDate(date)} ${_twoDigits(date.hour)}:${_twoDigits(date.minute)}';

String _twoDigits(int number) => number.toString().padLeft(2, '0');

String startOfDayUtc(DateTime date) => DateTime(date.year, date.month, date.day).toUtc().toIso8601String();

String endOfDayUtc(DateTime date) =>
    DateTime(date.year, date.month, date.day, 23, 59, 59, 999).toUtc().toIso8601String();

String formatMoney(double amount) => '${amount.toStringAsFixed(2).replaceAll('.', ',')} KM';
