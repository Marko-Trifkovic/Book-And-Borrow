import 'package:json_annotation/json_annotation.dart';

/// Server šalje UTC vrijeme bez oznake "Z", pa bi ga DateTime.parse pogrešno shvatio kao lokalno.
class UtcDateTimeConverter implements JsonConverter<DateTime, String> {
  const UtcDateTimeConverter();

  @override
  DateTime fromJson(String json) => DateTime.parse(json.endsWith('Z') ? json : '${json}Z').toLocal();

  @override
  String toJson(DateTime object) => object.toUtc().toIso8601String();
}
