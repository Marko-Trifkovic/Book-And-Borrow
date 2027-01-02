import 'dart:convert';

import 'package:bookborrow_desktop/screens/members/members_screen.dart';
import 'package:bookborrow_desktop/screens/news/news_form.dart';
import 'package:bookborrow_desktop/screens/reports/reports_screen.dart';
import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'books_test.dart' show jsonResponse;

Future<void> pumpScreen(WidgetTester tester, Widget screen, MockClientHandler handler) async {
  final ApiClient api = http.runWithClient(() => ApiClient('http://test'), () => MockClient(handler));
  tester.view.physicalSize = const Size(1280, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: api),
        ChangeNotifierProvider(create: (BuildContext context) => UserProvider(api)),
        ChangeNotifierProvider(create: (BuildContext context) => NewsProvider(api)),
      ],
      child: MaterialApp(home: Scaffold(body: screen)),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('izvještaj šalje period i prikazuje kartice i grafikone', (WidgetTester tester) async {
    Map<String, String>? query;
    await pumpScreen(tester, const ReportsScreen(), (http.Request request) async {
      query = request.url.queryParameters;

      return jsonResponse({
        'totalLoans': 12,
        'returnedLoans': 9,
        'averageLoanDays': 10.5,
        'overduePercentage': 8.3,
        'collectedFines': 12.5,
        'mostBorrowedBooks': [
          {'title': 'Hobit', 'authorName': 'J. R. R. Tolkien', 'loanCount': 3},
        ],
        'loansByMonth': [
          {'year': 2026, 'month': 11, 'loanCount': 5, 'overdueCount': 1},
          {'year': 2026, 'month': 12, 'loanCount': 7, 'overdueCount': 0},
        ],
      });
    });

    final DateTime now = DateTime.now();
    expect(
      query?['dateTo'],
      '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}',
    );
    expect(query?['dateFrom'], endsWith('-01'));
    expect(find.text('12'), findsOneWidget);
    expect(find.text('10.5 dana'), findsOneWidget);
    expect(find.text('8.3%'), findsOneWidget);
    expect(find.text('12,50 KM'), findsOneWidget);
    expect(find.text('Hobit'), findsOneWidget);
    expect(find.text('dec'), findsOneWidget);
    expect(find.byTooltip('Ukloni datum'), findsNothing);
  });

  testWidgets('lista članova traži samo članove, a deaktivacija traži potvrdu', (WidgetTester tester) async {
    final List<http.Request> requests = [];
    bool isActive = true;
    await pumpScreen(tester, const MembersScreen(), (http.Request request) async {
      requests.add(request);
      final Map<String, Object?> user = {
        'id': 4,
        'firstName': 'Lana',
        'lastName': 'Jukić',
        'username': 'lana',
        'email': 'lana@example.com',
        'cityId': 1,
        'cityName': 'Mostar',
        'isActive': isActive,
        'createdAt': '2026-08-19T00:00:00',
        'roles': ['Member'],
      };
      if (request.method == 'PUT') {
        isActive = (jsonDecode(request.body) as Map<String, dynamic>)['isActive'] as bool;

        return jsonResponse({...user, 'isActive': isActive});
      }

      return jsonResponse({
        'items': [user],
        'totalCount': 1,
      });
    });

    expect(requests.first.url.queryParameters['role'], 'Member');
    await tester.tap(find.byTooltip('Deaktiviraj'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Odustani'));
    await tester.pumpAndSettle();
    expect(requests.where((http.Request request) => request.method == 'PUT'), isEmpty);

    await tester.tap(find.byTooltip('Deaktiviraj'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, 'Deaktiviraj'));
    await tester.pumpAndSettle();
    final http.Request put = requests.singleWhere((http.Request request) => request.method == 'PUT');
    expect(put.url.path, endsWith('/api/users/4/status'));
    expect(jsonDecode(put.body), {'isActive': false});
    expect(find.text('Deaktiviran'), findsOneWidget);
    expect(find.byTooltip('Aktiviraj'), findsOneWidget);
  });

  testWidgets('forma vijesti traži naslov i tekst', (WidgetTester tester) async {
    final List<http.Request> sent = [];
    await pumpScreen(
      tester,
      Builder(
        builder: (BuildContext context) =>
            TextButton(onPressed: () => showNewsForm(context), child: const Text('otvori')),
      ),
      (http.Request request) async {
        sent.add(request);

        return jsonResponse({
          'id': 1,
          'title': 'Naslov',
          'body': 'Tekst',
          'publishedAt': '2026-12-17T10:00:00',
          'authorName': 'Selma Hadžić',
        });
      },
    );

    await tester.tap(find.text('otvori'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sačuvaj'));
    await tester.pumpAndSettle();
    expect(find.text('Naslov je obavezan.'), findsOneWidget);
    expect(find.text('Tekst vijesti je obavezan.'), findsOneWidget);
    expect(sent, isEmpty);

    await tester.enterText(find.byType(TextFormField).at(0), 'Naslov');
    await tester.enterText(find.byType(TextFormField).at(1), 'Tekst');
    await tester.tap(find.text('Sačuvaj'));
    await tester.pumpAndSettle();
    expect(jsonDecode(sent.single.body), {'title': 'Naslov', 'body': 'Tekst', 'image': null});
    expect(find.text('Nova vijest'), findsNothing);
  });
}
