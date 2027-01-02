import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';

class FormDialog extends StatelessWidget {
  final String title;
  final GlobalKey<FormState> formKey;
  final bool isSaving;
  final String? error;
  final VoidCallback onSubmit;
  final double width;
  final String submitLabel;
  final Widget child;

  const FormDialog({
    super.key,
    required this.title,
    required this.formKey,
    required this.isSaving,
    required this.error,
    required this.onSubmit,
    required this.child,
    this.width = 440,
    this.submitLabel = 'Sačuvaj',
  });

  @override
  Widget build(BuildContext context) => Dialog(
    backgroundColor: AppColors.cream,
    child: SizedBox(
      width: width,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text(title, style: Theme.of(context).textTheme.titleLarge)),
                IconButton(tooltip: 'Zatvori', icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 16),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(top: 6),
                child: Form(key: formKey, autovalidateMode: AutovalidateMode.onUserInteractionIfError, child: child),
              ),
            ),
            if (error != null) ...[
              const SizedBox(height: 12),
              Semantics(
                liveRegion: true,
                child: Text(error!, style: const TextStyle(color: AppColors.danger)),
              ),
            ],
            const SizedBox(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                OutlinedButton(onPressed: () => Navigator.pop(context), child: const Text('Odustani')),
                const SizedBox(width: 12),
                FilledButton(
                  onPressed: isSaving ? null : onSubmit,
                  child: Text(isSaving ? 'Snimanje...' : submitLabel),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  );
}
