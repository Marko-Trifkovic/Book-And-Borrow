import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/paged_table.dart';

class FinesScreen extends StatefulWidget {
  const FinesScreen({super.key});

  @override
  State<FinesScreen> createState() => _FinesScreenState();
}

class _FinesScreenState extends State<FinesScreen> {
  String _search = '';
  bool? _isPaid = false;

  Future<void> _pay(Fine fine) async {
    final FineProvider fines = context.read<FineProvider>();
    final bool confirmed = await showConfirmDialog(
      context,
      title: 'Naplati kaznu',
      message:
          'Je li član platio kaznu na pultu?\n\nČlan: ${fine.userFullName}\nKnjiga: ${fine.bookTitle}\n'
          'Iznos: ${formatMoney(fine.amount)}',
      confirmLabel: 'Naplati',
    );
    if (!confirmed) {
      return;
    }

    try {
      await fines.pay(fine.id);
      if (mounted) {
        showMessage(context, 'Kazna je naplaćena.');
      }
    } on ApiException catch (exception) {
      fines.refresh();
      if (mounted) {
        showError(context, exception);
      }
    }
  }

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
            child: DropdownButtonFormField<bool?>(
              initialValue: _isPaid,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Status'),
              items: const [
                DropdownMenuItem<bool?>(value: null, child: Text('Sve kazne')),
                DropdownMenuItem<bool?>(value: false, child: Text('Neplaćene')),
                DropdownMenuItem<bool?>(value: true, child: Text('Plaćene')),
              ],
              onChanged: (bool? value) => setState(() => _isPaid = value),
            ),
          ),
        ],
      ),
      const SizedBox(height: 16),
      Expanded(
        child: PagedTable<Fine>(
          provider: context.read<FineProvider>(),
          filter: {'FTS': _search, 'isPaid': _isPaid},
          columns: const ['Član', 'Knjiga', 'Rok', 'Vraćeno', 'Kašnjenje', 'Iznos', 'Status', 'Akcije'],
          buildCells: (Fine fine) => [
            Text(fine.userFullName),
            Text(fine.bookTitle),
            Text(formatDate(fine.dueDate)),
            Text(formatDate(fine.returnedAt)),
            Text('${fine.daysLate} d.'),
            Text(formatMoney(fine.amount), style: const TextStyle(fontWeight: FontWeight.w600)),
            fine.paidAt == null
                ? const StatusBadge(label: 'Neplaćena', color: AppColors.danger)
                : StatusBadge(label: 'Plaćena ${formatDate(fine.paidAt!)}', color: AppColors.success),
            IconButton(
              visualDensity: VisualDensity.compact,
              tooltip: fine.paidAt == null ? 'Naplati' : 'Kazna je već naplaćena',
              color: AppColors.success,
              icon: const Icon(Icons.payments_outlined),
              onPressed: fine.paidAt == null ? () => _pay(fine) : null,
            ),
          ],
        ),
      ),
    ],
  );
}
