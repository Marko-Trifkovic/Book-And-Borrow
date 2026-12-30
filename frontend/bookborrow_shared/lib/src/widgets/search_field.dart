import 'dart:async';

import 'package:material_ui/material_ui.dart';

/// Javlja promjenu tek kad korisnik kratko prestane kucati, da se ne šalje zahtjev za svako slovo.
class SearchField extends StatefulWidget {
  final String label;
  final ValueChanged<String> onChanged;

  const SearchField({super.key, required this.label, required this.onChanged});

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _onChanged(String text) {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 400), () => widget.onChanged(text.trim()));
  }

  @override
  Widget build(BuildContext context) => TextField(
    decoration: InputDecoration(labelText: widget.label, prefixIcon: const Icon(Icons.search)),
    onChanged: _onChanged,
  );
}
