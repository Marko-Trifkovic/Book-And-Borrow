import 'dart:convert';
import 'dart:typed_data';

import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/form_dialog.dart';
import '../../widgets/image_field.dart';

Future<News?> showNewsForm(BuildContext context, {News? news}) => showDialog<News>(
  context: context,
  barrierDismissible: false,
  builder: (BuildContext context) => _NewsForm(news: news),
);

class _NewsForm extends StatefulWidget {
  final News? news;

  const _NewsForm({this.news});

  @override
  State<_NewsForm> createState() => _NewsFormState();
}

class _NewsFormState extends State<_NewsForm> with FormSubmit {
  late final TextEditingController _title = TextEditingController(text: widget.news?.title);
  late final TextEditingController _body = TextEditingController(text: widget.news?.body);
  late Uint8List? _image = widget.news?.image == null ? null : base64Decode(widget.news!.image!);

  @override
  void dispose() {
    _title.dispose();
    _body.dispose();
    super.dispose();
  }

  Future<News> _save() {
    final NewsProvider news = context.read<NewsProvider>();
    final Map<String, Object?> request = {
      'title': _title.text.trim(),
      'body': _body.text.trim(),
      'image': _image == null ? null : base64Encode(_image!),
    };

    return widget.news == null ? news.insert(request) : news.update(widget.news!.id, request);
  }

  @override
  Widget build(BuildContext context) => FormDialog(
    title: widget.news == null ? 'Nova vijest' : 'Izmjena vijesti',
    width: 820,
    formKey: formKey,
    isSaving: isSaving,
    error: formError,
    onSubmit: () => submit(_save),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 260,
          child: ImageField(
            image: _image,
            height: 180,
            serverError: serverErrors['image'],
            onChanged: (Uint8List? image) => setState(() => _image = image),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(
          child: Column(
            children: [
              TextFormField(
                controller: _title,
                autofocus: true,
                maxLength: 200,
                decoration: const InputDecoration(labelText: 'Naslov'),
                validator: validator('title', Validators.required('Naslov je obavezan.')),
              ),
              const SizedBox(height: 8),
              TextFormField(
                controller: _body,
                maxLength: 4000,
                minLines: 8,
                maxLines: 14,
                decoration: const InputDecoration(labelText: 'Tekst', alignLabelWithHint: true),
                validator: validator('body', Validators.required('Tekst vijesti je obavezan.')),
              ),
            ],
          ),
        ),
      ],
    ),
  );
}
