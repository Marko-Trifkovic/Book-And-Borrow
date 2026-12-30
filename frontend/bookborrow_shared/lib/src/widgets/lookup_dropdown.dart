import 'package:material_ui/material_ui.dart';

import '../api/api_exception.dart';
import '../providers/base_provider.dart';

/// Dropdown koji se puni iz baze i sam osvježi kad se doda novi zapis.
class LookupDropdown<T> extends StatefulWidget {
  final BaseProvider<T> provider;
  final String label;
  final (int, String) Function(T) itemOf;
  final int? value;
  final ValueChanged<int?> onChanged;
  final FormFieldValidator<int>? validator;

  /// Naziv prve stavke bez vrijednosti, npr. "Sve kategorije" u filteru.
  final String? emptyLabel;

  const LookupDropdown({
    super.key,
    required this.provider,
    required this.label,
    required this.itemOf,
    required this.value,
    required this.onChanged,
    this.validator,
    this.emptyLabel,
  });

  @override
  State<LookupDropdown<T>> createState() => _LookupDropdownState<T>();
}

class _LookupDropdownState<T> extends State<LookupDropdown<T>> {
  List<(int, String)> _items = [];
  String? _error;

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    widget.provider.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    try {
      final List<(int, String)> items = (await widget.provider.getAll()).map(widget.itemOf).toList()
        ..sort(((int, String) a, (int, String) b) => a.$2.toLowerCase().compareTo(b.$2.toLowerCase()));
      if (mounted) {
        setState(() {
          _items = items;
          _error = null;
        });
      }
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _error = exception.message);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isLoaded = _items.any(((int, String) item) => item.$1 == widget.value);

    return DropdownButtonFormField<int?>(
      // Dok se lista učitava, vrijednost koje još nema među stavkama bi srušila dropdown.
      initialValue: isLoaded ? widget.value : null,
      isExpanded: true,
      menuMaxHeight: 400,
      decoration: InputDecoration(
        labelText: widget.label,
        errorText: _error,
        prefixIcon: _error == null
            ? null
            : IconButton(tooltip: 'Učitaj ponovo', icon: const Icon(Icons.refresh), onPressed: _load),
      ),
      items: [
        if (widget.emptyLabel != null) DropdownMenuItem<int?>(value: null, child: Text(widget.emptyLabel!)),
        for (final (int id, String label) in _items)
          DropdownMenuItem<int?>(
            value: id,
            child: Text(label, overflow: TextOverflow.ellipsis),
          ),
      ],
      onChanged: widget.onChanged,
      validator: widget.validator,
    );
  }
}
