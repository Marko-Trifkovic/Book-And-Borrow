import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/date_field.dart';
import '../../widgets/paged_table.dart';
import 'loan_actions.dart';
import 'loan_cells.dart';
import 'pickup_code_field.dart';

class LoanRequestsScreen extends StatefulWidget {
  const LoanRequestsScreen({super.key});

  @override
  State<LoanRequestsScreen> createState() => _LoanRequestsScreenState();
}

class _LoanRequestsScreenState extends State<LoanRequestsScreen> {
  String _search = '';
  LoanStatus _status = LoanStatus.pending;
  DateTime? _from;
  DateTime? _to;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      const PickupCodeField(),
      const SizedBox(height: 16),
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
            child: DropdownButtonFormField<LoanStatus>(
              initialValue: _status,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem<LoanStatus>(value: LoanStatus.pending, child: Text('Na čekanju')),
                DropdownMenuItem<LoanStatus>(value: LoanStatus.approved, child: Text('Odobreni')),
              ],
              onChanged: (LoanStatus? status) => setState(() => _status = status!),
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
            'status': _status.name,
            'requestedFrom': _from == null ? null : startOfDayUtc(_from!),
            'requestedTo': _to == null ? null : endOfDayUtc(_to!),
          },
          columns: const ['Član', 'Knjiga', 'Primjerak', 'Datum zahtjeva', 'Status', 'Akcije'],
          buildCells: (Loan loan) => [
            LoanMemberCell(loan: loan),
            LoanBookCell(loan: loan),
            Text(loan.inventoryCode ?? '–'),
            Text(formatDate(loan.requestedAt)),
            StatusBadge.loan(loan.status),
            buildLoanActions(context, loan, const [
              LoanAction.approve,
              LoanAction.reject,
              LoanAction.pickup,
              LoanAction.cancel,
            ]),
          ],
        ),
      ),
    ],
  );
}
