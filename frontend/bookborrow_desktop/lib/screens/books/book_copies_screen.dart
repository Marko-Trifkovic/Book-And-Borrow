import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/confirm_delete.dart';
import '../../widgets/form_dialog.dart';
import '../../widgets/paged_table.dart';

class BookCopiesScreen extends StatefulWidget {
  final Book book;

  const BookCopiesScreen({super.key, required this.book});

  @override
  State<BookCopiesScreen> createState() => _BookCopiesScreenState();
}

class _BookCopiesScreenState extends State<BookCopiesScreen> {
  late final BookCopyProvider _copies = context.read<BookCopyProvider>();

  String _search = '';
  BookCopyStatus? _status;

  Future<void> _add() async {
    final BookCopy? copy = await showDialog<BookCopy>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) => _CopyForm(bookId: widget.book.id),
    );
    if (copy != null && mounted) {
      showMessage(context, 'Primjerak ${copy.inventoryCode} je dodan.');
    }
  }

  Future<void> _setLost(BookCopy copy, bool isLost) async {
    final bool confirmed = await showConfirmDialog(
      context,
      title: isLost ? 'Izgubljen primjerak' : 'Vraćanje u fond',
      message: isLost
          ? 'Želite li primjerak ${copy.inventoryCode} označiti kao izgubljen?'
          : 'Želite li primjerak ${copy.inventoryCode} vratiti u fond kao slobodan?',
      confirmLabel: isLost ? 'Označi izgubljen' : 'Vrati u fond',
      isDestructive: isLost,
    );
    if (!confirmed) {
      return;
    }

    try {
      await _copies.update(copy.id, {'inventoryCode': copy.inventoryCode, 'status': isLost ? 'Lost' : 'Available'});
      if (mounted) {
        showMessage(context, 'Status primjerka ${copy.inventoryCode} je promijenjen.');
      }
    } on ApiException catch (exception) {
      if (mounted) {
        showError(context, exception);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: Text('Primjerci: ${widget.book.title}')),
    body: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 320,
                child: SearchField(
                  label: 'Pretraga po inventarnom broju',
                  onChanged: (String text) => setState(() => _search = text),
                ),
              ),
              const SizedBox(width: 12),
              SizedBox(
                width: 220,
                child: DropdownButtonFormField<BookCopyStatus?>(
                  initialValue: _status,
                  decoration: const InputDecoration(labelText: 'Status'),
                  items: [
                    const DropdownMenuItem<BookCopyStatus?>(value: null, child: Text('Svi statusi')),
                    for (final BookCopyStatus status in BookCopyStatus.values)
                      DropdownMenuItem<BookCopyStatus?>(value: status, child: Text(status.label)),
                  ],
                  onChanged: (BookCopyStatus? status) => setState(() => _status = status),
                ),
              ),
              const Spacer(),
              FilledButton.icon(onPressed: _add, icon: const Icon(Icons.add), label: const Text('Dodaj primjerak')),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: PagedTable<BookCopy>(
              provider: _copies,
              filter: {'bookId': widget.book.id, 'FTS': _search, 'status': _status?.name},
              columns: const ['Inventarni broj', 'Status', 'Akcije'],
              buildCells: (BookCopy copy) => [
                Text(copy.inventoryCode),
                StatusBadge.copy(copy.status),
                _buildActions(copy),
              ],
            ),
          ),
        ],
      ),
    ),
  );

  Widget _buildActions(BookCopy copy) {
    final bool isInUse = copy.status == BookCopyStatus.borrowed || copy.status == BookCopyStatus.reserved;
    final bool isLost = copy.status == BookCopyStatus.lost;
    const String inUseMessage = 'Primjerak je posuđen ili rezervisan';

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: isInUse ? inUseMessage : (isLost ? 'Vrati u fond' : 'Označi izgubljen'),
          icon: Icon(isLost ? Icons.settings_backup_restore : Icons.report_gmailerrorred),
          onPressed: isInUse ? null : () => _setLost(copy, !isLost),
        ),
        IconButton(
          visualDensity: VisualDensity.compact,
          tooltip: isInUse ? inUseMessage : 'Obriši',
          icon: const Icon(Icons.delete_outline),
          onPressed: isInUse
              ? null
              : () => confirmDelete(context, name: copy.inventoryCode, delete: () => _copies.delete(copy.id)),
        ),
      ],
    );
  }
}

class _CopyForm extends StatefulWidget {
  final int bookId;

  const _CopyForm({required this.bookId});

  @override
  State<_CopyForm> createState() => _CopyFormState();
}

class _CopyFormState extends State<_CopyForm> with FormSubmit {
  final TextEditingController _code = TextEditingController();

  @override
  void dispose() {
    _code.dispose();
    super.dispose();
  }

  Future<BookCopy> _save() =>
      context.read<BookCopyProvider>().insert({'bookId': widget.bookId, 'inventoryCode': _code.text.trim()});

  @override
  Widget build(BuildContext context) => FormDialog(
    title: 'Novi primjerak',
    formKey: formKey,
    isSaving: isSaving,
    error: formError,
    onSubmit: () => submit(_save),
    child: TextFormField(
      controller: _code,
      autofocus: true,
      maxLength: 20,
      decoration: const InputDecoration(labelText: 'Inventarni broj', hintText: 'npr. NA-061'),
      validator: validator('inventoryCode', Validators.required('Inventarni broj je obavezan, npr. NA-061.')),
      onFieldSubmitted: (String value) => submit(_save),
    ),
  );
}
