import 'dart:convert';

import 'package:bookborrow_desktop/screens/books/book_form.dart';
import 'package:bookborrow_desktop/widgets/paged_table.dart';
import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

http.Response jsonResponse(Object body, [int status = 200]) =>
    http.Response.bytes(utf8.encode(jsonEncode(body)), status);

void main() {
  testWidgets('tabela se vraća na prethodnu stranicu kad se obriše zadnji red, a novi filter kreće od prve', (
    WidgetTester tester,
  ) async {
    int total = 11;
    final List<String> requests = [];
    final CountryProvider provider = http.runWithClient(
      () => CountryProvider(ApiClient('http://test')),
      () => MockClient((http.Request request) async {
        final Map<String, String> query = request.url.queryParameters;
        final int page = int.parse(query['page']!);
        requests.add('${query['FTS']} $page');

        return jsonResponse({
          'items': [
            for (int id = page * 10 + 1; id <= total && id <= (page + 1) * 10; id++) {'id': id, 'name': 'Država $id'},
          ],
          'totalCount': total,
        });
      }),
    );
    Widget table(String search) => MaterialApp(
      home: Scaffold(
        body: PagedTable<Country>(
          provider: provider,
          filter: {'FTS': search},
          columns: const ['Naziv'],
          buildCells: (Country country) => [Text(country.name)],
        ),
      ),
    );

    await tester.pumpWidget(table('a'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sljedeća stranica'));
    await tester.pumpAndSettle();
    expect(find.text('Država 11'), findsOneWidget);

    total = 10;
    provider.refresh();
    await tester.pumpAndSettle();
    expect(find.text('Stranica 1 od 1 (ukupno 10)'), findsOneWidget);

    total = 11;
    provider.refresh();
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Sljedeća stranica'));
    await tester.pumpAndSettle();
    await tester.pumpWidget(table('b'));
    await tester.pumpAndSettle();
    expect(requests.last, 'b 0');
  });

  testWidgets('izmjena knjige zadržava sliku i prikazuje grešku servera ispod polja', (WidgetTester tester) async {
    const String image =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
    Map<String, dynamic>? sent;
    final ApiClient api = http.runWithClient(
      () => ApiClient('http://test'),
      () => MockClient((http.Request request) async {
        if (request.method == 'PUT') {
          sent = jsonDecode(request.body) as Map<String, dynamic>;

          return jsonResponse({
            'errors': {
              'Title': ['Naslov nije ispravan.'],
            },
          }, 400);
        }

        return jsonResponse({
          'items': [
            {'id': 1, 'name': 'Stavka', 'firstName': 'Ivo', 'lastName': 'Andrić'},
          ],
          'totalCount': 1,
        });
      }),
    );
    final Book book = Book(
      id: 5,
      title: 'Na Drini ćuprija',
      authorIds: [1],
      authorName: 'Ivo Andrić',
      publisherId: 1,
      publisherName: 'Stavka',
      categoryId: 1,
      categoryName: 'Stavka',
      publicationYear: 1945,
      coverImage: image,
      reviewCount: 0,
      totalCopies: 0,
      availableCopies: 0,
    );

    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (BuildContext context) => BookProvider(api)),
          ChangeNotifierProvider(create: (BuildContext context) => AuthorProvider(api)),
          ChangeNotifierProvider(create: (BuildContext context) => PublisherProvider(api)),
          ChangeNotifierProvider(create: (BuildContext context) => CategoryProvider(api)),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) => TextButton(
              onPressed: () => showBookForm(context, book: book),
              child: const Text('otvori'),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('otvori'));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Knjiga mora imati bar jednog autora'), findsOneWidget);
    await tester.tap(find.text('Dodaj još jednog autora'));
    await tester.pumpAndSettle();
    expect(find.text('Autor 2'), findsOneWidget);
    await tester.tap(find.text('Sačuvaj'));
    await tester.pumpAndSettle();
    expect(find.text('Odaberite autora ili uklonite ovo polje.'), findsOneWidget);
    expect(sent, isNull);

    await tester.tap(find.byTooltip('Ukloni autora').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Sačuvaj'));
    await tester.pumpAndSettle();

    expect(sent?['coverImage'], image);
    expect(sent?['authorIds'], [1]);
    expect(sent?.containsKey('copyCount'), isFalse);
    expect(find.text('Naslov nije ispravan.'), findsOneWidget);
  });

  testWidgets('ISBN popunjava formu nove knjige, a greške stoje ispod polja', (WidgetTester tester) async {
    const String image =
        'iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mNk+M9QDwADhgGAWjR9awAAAABJRU5ErkJggg==';
    final List<String> lookups = [];
    final ApiClient api = http.runWithClient(
      () => ApiClient('http://test'),
      () => MockClient((http.Request request) async {
        if (request.url.path.startsWith('/api/books/isbn/')) {
          final String isbn = request.url.pathSegments.last;
          lookups.add(isbn);
          if (isbn == '9780000000002') {
            return jsonResponse({
              'errors': {
                'userError': ['Knjiga sa ISBN-om 9780000000002 već postoji u biblioteci: "Derviš i smrt".'],
              },
            }, 400);
          }

          return jsonResponse({
            'isbn': isbn,
            'title': 'Na Drini ćuprija',
            'authorIds': [1],
            'missingAuthorNames': ['Terry Pratchett'],
            'publisherName': 'Svjetlost',
            'publicationYear': 1945,
            'coverImage': image,
          });
        }

        return jsonResponse({
          'items': [
            {'id': 1, 'name': 'Stavka', 'firstName': 'Ivo', 'lastName': 'Andrić'},
          ],
          'totalCount': 1,
        });
      }),
    );

    tester.view.physicalSize = const Size(1280, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          ChangeNotifierProvider(create: (BuildContext context) => BookProvider(api)),
          ChangeNotifierProvider(create: (BuildContext context) => AuthorProvider(api)),
          ChangeNotifierProvider(create: (BuildContext context) => PublisherProvider(api)),
          ChangeNotifierProvider(create: (BuildContext context) => CategoryProvider(api)),
        ],
        child: MaterialApp(
          home: Builder(
            builder: (BuildContext context) =>
                TextButton(onPressed: () => showBookForm(context), child: const Text('otvori')),
          ),
        ),
      ),
    );
    await tester.tap(find.text('otvori'));
    await tester.pumpAndSettle();
    final Finder isbnField = find.widgetWithText(TextFormField, 'ISBN (nije obavezan)');

    await tester.enterText(isbnField, '12345');
    await tester.tap(find.text('Preuzmi podatke'));
    await tester.pumpAndSettle();
    expect(find.text('ISBN ima 10 ili 13 cifara, npr. 978-9958-23-001-5.'), findsOneWidget);
    expect(lookups, isEmpty);

    await tester.enterText(isbnField, '978-0-00-000000-2');
    await tester.tap(find.text('Preuzmi podatke'));
    await tester.pumpAndSettle();
    expect(find.textContaining('već postoji u biblioteci'), findsOneWidget);

    await tester.enterText(isbnField, '978 9958 23 001 5');
    await tester.tap(find.text('Preuzmi podatke'));
    await tester.pumpAndSettle();
    expect(lookups, ['9780000000002', '9789958230015']);
    expect(find.text('Na Drini ćuprija'), findsOneWidget);
    expect(find.text('1945'), findsOneWidget);
    expect(find.text('Ivo Andrić'), findsOneWidget);
    expect(
      find.text('Nema u bazi: autor Terry Pratchett, izdavač Svjetlost. Dodajte ih dugmetom „+“.'),
      findsOneWidget,
    );
    expect(find.text('9789958230015'), findsOneWidget);
  });
}
