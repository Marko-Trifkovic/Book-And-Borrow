abstract final class Validators {
  static String? Function(String?) required(String message) =>
      (String? value) => value == null || value.trim().isEmpty ? message : null;

  static String? Function(String?) integer({required int min, required int max, required String message}) =>
      (String? value) {
        final int? number = int.tryParse(value ?? '');

        return number == null || number < min || number > max ? message : null;
      };

  static String? email(String? value) {
    final String text = value?.trim() ?? '';
    if (text.isEmpty) {
      return 'E-mail je obavezan.';
    }

    return RegExp(r'^[^@]+@[^@]+$').hasMatch(text) ? null : 'Unesite e-mail u formatu ime@primjer.com.';
  }

  static String? phone(String? value) {
    final String text = value?.trim() ?? '';

    return text.isEmpty || RegExp(r'^[0-9 +\-().]+$').hasMatch(text)
        ? null
        : 'Broj telefona može sadržavati cifre, razmake i znakove + - ( ), npr. +387 61 123 456.';
  }

  static String normalizeIsbn(String value) => value.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

  static String? isbn(String? value) {
    final String text = normalizeIsbn(value ?? '');

    return text.isEmpty || RegExp(r'^(\d{9}[\dX]|\d{13})$').hasMatch(text)
        ? null
        : 'ISBN ima 10 ili 13 cifara, npr. 978-9958-23-001-5.';
  }

  static String? password(String? value) => (value ?? '').length < 6 ? 'Lozinka mora imati najmanje 6 znakova.' : null;
}
