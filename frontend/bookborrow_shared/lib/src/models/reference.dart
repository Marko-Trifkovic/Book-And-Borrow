import 'package:json_annotation/json_annotation.dart';

part 'reference.g.dart';

@JsonSerializable()
class Country {
  final int id;
  final String name;

  Country({required this.id, required this.name});

  factory Country.fromJson(Map<String, dynamic> json) => _$CountryFromJson(json);
}

@JsonSerializable()
class City {
  final int id;
  final String name;
  final int countryId;
  final String countryName;

  City({required this.id, required this.name, required this.countryId, required this.countryName});

  factory City.fromJson(Map<String, dynamic> json) => _$CityFromJson(json);
}

@JsonSerializable()
class BookCategory {
  final int id;
  final String name;

  BookCategory({required this.id, required this.name});

  factory BookCategory.fromJson(Map<String, dynamic> json) => _$BookCategoryFromJson(json);
}

@JsonSerializable()
class Author {
  final int id;
  final String firstName;
  final String lastName;

  Author({required this.id, required this.firstName, required this.lastName});

  factory Author.fromJson(Map<String, dynamic> json) => _$AuthorFromJson(json);
}

@JsonSerializable()
class Publisher {
  final int id;
  final String name;

  Publisher({required this.id, required this.name});

  factory Publisher.fromJson(Map<String, dynamic> json) => _$PublisherFromJson(json);
}
