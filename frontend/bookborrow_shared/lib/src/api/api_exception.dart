class ApiException implements Exception {
  final String message;

  /// Greške validacije sa servera po polju (npr. "email"), za prikaz ispod polja.
  final Map<String, String> fieldErrors;

  ApiException(this.message, {this.fieldErrors = const {}});

  factory ApiException.fromResponse(int statusCode, Object? body) {
    final Object? errors = body is Map<String, dynamic> ? body['errors'] : null;
    if (errors is! Map<String, dynamic>) {
      return ApiException(
        statusCode == 403 ? 'Nemate pravo na ovu radnju.' : 'Došlo je do greške na serveru. Pokušajte ponovo.',
      );
    }

    final Map<String, String> messages = {
      for (final MapEntry<String, dynamic> error in errors.entries)
        if (error.key.isNotEmpty)
          error.key[0].toLowerCase() + error.key.substring(1): (error.value as List<dynamic>).first as String,
    };
    final String? userError = messages.remove('userError');

    return ApiException(userError ?? 'Provjerite unesene podatke.', fieldErrors: messages);
  }

  @override
  String toString() => message;
}
