import 'package:json_annotation/json_annotation.dart';

import 'utc_date_time_converter.dart';

part 'user.g.dart';

@JsonSerializable(converters: [UtcDateTimeConverter()])
class User {
  final int id;
  final String firstName;
  final String lastName;
  final String username;
  final String email;
  final String? phoneNumber;
  final int cityId;
  final String cityName;
  final bool isActive;
  final String? image;
  final DateTime createdAt;
  final List<String> roles;

  User({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.username,
    required this.email,
    this.phoneNumber,
    required this.cityId,
    required this.cityName,
    required this.isActive,
    this.image,
    required this.createdAt,
    required this.roles,
  });

  String get fullName => '$firstName $lastName';

  factory User.fromJson(Map<String, dynamic> json) => _$UserFromJson(json);
}

@JsonSerializable()
class LoginResponse {
  final String token;
  final User user;

  LoginResponse({required this.token, required this.user});

  factory LoginResponse.fromJson(Map<String, dynamic> json) => _$LoginResponseFromJson(json);
}
