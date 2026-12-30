import 'dart:convert';

import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:bookborrow_shared/src/models/utc_date_time_converter.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

Map<String, Object?> loginBody(String role) => {
  'token': 'abc',
  'user': {
    'id': 1,
    'firstName': 'Selma',
    'lastName': 'Hadžić',
    'username': 'desktop',
    'email': 'desktop@example.com',
    'cityId': 1,
    'cityName': 'Sarajevo',
    'isActive': true,
    'createdAt': '2026-12-01T10:00:00',
    'roles': [role],
  },
};

class HomeProbe extends StatelessWidget {
  const HomeProbe({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: TextButton(
      onPressed: () => Navigator.push(
        context,
        MaterialPageRoute<void>(builder: (BuildContext context) => const Scaffold(body: Text('DETALJI'))),
      ),
      child: const Text('POČETNA'),
    ),
  );
}

const BookBorrowApp app = BookBorrowApp(
  apiBaseUrl: 'http://test',
  subtitle: 'Test',
  requiredRole: 'Admin',
  wrongRoleMessage: 'Pogrešna uloga.',
  home: HomeProbe(),
);

Future<void> login(WidgetTester tester, Future<http.Response> Function(http.Request) handler) =>
    http.runWithClient(() async {
      await tester.pumpWidget(app);
      await tester.enterText(find.byType(TextFormField).first, 'desktop');
      await tester.enterText(find.byType(TextFormField).last, 'test');
      await tester.tap(find.text('Prijavi se'));
      await tester.pumpAndSettle();
    }, () => MockClient(handler));

void main() {
  testWidgets('prazna polja prikazuju greške', (WidgetTester tester) async {
    await tester.pumpWidget(app);
    await tester.tap(find.text('Prijavi se'));
    await tester.pump();

    expect(find.text('Korisničko ime je obavezno.'), findsOneWidget);
    expect(find.text('Lozinka je obavezna.'), findsOneWidget);
  });

  testWidgets('pogrešna uloga se odjavljuje na serveru i ostaje na loginu', (WidgetTester tester) async {
    final List<String> calls = [];
    await login(tester, (http.Request request) async {
      calls.add('${request.url.path} ${request.headers['Authorization']}');

      return request.url.path.endsWith('login') ? jsonResponse(loginBody('Member')) : http.Response('', 204);
    });

    expect(find.text('Pogrešna uloga.'), findsOneWidget);
    expect(find.text('POČETNA'), findsNothing);
    expect(calls, ['/api/auth/login null', '/api/auth/logout Bearer abc']);
  });

  testWidgets('poruka servera se prikazuje na loginu', (WidgetTester tester) async {
    await login(
      tester,
      (http.Request request) async => jsonResponse({
        'errors': {
          'userError': ['Pogrešno korisničko ime ili lozinka.'],
        },
      }, 400),
    );

    expect(find.text('Pogrešno korisničko ime ili lozinka.'), findsOneWidget);
  });

  testWidgets('401 zatvara otvorene ekrane i vraća na login', (WidgetTester tester) async {
    await login(
      tester,
      (http.Request request) async =>
          request.url.path.endsWith('login') ? jsonResponse(loginBody('Admin')) : http.Response('', 401),
    );
    await tester.tap(find.text('POČETNA'));
    await tester.pumpAndSettle();
    expect(find.text('DETALJI'), findsOneWidget);

    final ApiClient api = tester.element(find.text('DETALJI')).read<ApiClient>();
    await expectLater(api.get('books'), throwsA(isA<ApiException>()));
    await tester.pumpAndSettle();

    expect(find.text('DETALJI'), findsNothing);
    expect(find.text('Sesija je istekla. Prijavite se ponovo.'), findsOneWidget);
    expect(api.token, isNull);
  });

  test('greške validacije se vežu za polje', () {
    final ApiException exception = ApiException.fromResponse(400, {
      'errors': {
        'PhoneNumber': ['Broj telefona nije ispravan.'],
      },
    });

    expect(exception.fieldErrors, {'phoneNumber': 'Broj telefona nije ispravan.'});
  });

  test('vrijeme bez oznake zone se čita kao UTC', () {
    const UtcDateTimeConverter converter = UtcDateTimeConverter();

    expect(converter.fromJson('2026-12-15T20:00:00.5').toUtc(), DateTime.utc(2026, 12, 15, 20, 0, 0, 500));
    expect(converter.fromJson('2026-12-15T20:00:00Z').toUtc(), DateTime.utc(2026, 12, 15, 20));
  });
}
