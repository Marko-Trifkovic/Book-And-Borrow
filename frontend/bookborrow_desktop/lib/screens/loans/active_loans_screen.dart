import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/date_field.dart';
import '../../widgets/paged_table.dart';
import 'loan_actions.dart';
import 'loan_cells.dart';

class ActiveLoansScreen extends StatefulWidget {
  const ActiveLoansScreen({super.key});

  @override
  State<ActiveLoansScreen> createState() => _ActiveLoansScreenState();
}

class _ActiveLoansScreenState extends State<ActiveLoansScreen> {
  String _search = '';
  DateTime? _dueFrom;
  DateTime? _dueTo;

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
            child: DateField(
              label: 'Rok od',
              value: _dueFrom,
              lastDate: _dueTo,
              onChanged: (DateTime? date) => setState(() => _dueFrom = date),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DateField(
              label: 'Rok do',
              value: _dueTo,
              firstDate: _dueFrom,
              onChanged: (DateTime? date) => setState(() => _dueTo = date),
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
            'status': LoanStatus.borrowed.name,
            'dueFrom': _dueFrom == null ? null : startOfDayUtc(_dueFrom!),
            'dueTo': _dueTo == null ? null : endOfDayUtc(_dueTo!),
          },
          rowColor: (Loan loan) => loan.isOverdue ? AppColors.danger.withValues(alpha: 0.06) : null,
          columns: const ['Član', 'Knjiga', 'Primjerak', 'Posuđeno', 'Rok', 'Status', 'Akcije'],
          buildCells: (Loan loan) => [
            LoanMemberCell(loan: loan),
            LoanBookCell(loan: loan),
            Text(loan.inventoryCode!),
            Text(formatDate(loan.borrowedAt!)),
            Text(
              formatDate(loan.dueDate!),
              style: loan.isOverdue ? const TextStyle(color: AppColors.danger, fontWeight: FontWeight.w600) : null,
            ),
            loan.isOverdue ? const StatusBadge(label: 'Kasni', color: AppColors.danger) : StatusBadge.loan(loan.status),
            buildLoanActions(context, loan, const [LoanAction.returnBook]),
          ],
        ),
      ),
    ],
  );
}
