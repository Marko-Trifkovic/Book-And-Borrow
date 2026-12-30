import 'package:flutter/widgets.dart';

import '../api/api_exception.dart';

/// Zajedničko slanje forme: lokalna provjera, pa zahtjev, pa greške sa servera ispod polja.
mixin FormSubmit<W extends StatefulWidget> on State<W> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  bool isSaving = false;
  String? formError;
  Map<String, String> serverErrors = {};

  /// Ime polja je isto kao u zahtjevu, npr. "title".
  FormFieldValidator<V> validator<V>(String field, [FormFieldValidator<V>? local]) =>
      (V? value) => local?.call(value) ?? serverErrors[field];

  /// Zatvara formu i vraća rezultat; ako zahtjev ne uspije, forma ostaje otvorena sa unesenim podacima.
  Future<void> submit<R>(Future<R> Function() send) async {
    if (isSaving) {
      return;
    }

    setState(() {
      serverErrors = {};
      formError = null;
    });
    if (!formKey.currentState!.validate()) {
      return;
    }

    setState(() => isSaving = true);
    try {
      final R result = await send();
      if (mounted) {
        Navigator.pop(context, result);
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() {
          isSaving = false;
          serverErrors = exception.fieldErrors;
          formError = exception.message;
        });
        formKey.currentState!.validate();
      }
    }
  }
}
