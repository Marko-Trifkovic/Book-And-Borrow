import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';

import 'layouts/master_screen.dart';

void main() {
  runApp(
    const BookBorrowApp(
      apiBaseUrl: String.fromEnvironment('API_BASE_URL', defaultValue: 'http://localhost:5280'),
      subtitle: 'Aplikacija za bibliotekare',
      requiredRole: 'Admin',
      wrongRoleMessage: 'Desktop aplikacija je samo za bibliotekare. Članovi koriste mobilnu aplikaciju.',
      home: MasterScreen(),
    ),
  );
}
