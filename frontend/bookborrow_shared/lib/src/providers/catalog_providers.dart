import '../models/book.dart';
import '../models/reference.dart';
import 'base_provider.dart';

class BookProvider extends BaseProvider<Book> {
  BookProvider(super.api) : super(endpoint: 'books');

  @override
  Book fromJson(Map<String, dynamic> json) => Book.fromJson(json);

  Future<IsbnLookup> lookupIsbn(String isbn) async => IsbnLookup.fromJson(await api.get('$endpoint/isbn/$isbn'));
}

class BookCopyProvider extends BaseProvider<BookCopy> {
  BookCopyProvider(super.api) : super(endpoint: 'bookcopies');

  @override
  BookCopy fromJson(Map<String, dynamic> json) => BookCopy.fromJson(json);
}

class CategoryProvider extends BaseProvider<BookCategory> {
  CategoryProvider(super.api) : super(endpoint: 'categories');

  @override
  BookCategory fromJson(Map<String, dynamic> json) => BookCategory.fromJson(json);
}

class AuthorProvider extends BaseProvider<Author> {
  AuthorProvider(super.api) : super(endpoint: 'authors');

  @override
  Author fromJson(Map<String, dynamic> json) => Author.fromJson(json);
}

class PublisherProvider extends BaseProvider<Publisher> {
  PublisherProvider(super.api) : super(endpoint: 'publishers');

  @override
  Publisher fromJson(Map<String, dynamic> json) => Publisher.fromJson(json);
}

class CountryProvider extends BaseProvider<Country> {
  CountryProvider(super.api) : super(endpoint: 'countries');

  @override
  Country fromJson(Map<String, dynamic> json) => Country.fromJson(json);
}

class CityProvider extends BaseProvider<City> {
  CityProvider(super.api) : super(endpoint: 'cities');

  @override
  City fromJson(Map<String, dynamic> json) => City.fromJson(json);
}
