import 'package:flutter/foundation.dart';

import '../api/api_client.dart';
import '../models/paged_result.dart';

/// Izmjene pozivaju refresh, pa se otvorene liste same osvježe.
abstract class BaseProvider<T> extends ChangeNotifier {
  @protected
  final ApiClient api;

  @protected
  final String endpoint;

  /// Raste sa svakom izmjenom; ApiImage ga šalje u adresi da ne prikaže staru sliku iz keša.
  int revision = 0;

  BaseProvider(this.api, {required this.endpoint});

  void refresh() {
    revision++;
    notifyListeners();
  }

  @protected
  T fromJson(Map<String, dynamic> json);

  Future<PagedResult<T>> get({int page = 0, int pageSize = 10, Map<String, Object?> filter = const {}}) async {
    final Map<String, dynamic> json = await api.get(
      endpoint,
      query: {...filter, 'page': page, 'pageSize': pageSize, 'includeTotalCount': true},
    );

    return PagedResult<T>(
      items: (json['items'] as List<dynamic>).map((dynamic item) => fromJson(item as Map<String, dynamic>)).toList(),
      totalCount: json['totalCount'] as int?,
    );
  }

  /// Za dropdown: server vraća najviše 100 zapisa po stranici.
  Future<List<T>> getAll() async {
    const int pageSize = 100;
    final List<T> items = [];
    int page = 0;
    PagedResult<T> result;
    do {
      result = await get(page: page++, pageSize: pageSize);
      items.addAll(result.items);
    } while (result.items.length == pageSize);

    return items;
  }

  Future<T> getById(int id) async => fromJson(await api.get('$endpoint/$id'));

  Future<T> insert(Map<String, Object?> request) async {
    final T created = fromJson(await api.post(endpoint, request));
    refresh();

    return created;
  }

  Future<T> update(int id, Map<String, Object?> request) async {
    final T updated = fromJson(await api.put('$endpoint/$id', request));
    refresh();

    return updated;
  }

  Future<void> delete(int id) async {
    await api.delete('$endpoint/$id');
    refresh();
  }
}
