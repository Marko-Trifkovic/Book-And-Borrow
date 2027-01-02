import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../screens/books/books_screen.dart';
import '../screens/loans/active_loans_screen.dart';
import '../screens/loans/fines_screen.dart';
import '../screens/loans/loan_history_screen.dart';
import '../screens/loans/loan_requests_screen.dart';
import '../screens/reports/reports_screen.dart';
import '../screens/members/members_screen.dart';
import '../screens/news/news_screen.dart';
import '../screens/references/references_screen.dart';

class MasterScreen extends StatefulWidget {
  const MasterScreen({super.key});

  @override
  State<MasterScreen> createState() => _MasterScreenState();
}

class _MasterScreenState extends State<MasterScreen> {
  static const List<(IconData, String, Widget)> _sections = [
    (Icons.menu_book_outlined, 'Knjige', BooksScreen()),
    (Icons.inbox_outlined, 'Zahtjevi', LoanRequestsScreen()),
    (Icons.schedule, 'Aktivne posudbe', ActiveLoansScreen()),
    (Icons.history, 'Istorija', LoanHistoryScreen()),
    (Icons.payments_outlined, 'Kazne', FinesScreen()),
    (Icons.bar_chart, 'Izvještaji', ReportsScreen()),
    (Icons.people_outline, 'Članovi', MembersScreen()),
    (Icons.campaign_outlined, 'Vijesti', NewsScreen()),
    (Icons.list_alt, 'Šifarnici', ReferencesScreen()),
  ];

  int _selectedIndex = 0;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Row(
      children: [
        SizedBox(width: 240, child: _buildMenu()),
        Expanded(
          child: Padding(
            padding: const EdgeInsets.all(28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(_sections[_selectedIndex].$2, style: Theme.of(context).textTheme.headlineMedium),
                const SizedBox(height: 20),
                Expanded(child: _sections[_selectedIndex].$3),
              ],
            ),
          ),
        ),
      ],
    ),
  );

  Widget _buildMenu() {
    final User? user = context.watch<AuthProvider>().user;

    return Material(
      color: AppColors.navy,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 28, 20, 20),
            child: Text('Book & Borrow', style: headingStyle.copyWith(fontSize: 22, color: Colors.white)),
          ),
          Expanded(
            child: ListView(
              children: [
                for (final (int index, (IconData icon, String label, Widget _)) in _sections.indexed)
                  ListTile(
                    leading: Icon(icon),
                    title: Text(label),
                    iconColor: Colors.white70,
                    textColor: Colors.white70,
                    selected: index == _selectedIndex,
                    selectedColor: Colors.white,
                    selectedTileColor: Colors.white12,
                    onTap: () => setState(() => _selectedIndex = index),
                  ),
              ],
            ),
          ),
          const Divider(height: 1, color: Colors.white24),
          ListTile(
            title: Text(user?.fullName ?? '', overflow: TextOverflow.ellipsis),
            subtitle: const Text('Bibliotekar'),
            textColor: Colors.white,
            trailing: IconButton(
              tooltip: 'Odjavi se',
              color: Colors.white,
              icon: const Icon(Icons.logout),
              onPressed: () => confirmLogout(context),
            ),
          ),
        ],
      ),
    );
  }
}
