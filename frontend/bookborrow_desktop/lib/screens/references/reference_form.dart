import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/form_dialog.dart';
import 'reference_type.dart';

/// Vraća sačuvani zapis ili null ako se odustane.
Future<T?> showReferenceForm<T>(BuildContext context, ReferenceType<T> type, {T? item}) => showDialog<T>(
  context: context,
  barrierDismissible: false,
  builder: (BuildContext context) => _ReferenceForm<T>(type: type, item: item),
);

class _ReferenceForm<T> extends StatefulWidget {
  final ReferenceType<T> type;
  final T? item;

  const _ReferenceForm({required this.type, this.item});

  @override
  State<_ReferenceForm<T>> createState() => _ReferenceFormState<T>();
}

class _ReferenceFormState<T> extends State<_ReferenceForm<T>> with FormSubmit {
  late final Map<String, TextEditingController> _controllers = {
    for (final ReferenceField<T> field in widget.type.fields)
      field.name: TextEditingController(text: widget.item == null ? '' : field.valueOf(widget.item as T)),
  };
  late int? _countryId = widget.item == null ? null : widget.type.countryOf?.call(widget.item as T).$1;

  @override
  void dispose() {
    for (final TextEditingController controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  Future<T> _save() {
    final BaseProvider<T> provider = widget.type.provider(context);
    final Map<String, Object?> request = {
      for (final MapEntry<String, TextEditingController> entry in _controllers.entries)
        entry.key: entry.value.text.trim(),
      if (widget.type.countryOf != null) 'countryId': _countryId,
    };
    final T? item = widget.item;

    return item == null ? provider.insert(request) : provider.update(widget.type.itemOf(item).$1, request);
  }

  @override
  Widget build(BuildContext context) => FormDialog(
    title: widget.item == null ? '${widget.type.itemLabel}: novi unos' : '${widget.type.itemLabel}: izmjena',
    formKey: formKey,
    isSaving: isSaving,
    error: formError,
    onSubmit: () => submit(_save),
    child: Column(
      children: [
        for (final (int index, ReferenceField<T> field) in widget.type.fields.indexed) ...[
          TextFormField(
            controller: _controllers[field.name],
            autofocus: index == 0,
            maxLength: field.maxLength,
            decoration: InputDecoration(labelText: field.label),
            validator: validator(field.name, Validators.required(field.requiredMessage)),
            onFieldSubmitted: (String value) => submit(_save),
          ),
          const SizedBox(height: 8),
        ],
        if (widget.type.countryOf != null)
          LookupDropdown<Country>(
            provider: countryType.provider(context),
            label: 'Država',
            itemOf: countryType.itemOf,
            value: _countryId,
            onChanged: (int? id) => setState(() => _countryId = id),
            validator: validator('countryId', (int? id) => id == null ? 'Država je obavezna.' : null),
          ),
      ],
    ),
  );
}
