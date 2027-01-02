import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

Future<void> showLoanDetails(BuildContext context, Loan loan) => showDialog<void>(
  context: context,
  builder: (BuildContext context) => _LoanDetailsDialog(loan: loan),
);

class _LoanDetailsDialog extends StatefulWidget {
  final Loan loan;

  const _LoanDetailsDialog({required this.loan});

  @override
  State<_LoanDetailsDialog> createState() => _LoanDetailsDialogState();
}

class _LoanDetailsDialogState extends State<_LoanDetailsDialog> {
  late final Future<List<LoanStatusHistory>> _history = context.read<LoanProvider>().getHistory(widget.loan.id);

  @override
  Widget build(BuildContext context) {
    final Loan loan = widget.loan;

    return Dialog(
      backgroundColor: AppColors.cream,
      child: SizedBox(
        width: 520,
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Expanded(child: Text('Detalji posudbe', style: Theme.of(context).textTheme.titleLarge)),
                  IconButton(
                    tooltip: 'Zatvori',
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Flexible(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _buildRow('Član', '${loan.userFullName} (${loan.userEmail})'),
                      _buildRow('Knjiga', loan.bookTitle),
                      _buildRow('Primjerak', loan.inventoryCode ?? 'Nije dodijeljen'),
                      if (loan.dueDate != null) _buildRow('Rok za povrat', formatDate(loan.dueDate!)),
                      const Divider(height: 32),
                      Text('Tok statusa', style: Theme.of(context).textTheme.titleLarge?.copyWith(fontSize: 18)),
                      const SizedBox(height: 8),
                      FutureBuilder<List<LoanStatusHistory>>(
                        future: _history,
                        builder: (BuildContext context, AsyncSnapshot<List<LoanStatusHistory>> snapshot) {
                          if (snapshot.hasError) {
                            return Text('${snapshot.error}', style: const TextStyle(color: AppColors.danger));
                          }
                          if (!snapshot.hasData) {
                            return const Center(child: CircularProgressIndicator());
                          }

                          return Column(
                            children: [for (final LoanStatusHistory step in snapshot.data!) _buildStep(step)],
                          );
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRow(String label, String value) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 4),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Text(label, style: const TextStyle(color: AppColors.muted)),
        ),
        Expanded(child: Text(value)),
      ],
    ),
  );

  Widget _buildStep(LoanStatusHistory step) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 120,
          child: Align(alignment: Alignment.topLeft, child: StatusBadge.loan(step.toStatus)),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(step.changedByName),
              Text(formatDateTime(step.changedAt), style: const TextStyle(color: AppColors.muted, fontSize: 12)),
              if (step.reason != null) Text('Razlog: ${step.reason}'),
            ],
          ),
        ),
      ],
    ),
  );
}
