import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

class MostBorrowedChart extends StatelessWidget {
  final List<MostBorrowedBook> books;

  const MostBorrowedChart({super.key, required this.books});

  @override
  Widget build(BuildContext context) {
    if (books.isEmpty) {
      return const Center(child: Text('U periodu nema posudbi.'));
    }

    final int maxCount = books.first.loanCount;

    return ListView(
      children: [
        for (final MostBorrowedBook book in books)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                SizedBox(
                  width: 170,
                  child: Tooltip(
                    message: '${book.title} (${book.authorName})',
                    child: Text(book.title, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: book.loanCount / maxCount,
                      child: Container(
                        height: 18,
                        decoration: BoxDecoration(color: AppColors.gold, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                  ),
                ),
                SizedBox(width: 32, child: Text('${book.loanCount}', textAlign: TextAlign.end)),
              ],
            ),
          ),
      ],
    );
  }
}

class MonthlyLoansChart extends StatelessWidget {
  static const List<String> _monthNames = [
    'jan',
    'feb',
    'mar',
    'apr',
    'maj',
    'jun',
    'jul',
    'aug',
    'sep',
    'okt',
    'nov',
    'dec',
  ];

  final List<MonthlyLoans> months;

  const MonthlyLoansChart({super.key, required this.months});

  @override
  Widget build(BuildContext context) {
    final bool showYear = months.isNotEmpty && months.first.year != months.last.year;

    return Column(
      children: [
        Expanded(
          child: BarChart(
            BarChartData(
              barGroups: [
                for (final (int index, MonthlyLoans month) in months.indexed)
                  BarChartGroupData(
                    x: index,
                    barRods: [
                      BarChartRodData(toY: month.loanCount.toDouble(), color: AppColors.navy, width: 10),
                      BarChartRodData(toY: month.overdueCount.toDouble(), color: AppColors.danger, width: 10),
                    ],
                  ),
              ],
              gridData: const FlGridData(drawVerticalLine: false),
              borderData: FlBorderData(show: false),
              titlesData: FlTitlesData(
                topTitles: const AxisTitles(),
                rightTitles: const AxisTitles(),
                leftTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: 32,
                    getTitlesWidget: (double value, TitleMeta meta) => value % 1 == 0
                        ? SideTitleWidget(meta: meta, child: Text(value.toInt().toString()))
                        : const SizedBox.shrink(),
                  ),
                ),
                bottomTitles: AxisTitles(
                  sideTitles: SideTitles(
                    showTitles: true,
                    reservedSize: showYear ? 40 : 24,
                    getTitlesWidget: (double value, TitleMeta meta) {
                      final MonthlyLoans month = months[value.toInt()];

                      return SideTitleWidget(
                        meta: meta,
                        child: Text(
                          showYear ? '${_monthNames[month.month - 1]}\n${month.year}' : _monthNames[month.month - 1],
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 12),
                        ),
                      );
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 12),
        const Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _Legend(color: AppColors.navy, label: 'Posudbe'),
            SizedBox(width: 20),
            _Legend(color: AppColors.danger, label: 'Kasnile'),
          ],
        ),
      ],
    );
  }
}

class _Legend extends StatelessWidget {
  final Color color;
  final String label;

  const _Legend({required this.color, required this.label});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(width: 12, height: 12, color: color),
      const SizedBox(width: 6),
      Text(label),
    ],
  );
}
