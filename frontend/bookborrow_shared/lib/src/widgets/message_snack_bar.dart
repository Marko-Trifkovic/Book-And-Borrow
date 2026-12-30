import 'package:material_ui/material_ui.dart';

import '../theme.dart';

void showMessage(BuildContext context, String message) => _show(context, message, AppColors.success);

void showError(BuildContext context, Object error) => _show(context, error.toString(), AppColors.danger);

void _show(BuildContext context, String message, Color color) {
  final double screenWidth = MediaQuery.sizeOf(context).width;
  final EdgeInsets? besidePagination = screenWidth < 1000
      ? null
      : EdgeInsets.fromLTRB(screenWidth / 2 + 250, 0, 28, 28);

  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: besidePagination,
      ),
    );
}
