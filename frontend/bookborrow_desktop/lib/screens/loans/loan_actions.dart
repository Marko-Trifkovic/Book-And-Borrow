import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'loan_details_dialog.dart';
import 'loan_reject_form.dart';

enum LoanAction {
  approve(
    'Approve',
    'Odobri',
    Icons.check_circle_outline,
    question: 'Želite li odobriti zahtjev?',
    success: 'Zahtjev je odobren.',
  ),
  reject('Reject', 'Odbij', Icons.highlight_off, question: '', success: 'Zahtjev je odbijen.', isDestructive: true),
  pickup(
    'Pickup',
    'Označi preuzimanje',
    Icons.shopping_bag_outlined,
    question: 'Je li član preuzeo knjigu? Rok za povrat počinje danas.',
    success: 'Knjiga je označena kao preuzeta.',
  ),
  returnBook(
    'Return',
    'Označi povrat',
    Icons.assignment_turned_in_outlined,
    question: 'Je li član vratio knjigu?',
    success: 'Knjiga je označena kao vraćena.',
  ),
  cancel(
    'Cancel',
    'Otkaži',
    Icons.block,
    question: 'Želite li otkazati zahtjev? Otkazivanje se ne može poništiti.',
    success: 'Zahtjev je otkazan.',
    isDestructive: true,
  );

  const LoanAction(
    this.apiName,
    this.label,
    this.icon, {
    required this.question,
    required this.success,
    this.isDestructive = false,
  });

  final String apiName;
  final String label;
  final IconData icon;
  final String question;
  final String success;
  final bool isDestructive;
}

Widget buildLoanActions(BuildContext context, Loan loan, [List<LoanAction> actions = const []]) => Row(
  mainAxisSize: MainAxisSize.min,
  children: [
    for (final LoanAction action in actions)
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: loan.allowedActions.contains(action.apiName)
            ? action.label
            : '${action.label}: nije moguće u statusu "${loan.status.label}"',
        color: action.isDestructive ? AppColors.danger : AppColors.success,
        icon: Icon(action.icon),
        onPressed: loan.allowedActions.contains(action.apiName) ? () => _run(context, loan, action) : null,
      ),
    IconButton(
      visualDensity: VisualDensity.compact,
      tooltip: 'Detalji',
      icon: const Icon(Icons.info_outline),
      onPressed: () => showLoanDetails(context, loan),
    ),
  ],
);

Future<void> _run(BuildContext context, Loan loan, LoanAction action) async {
  final LoanProvider loans = context.read<LoanProvider>();
  if (action == LoanAction.reject) {
    final Loan? rejected = await showLoanRejectForm(context, loan);
    if (rejected != null && context.mounted) {
      showMessage(context, action.success);
    }

    return;
  }

  final bool confirmed = await showConfirmDialog(
    context,
    title: action.label,
    message: '${action.question}\n\nČlan: ${loan.userFullName}\nKnjiga: ${loan.bookTitle}',
    confirmLabel: action == LoanAction.cancel ? 'Otkaži zahtjev' : action.label,
    isDestructive: action.isDestructive,
  );
  if (!confirmed) {
    return;
  }

  try {
    final Loan updated = await loans.execute(loan.id, action.apiName);
    if (context.mounted) {
      showMessage(context, switch (action) {
        LoanAction.approve => '${action.success} Primjerak: ${updated.inventoryCode}.',
        LoanAction.returnBook when updated.fineAmount != null =>
          '${action.success} Kasni, pa je članu zadužena kazna od ${formatMoney(updated.fineAmount!)}.',
        _ => action.success,
      });
    }
  } on ApiException catch (exception) {
    loans.refresh();
    if (context.mounted) {
      showError(context, exception);
    }
  }
}
