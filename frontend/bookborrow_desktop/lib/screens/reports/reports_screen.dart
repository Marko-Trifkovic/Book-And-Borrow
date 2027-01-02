import 'dart:typed_data';

import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/date_field.dart';
import 'report_charts.dart';

class ReportsScreen extends StatefulWidget {
  const ReportsScreen({super.key});

  @override
  State<ReportsScreen> createState() => _ReportsScreenState();
}

class _ReportsScreenState extends State<ReportsScreen> {
  late final ApiClient _api = context.read<ApiClient>();

  DateTime _from = DateTime(DateTime.now().year, DateTime.now().month - 5);
  DateTime _to = DateUtils.dateOnly(DateTime.now());
  late Future<ReportSummary> _summary = _load();
  bool _isSaving = false;

  Map<String, Object?> get _period => {'dateFrom': _formatQueryDate(_from), 'dateTo': _formatQueryDate(_to)};

  String _formatQueryDate(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-${date.day.toString().padLeft(2, '0')}';

  Future<ReportSummary> _load() async =>
      ReportSummary.fromJson(await _api.get('reports/summary', query: _period) as Map<String, dynamic>);

  void _setPeriod(DateTime from, DateTime to) => setState(() {
    _from = from;
    _to = to;
    _summary = _load();
  });

  Future<void> _savePdf(String path, String fileName, {bool withPeriod = false}) async {
    setState(() => _isSaving = true);
    try {
      final Uint8List bytes = await _api.getBytes(path, query: withPeriod ? _period : const {});
      final Uri? saved = await FilePicker.saveFile(
        dialogTitle: 'Snimanje izvještaja',
        fileName: fileName,
        bytes: bytes,
        mimeType: 'application/pdf',
        windowsOptions: const WindowsOptions(saveExtensions: ['pdf']),
      );
      if (saved != null && mounted) {
        showMessage(context, 'Izvještaj je sačuvan: ${saved.toFilePath()}');
      }
    } on ApiException catch (exception) {
      if (mounted) {
        showError(context, exception);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          SizedBox(
            width: 180,
            child: DateField(
              label: 'Od',
              value: _from,
              lastDate: _to,
              canClear: false,
              onChanged: (DateTime? date) => _setPeriod(date!, _to),
            ),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 180,
            child: DateField(
              label: 'Do',
              value: _to,
              firstDate: _from,
              canClear: false,
              onChanged: (DateTime? date) => _setPeriod(_from, date!),
            ),
          ),
          const Spacer(),
          OutlinedButton.icon(
            onPressed: _isSaving
                ? null
                : () => _savePdf('reports/most-borrowed-books', 'najcesce-posudjivane-knjige.pdf', withPeriod: true),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('PDF: najčešće posuđivane'),
          ),
          const SizedBox(width: 12),
          FilledButton.icon(
            onPressed: _isSaving ? null : () => _savePdf('reports/active-loans', 'aktivne-posudbe.pdf'),
            icon: const Icon(Icons.picture_as_pdf_outlined),
            label: const Text('PDF: aktivne posudbe'),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Expanded(
        child: FutureBuilder<ReportSummary>(
          future: _summary,
          builder: (BuildContext context, AsyncSnapshot<ReportSummary> snapshot) {
            if (snapshot.hasError) {
              return Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('${snapshot.error}', style: const TextStyle(color: AppColors.danger)),
                    const SizedBox(height: 12),
                    OutlinedButton(onPressed: () => _setPeriod(_from, _to), child: const Text('Pokušaj ponovo')),
                  ],
                ),
              );
            }
            if (!snapshot.hasData) {
              return const Center(child: CircularProgressIndicator());
            }

            return _buildSummary(snapshot.data!);
          },
        ),
      ),
    ],
  );

  Widget _buildSummary(ReportSummary summary) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Row(
        children: [
          _buildCard(Icons.library_books_outlined, AppColors.info, '${summary.totalLoans}', 'Posudbi u periodu'),
          const SizedBox(width: 16),
          _buildCard(Icons.check_circle_outline, AppColors.success, '${summary.returnedLoans}', 'Vraćenih knjiga'),
          const SizedBox(width: 16),
          _buildCard(
            Icons.schedule,
            AppColors.gold,
            summary.averageLoanDays == null ? '–' : '${summary.averageLoanDays} dana',
            'Prosječno trajanje',
          ),
          const SizedBox(width: 16),
          _buildCard(Icons.warning_amber, AppColors.danger, '${summary.overduePercentage}%', 'Udio zakašnjelih'),
          const SizedBox(width: 16),
          _buildCard(Icons.payments_outlined, AppColors.navy, formatMoney(summary.collectedFines), 'Naplaćene kazne'),
        ],
      ),
      const SizedBox(height: 16),
      Expanded(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Expanded(
              child: _buildPanel('Najčešće posuđivane knjige', MostBorrowedChart(books: summary.mostBorrowedBooks)),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: _buildPanel('Posudbe i kašnjenja po mjesecima', MonthlyLoansChart(months: summary.loansByMonth)),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildCard(IconData icon, Color color, String value, String label) => Expanded(
    child: Card(
      margin: EdgeInsets.zero,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: color.withValues(alpha: 0.1), borderRadius: BorderRadius.circular(8)),
              child: Icon(icon, color: color),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      value,
                      style: const TextStyle(fontSize: 28, fontWeight: FontWeight.w700, color: AppColors.navy),
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: AppColors.navy),
                    maxLines: 2,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    ),
  );

  Widget _buildPanel(String title, Widget child) => Card(
    margin: EdgeInsets.zero,
    child: Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 17)),
          const SizedBox(height: 16),
          Expanded(child: child),
        ],
      ),
    ),
  );
}
