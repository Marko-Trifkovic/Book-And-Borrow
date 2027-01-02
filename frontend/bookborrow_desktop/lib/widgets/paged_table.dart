import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';

class PagedTable<T> extends StatelessWidget {
  final BaseProvider<T> provider;
  final Map<String, Object?> filter;
  final List<String> columns;
  final List<Widget> Function(T item) buildCells;
  final Color? Function(T item)? rowColor;

  const PagedTable({
    super.key,
    required this.provider,
    required this.filter,
    required this.columns,
    required this.buildCells,
    this.rowColor,
  });

  @override
  Widget build(BuildContext context) => PagedView<T>(
    provider: provider,
    filter: filter,
    builder: (List<T> items, Widget pagination) => Column(
      children: [
        Expanded(
          child: Card(margin: EdgeInsets.zero, clipBehavior: Clip.antiAlias, child: _buildTable(items)),
        ),
        pagination,
      ],
    ),
  );

  Widget _buildTable(List<T> items) => LayoutBuilder(
    builder: (BuildContext context, BoxConstraints constraints) => SingleChildScrollView(
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: ConstrainedBox(
          constraints: BoxConstraints(minWidth: constraints.maxWidth),
          child: DataTable(
            columnSpacing: 14,
            horizontalMargin: 16,
            dataRowMinHeight: 52,
            dataRowMaxHeight: 76,
            headingTextStyle: const TextStyle(color: AppColors.muted, fontWeight: FontWeight.w600),
            columns: [for (final String column in columns) DataColumn(label: Text(column))],
            rows: [
              for (final T item in items)
                DataRow(
                  color: WidgetStatePropertyAll<Color?>(rowColor?.call(item)),
                  cells: [
                    for (final Widget cell in buildCells(item))
                      DataCell(ConstrainedBox(constraints: const BoxConstraints(maxWidth: 220), child: cell)),
                  ],
                ),
            ],
          ),
        ),
      ),
    ),
  );
}
