import 'package:flutter/widgets.dart';
import 'package:provider/provider.dart';

import '../providers/auth_provider.dart';
import 'confirm_dialog.dart';

Future<void> confirmLogout(BuildContext context) async {
  final AuthProvider auth = context.read<AuthProvider>();
  final bool confirmed = await showConfirmDialog(
    context,
    title: 'Odjava',
    message: 'Želite li se odjaviti?',
    confirmLabel: 'Odjavi se',
  );
  if (confirmed) {
    await auth.logout();
  }
}
