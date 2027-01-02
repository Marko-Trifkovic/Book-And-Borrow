import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/form_dialog.dart';

Future<Loan?> showLoanRejectForm(BuildContext context, Loan loan) => showDialog<Loan>(
  context: context,
  barrierDismissible: false,
  builder: (BuildContext context) => _LoanRejectForm(loan: loan),
);

class _LoanRejectForm extends StatefulWidget {
  final Loan loan;

  const _LoanRejectForm({required this.loan});

  @override
  State<_LoanRejectForm> createState() => _LoanRejectFormState();
}

class _LoanRejectFormState extends State<_LoanRejectForm> with FormSubmit {
  final TextEditingController _reason = TextEditingController();

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  Future<Loan> _save() =>
      context.read<LoanProvider>().execute(widget.loan.id, 'Reject', {'reason': _reason.text.trim()});

  @override
  Widget build(BuildContext context) => FormDialog(
    title: 'Odbijanje zahtjeva',
    formKey: formKey,
    isSaving: isSaving,
    error: formError,
    submitLabel: 'Odbij',
    onSubmit: () => submit(_save),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text('Član: ${widget.loan.userFullName}\nKnjiga: ${widget.loan.bookTitle}'),
        const SizedBox(height: 16),
        TextFormField(
          controller: _reason,
          autofocus: true,
          maxLength: 500,
          minLines: 3,
          maxLines: 5,
          decoration: const InputDecoration(
            labelText: 'Razlog',
            helperText: 'Član dobija razlog u obavijesti.',
            alignLabelWithHint: true,
          ),
          validator: validator('reason', Validators.required('Razlog odbijanja je obavezan.')),
        ),
      ],
    ),
  );
}
