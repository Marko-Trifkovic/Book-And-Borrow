import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';

import '../api/api_exception.dart';
import '../models/paged_result.dart';
import '../providers/base_provider.dart';
import '../theme.dart';
import 'pagination_bar.dart';

class PagedView<T> extends StatefulWidget {
  final BaseProvider<T> provider;
  final Map<String, Object?> filter;
  final int pageSize;
  final String emptyText;

  final Widget Function(List<T> items, Widget pagination) builder;

  const PagedView({
    super.key,
    required this.provider,
    required this.builder,
    this.filter = const {},
    this.pageSize = 10,
    this.emptyText = 'Nema zapisa za prikaz.',
  });

  @override
  State<PagedView<T>> createState() => _PagedViewState<T>();
}

class _PagedViewState<T> extends State<PagedView<T>> {
  int _page = 0;
  int _lastRequest = 0;
  PagedResult<T>? _result;
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_load);
    _load();
  }

  @override
  void didUpdateWidget(PagedView<T> oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!mapEquals(oldWidget.filter, widget.filter)) {
      _page = 0;
      _load();
    }
  }

  @override
  void dispose() {
    widget.provider.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final int request = ++_lastRequest;
    PagedResult<T>? result;
    String? error;
    try {
      result = await widget.provider.get(page: _page, pageSize: widget.pageSize, filter: widget.filter);
    } on ApiException catch (exception) {
      error = exception.message;
    }
    if (!mounted || request != _lastRequest) {
      return;
    }

    if (result != null && result.items.isEmpty && _page > 0) {
      _page--;
      return _load();
    }

    setState(() {
      _result = result ?? _result;
      _error = error;
    });
  }

  void _goToPage(int page) {
    _page = page;
    _load();
  }

  @override
  Widget build(BuildContext context) {
    final PagedResult<T>? result = _result;
    if (_error != null) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              _error!,
              textAlign: TextAlign.center,
              style: const TextStyle(color: AppColors.danger),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _load, child: const Text('Pokušaj ponovo')),
          ],
        ),
      );
    }
    if (result == null) {
      return const Center(
        child: Padding(padding: EdgeInsets.all(16), child: CircularProgressIndicator()),
      );
    }
    if (result.items.isEmpty) {
      return Center(
        child: Padding(padding: const EdgeInsets.all(16), child: Text(widget.emptyText)),
      );
    }

    return widget.builder(
      result.items,
      PaginationBar(
        page: _page,
        pageSize: widget.pageSize,
        totalCount: result.totalCount ?? result.items.length,
        onPageChanged: _goToPage,
      ),
    );
  }
}
