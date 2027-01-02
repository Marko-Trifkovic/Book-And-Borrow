import 'dart:typed_data';

import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:file_picker/file_picker.dart';
import 'package:material_ui/material_ui.dart';

class ImageField extends StatefulWidget {
  final Uint8List? image;
  final String? serverError;
  final double height;
  final ValueChanged<Uint8List?> onChanged;

  const ImageField({super.key, required this.image, required this.onChanged, this.serverError, this.height = 300});

  @override
  State<ImageField> createState() => _ImageFieldState();
}

class _ImageFieldState extends State<ImageField> {
  static const int _maxImageBytes = 2 * 1024 * 1024;

  String? _sizeError;

  Future<void> _pick() async {
    final PlatformFile? file = await FilePicker.pickFile(
      dialogTitle: 'Odaberite sliku',
      type: FileType.custom,
      allowedExtensions: ['jpg', 'jpeg', 'png'],
    );
    if (file == null) {
      return;
    }

    final Uint8List bytes = await file.readAsBytes();
    if (!mounted) {
      return;
    }

    setState(() => _sizeError = bytes.length > _maxImageBytes ? 'Slika može imati najviše 2 MB.' : null);
    if (_sizeError == null) {
      widget.onChanged(bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    final String? error = _sizeError ?? widget.serverError;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          height: widget.height,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: AppColors.border),
            borderRadius: BorderRadius.circular(10),
          ),
          child: widget.image == null
              ? const Center(
                  child: Text('Nema slike', style: TextStyle(color: AppColors.muted)),
                )
              : Image.memory(
                  widget.image!,
                  fit: BoxFit.cover,
                  semanticLabel: 'Odabrana slika',
                  errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) =>
                      const Center(child: Text('Slika se ne može prikazati')),
                ),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _pick,
          icon: const Icon(Icons.upload),
          label: Text(widget.image == null ? 'Odaberi sliku' : 'Promijeni sliku'),
        ),
        if (widget.image != null)
          TextButton(
            onPressed: () {
              setState(() => _sizeError = null);
              widget.onChanged(null);
            },
            child: const Text('Ukloni sliku'),
          ),
        const Text('JPG ili PNG, do 2 MB', style: TextStyle(color: AppColors.muted, fontSize: 12)),
        if (error != null) Text(error, style: const TextStyle(color: AppColors.danger, fontSize: 12)),
      ],
    );
  }
}
