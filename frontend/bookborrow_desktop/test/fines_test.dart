import 'package:bookborrow_desktop/screens/loans/fines_screen.dart';
import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'books_test.dart' show jsonResponse;

Map<String, Object?> fine(int id, String? paidAt) => {
  'id': id,
  'loanId': 20 + id,
  'userId': 7,
  'userFullName': 'Tarik Hodžić',
  'bookTitle': id == 1 ? 'Hobit' : 'Tvrđava',
  'dueDate': '2026-12-01T10:00:00',
  'returnedAt': '2026-12-05T12:00:00',
  'daysLate': 4,
  'amount': 2.0,
  'createdAt': '2026-12-05T12:00:00',
  'paidAt': paidAt,
};

void main() {
  testWidgets('kazne se filtriraju, naplata traži potvrdu, a greška servera se prikaže', (WidgetTester tester) async {
    final List<String> calls = [];
    final ApiClient api = http.runWithClient(
      () => ApiClient('http://test'),
      () => MockClient((http.Request request) async {
        if (request.method == 'PUT') {
          calls.add('PUT ${request.url.path}');
          if (request.url.path == '/api/fines/2/pay') {
            return jsonResponse({
              'errors': {
                'userError': ['Kazna je već naplaćena 05.12.2026.'],
              },
            }, 400);
          }

          return jsonResponse(fine(1, '2026-12-19T10:00:00'));
        }
        calls.add('GET isPaid=${request.url.queryParameters['isPaid']}');

        return jsonResponse({
          'items': [fine(1, null), fine(2, null)],
          'totalCount': 2,
        });
      }),
    );
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (BuildContext context) => FineProvider(api),
        child: const MaterialApp(home: Scaffold(body: FinesScreen())),
      ),
    );
    await tester.pumpAndSettle();

    expect(calls, ['GET isPaid=false']);
    expect(find.text('Hobit'), findsOneWidget);
    expect(find.text('2,00 KM'), findsNWidgets(2));

    await tester.tap(find.text('Neplaćene'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sve kazne').last);
    await tester.pumpAndSettle();
    expect(calls.last, 'GET isPaid=null');

    await tester.tap(find.byTooltip('Naplati').first);
    await tester.pumpAndSettle();
    expect(find.textContaining('Iznos: 2,00 KM'), findsOneWidget);
    await tester.tap(find.text('Odustani'));
    await tester.pumpAndSettle();
    expect(calls.where((String call) => call.startsWith('PUT')), isEmpty);

    await tester.tap(find.byTooltip('Naplati').first);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Naplati'));
    await tester.pumpAndSettle();
    expect(calls, contains('PUT /api/fines/1/pay'));
    expect(find.text('Kazna je naplaćena.'), findsOneWidget);

    await tester.tap(find.byTooltip('Naplati').last);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Naplati'));
    await tester.pumpAndSettle();
    expect(find.text('Kazna je već naplaćena 05.12.2026.'), findsOneWidget);
  });
}
