import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

class PickupCodeField extends StatefulWidget {
  const PickupCodeField({super.key});

  @override
  State<PickupCodeField> createState() => _PickupCodeFieldState();
}

class _PickupCodeFieldState extends State<PickupCodeField> {
  static final RegExp _codeFormat = RegExp(r'^[A-Za-z0-9]{8}$');

  final TextEditingController _code = TextEditingController();
  final FocusNode _focus = FocusNode();
  String? _error;
  bool _isSaving = false;

  @override
  void dispose() {
    _code.dispose();
    _focus.dispose();
    super.dispose();
  }

  Future<void> _pickup() async {
    final String code = _code.text.trim().toUpperCase();
    if (!_codeFormat.hasMatch(code)) {
      setState(() => _error = 'Kod ima 8 slova i brojeva, npr. K7M2Q9XA.');
      _focus.requestFocus();

      return;
    }

    setState(() {
      _error = null;
      _isSaving = true;
    });
    try {
      final Loan loan = await context.read<LoanProvider>().pickupByCode(code);
      _code.clear();
      if (mounted) {
        showMessage(
          context,
          'Knjiga "${loan.bookTitle}" (${loan.inventoryCode}) je preuzeta. '
          'Član: ${loan.userFullName}. Rok za povrat: ${formatDate(loan.dueDate!)}',
        );
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
        _focus.requestFocus();
      }
    }
  }

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Expanded(
        child: TextField(
          controller: _code,
          focusNode: _focus,
          readOnly: _isSaving,
          maxLength: 8,
          textCapitalization: TextCapitalization.characters,
          decoration: InputDecoration(
            labelText: 'Kod za preuzimanje',
            prefixIcon: const Icon(Icons.qr_code_scanner),
            helperText: 'Upišite kod sa članovog telefona ili ga skenirajte čitačem.',
            errorText: _error,
            errorMaxLines: 2,
            counterText: '',
          ),
          onChanged: (String _) {
            if (_error != null) {
              setState(() => _error = null);
            }
          },
          onSubmitted: (String _) => _pickup(),
        ),
      ),
      const SizedBox(width: 12),
      Padding(
        padding: const EdgeInsets.only(top: 4),
        child: FilledButton.icon(
          onPressed: _isSaving ? null : _pickup,
          icon: const Icon(Icons.shopping_bag_outlined),
          label: const Text('Označi preuzimanje'),
        ),
      ),
    ],
  );
}
