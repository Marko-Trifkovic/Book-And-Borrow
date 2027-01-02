import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/date_field.dart';
import '../../widgets/paged_table.dart';
import 'loan_actions.dart';
import 'loan_cells.dart';

class LoanHistoryScreen extends StatefulWidget {
  const LoanHistoryScreen({super.key});

  @override
  State<LoanHistoryScreen> createState() => _LoanHistoryScreenState();
}

class _LoanHistoryScreenState extends State<LoanHistoryScreen> {
  static const List<LoanStatus> _outcomes = [LoanStatus.completed, LoanStatus.rejected, LoanStatus.cancelled];

  String _search = '';
  LoanStatus? _outcome;
  DateTime? _from;
  DateTime? _to;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            flex: 2,
            child: SearchField(
              label: 'Pretraga po članu ili knjizi',
              onChanged: (String text) => setState(() => _search = text),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<LoanStatus?>(
              initialValue: _outcome,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Ishod'),
              items: [
                const DropdownMenuItem<LoanStatus?>(value: null, child: Text('Svi ishodi')),
                for (final LoanStatus outcome in _outcomes)
                  DropdownMenuItem<LoanStatus?>(value: outcome, child: Text(outcome.label)),
              ],
              onChanged: (LoanStatus? outcome) => setState(() => _outcome = outcome),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DateField(
              label: 'Zahtjev od',
              value: _from,
              lastDate: _to,
              onChanged: (DateTime? date) => setState(() => _from = date),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DateField(
              label: 'Zahtjev do',
              value: _to,
              firstDate: _from,
              onChanged: (DateTime? date) => setState(() => _to = date),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Expanded(
        child: PagedTable<Loan>(
          provider: context.read<LoanProvider>(),
          filter: {
            'FTS': _search,
            'isClosed': true,
            'status': _outcome?.name,
            'requestedFrom': _from == null ? null : startOfDayUtc(_from!),
            'requestedTo': _to == null ? null : endOfDayUtc(_to!),
          },
          columns: const ['Član', 'Knjiga', 'Zahtjev', 'Posuđeno', 'Rok', 'Vraćeno', 'Ishod', 'Detalji'],
          buildCells: (Loan loan) => [
            LoanMemberCell(loan: loan),
            LoanBookCell(loan: loan),
            Text(formatDate(loan.requestedAt)),
            Text(_formatOptional(loan.borrowedAt)),
            Text(_formatOptional(loan.dueDate)),
            Text(_formatOptional(loan.returnedAt)),
            StatusBadge.loan(loan.status),
            buildLoanActions(context, loan),
          ],
        ),
      ),
    ],
  );

  String _formatOptional(DateTime? date) => date == null ? '–' : formatDate(date);
}
