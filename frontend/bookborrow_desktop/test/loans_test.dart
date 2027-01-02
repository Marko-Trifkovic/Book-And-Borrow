import 'dart:convert';

import 'package:bookborrow_desktop/screens/loans/loan_history_screen.dart';
import 'package:bookborrow_desktop/screens/loans/loan_requests_screen.dart';
import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'books_test.dart' show jsonResponse;

const Map<String, Object?> pendingLoan = {
  'id': 7,
  'userId': 3,
  'userFullName': 'Lana Test',
  'userEmail': 'lana@example.com',
  'bookId': 4,
  'bookTitle': 'Ja, robot',
  'status': 'Pending',
  'requestedAt': '2026-12-16T10:00:00',
  'isOverdue': false,
  'allowedActions': ['Approve', 'Reject', 'Cancel'],
};

Future<void> pumpScreen(WidgetTester tester, Widget screen, MockClientHandler handler) async {
  final ApiClient api = http.runWithClient(() => ApiClient('http://test'), () => MockClient(handler));
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider(create: (BuildContext context) => LoanProvider(api)),
      ],
      child: MaterialApp(home: Scaffold(body: screen)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('akcije prate allowedActions, a odbijanje traži razlog i osvježava listu', (WidgetTester tester) async {
    final List<http.Request> sent = [];
    await pumpScreen(tester, const LoanRequestsScreen(), (http.Request request) async {
      if (request.method == 'PUT') {
        sent.add(request);

        return jsonResponse({...pendingLoan, 'status': 'Rejected', 'allowedActions': <String>[]});
      }

      return jsonResponse({
        'items': [if (sent.isEmpty) pendingLoan],
        'totalCount': sent.isEmpty ? 1 : 0,
      });
    });

    final Finder pickup = find.ancestor(
      of: find.byIcon(Icons.shopping_bag_outlined),
      matching: find.byType(IconButton),
    );
    expect(tester.widget<IconButton>(pickup).onPressed, isNull);
    expect(find.byTooltip('Označi preuzimanje: nije moguće u statusu "Na čekanju"'), findsOneWidget);

    await tester.tap(find.byTooltip('Odbij'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Odbij'));
    await tester.pumpAndSettle();
    expect(find.text('Razlog odbijanja je obavezan.'), findsOneWidget);
    expect(sent, isEmpty);

    await tester.enterText(find.byType(TextFormField), ' Knjiga je oštećena ');
    await tester.tap(find.text('Odbij'));
    await tester.pumpAndSettle();
    expect(sent.single.url.path, '/api/loans/7/reject');
    expect(jsonDecode(sent.single.body), {'reason': 'Knjiga je oštećena'});
    expect(find.text('Zahtjev je odbijen.'), findsOneWidget);
    expect(find.text('Nema zapisa za prikaz.'), findsOneWidget);
  });

  testWidgets('filter datuma u istoriji šalje granice lokalnog dana', (WidgetTester tester) async {
    final List<Map<String, String>> queries = [];
    await pumpScreen(tester, const LoanHistoryScreen(), (http.Request request) async {
      queries.add(request.url.queryParameters);

      return jsonResponse({'items': <Object>[], 'totalCount': 0});
    });
    expect(queries.last['isClosed'], 'true');

    for (final String label in ['Zahtjev od', 'Zahtjev do']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
    }

    final DateTime from = DateTime.parse(queries.last['requestedFrom']!).toLocal();
    final DateTime to = DateTime.parse(queries.last['requestedTo']!).toLocal();
    expect(from, DateUtils.dateOnly(DateTime.now()));
    expect(DateUtils.isSameDay(from, to), isTrue);
    expect(to.hour, 23);
  });
}
