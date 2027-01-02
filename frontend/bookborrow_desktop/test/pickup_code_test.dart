import 'dart:convert';

import 'package:bookborrow_desktop/screens/loans/loan_requests_screen.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:material_ui/material_ui.dart';

import 'books_test.dart' show jsonResponse;
import 'loans_test.dart' show pendingLoan, pumpScreen;

void main() {
  testWidgets('kod za preuzimanje se provjerava, šalje velikim slovima, a greška servera stoji ispod polja', (
    WidgetTester tester,
  ) async {
    final List<String> codes = [];
    await pumpScreen(tester, const LoanRequestsScreen(), (http.Request request) async {
      if (request.url.path == '/api/loans/pickup-by-code') {
        final String code = (jsonDecode(request.body) as Map<String, dynamic>)['code'] as String;
        codes.add(code);
        if (code == 'ZZZZ2222') {
          return jsonResponse({
            'errors': {
              'userError': ['Član ima neplaćenu kaznu od 2.00 KM. Naplatite je prije preuzimanja.'],
            },
          }, 400);
        }

        return jsonResponse({
          ...pendingLoan,
          'status': 'Borrowed',
          'inventoryCode': 'JR-001',
          'dueDate': '2027-01-02T10:00:00',
          'allowedActions': ['Return'],
        });
      }

      return jsonResponse({'items': <Object>[], 'totalCount': 0});
    });
    await tester.pumpAndSettle();
    final Finder field = find.widgetWithText(TextField, 'Kod za preuzimanje');

    await tester.enterText(field, 'abc');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Kod ima 8 slova i brojeva, npr. K7M2Q9XA.'), findsOneWidget);
    expect(codes, isEmpty);

    await tester.enterText(field, 'k7m2q9xa');
    await tester.tap(find.text('Označi preuzimanje'));
    await tester.pumpAndSettle();
    expect(codes, ['K7M2Q9XA']);
    expect(
      find.text('Knjiga "Ja, robot" (JR-001) je preuzeta. Član: Lana Test. Rok za povrat: 02.01.2027.'),
      findsOneWidget,
    );
    expect(tester.widget<TextField>(field).controller!.text, isEmpty);

    await tester.enterText(field, 'ZZZZ2222');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    expect(find.text('Član ima neplaćenu kaznu od 2.00 KM. Naplatite je prije preuzimanja.'), findsOneWidget);
  });
}
