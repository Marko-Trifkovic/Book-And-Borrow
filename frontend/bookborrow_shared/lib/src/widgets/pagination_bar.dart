import 'package:material_ui/material_ui.dart';

/// Stranice se broje od 0, kao na serveru.
class PaginationBar extends StatelessWidget {
  final int page;
  final int pageSize;
  final int totalCount;
  final ValueChanged<int> onPageChanged;

  const PaginationBar({
    super.key,
    required this.page,
    required this.pageSize,
    required this.totalCount,
    required this.onPageChanged,
  });

  @override
  Widget build(BuildContext context) {
    final int pageCount = totalCount == 0 ? 1 : (totalCount / pageSize).ceil();

    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        IconButton(
          tooltip: 'Prethodna stranica',
          icon: const Icon(Icons.chevron_left),
          onPressed: page > 0 ? () => onPageChanged(page - 1) : null,
        ),
        Flexible(child: Text('Stranica ${page + 1} od $pageCount (ukupno $totalCount)', textAlign: TextAlign.center)),
        IconButton(
          tooltip: 'Sljedeća stranica',
          icon: const Icon(Icons.chevron_right),
          onPressed: page + 1 < pageCount ? () => onPageChanged(page + 1) : null,
        ),
      ],
    );
  }
}
