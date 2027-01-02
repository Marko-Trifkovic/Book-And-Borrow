import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';

class DateField extends StatelessWidget {
  final String label;
  final DateTime? value;
  final DateTime? firstDate;
  final DateTime? lastDate;
  final bool canClear;
  final ValueChanged<DateTime?> onChanged;

  const DateField({
    super.key,
    required this.label,
    required this.value,
    this.firstDate,
    this.lastDate,
    this.canClear = true,
    required this.onChanged,
  });

  Future<void> _pick(BuildContext context) async {
    final DateTime today = DateUtils.dateOnly(DateTime.now());
    final DateTime first = firstDate ?? DateTime(2000);
    final DateTime last = lastDate ?? DateTime(today.year + 1, 12, 31);
    DateTime initial = value ?? today;
    if (initial.isBefore(first)) {
      initial = first;
    }
    if (initial.isAfter(last)) {
      initial = last;
    }

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: first,
      lastDate: last,
    );
    if (picked != null) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) => InkWell(
    borderRadius: BorderRadius.circular(10),
    onTap: () => _pick(context),
    child: InputDecorator(
      isEmpty: value == null,
      decoration: InputDecoration(
        labelText: label,
        suffixIcon: value == null || !canClear
            ? const Icon(Icons.calendar_today_outlined)
            : IconButton(tooltip: 'Ukloni datum', icon: const Icon(Icons.close), onPressed: () => onChanged(null)),
      ),
      child: value == null ? null : Text(formatDate(value!), maxLines: 1, overflow: TextOverflow.ellipsis),
    ),
  );
}
