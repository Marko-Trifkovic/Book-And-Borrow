import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';

Future<void> confirmDelete(
  BuildContext context, {
  required String name,
  required Future<void> Function() delete,
}) async {
  final bool confirmed = await showConfirmDialog(
    context,
    title: 'Brisanje',
    message: 'Želite li obrisati "$name"? Brisanje se ne može poništiti.',
    confirmLabel: 'Obriši',
    isDestructive: true,
  );
  if (!confirmed) {
    return;
  }

  try {
    await delete();
    if (context.mounted) {
      showMessage(context, '"$name" je obrisano.');
    }
  } on ApiException catch (exception) {
    if (context.mounted) {
      showError(context, exception);
    }
  }
}
