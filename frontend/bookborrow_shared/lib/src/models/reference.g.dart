// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'reference.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Country _$CountryFromJson(Map<String, dynamic> json) =>
    Country(id: (json['id'] as num).toInt(), name: json['name'] as String);

City _$CityFromJson(Map<String, dynamic> json) => City(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  countryId: (json['countryId'] as num).toInt(),
  countryName: json['countryName'] as String,
);

BookCategory _$BookCategoryFromJson(Map<String, dynamic> json) =>
    BookCategory(id: (json['id'] as num).toInt(), name: json['name'] as String);

Author _$AuthorFromJson(Map<String, dynamic> json) => Author(
  id: (json['id'] as num).toInt(),
  firstName: json['firstName'] as String,
  lastName: json['lastName'] as String,
);

Publisher _$PublisherFromJson(Map<String, dynamic> json) =>
    Publisher(id: (json['id'] as num).toInt(), name: json['name'] as String);
