import 'dart:convert';
import 'dart:typed_data';

import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/form_dialog.dart';
import '../../widgets/image_field.dart';
import '../references/reference_form.dart';
import '../references/reference_type.dart';

/// Za izmjenu treba proslijediti detalje knjige (sa slikom), a ne red iz liste.
Future<Book?> showBookForm(BuildContext context, {Book? book}) => showDialog<Book>(
  context: context,
  barrierDismissible: false,
  builder: (BuildContext context) => _BookForm(book: book),
);

class _BookForm extends StatefulWidget {
  final Book? book;

  const _BookForm({this.book});

  @override
  State<_BookForm> createState() => _BookFormState();
}

class _BookFormState extends State<_BookForm> with FormSubmit {
  late final TextEditingController _title = TextEditingController(text: widget.book?.title);
  late final TextEditingController _isbn = TextEditingController(text: widget.book?.isbn);
  late final TextEditingController _year = TextEditingController(text: widget.book?.publicationYear.toString());
  late final TextEditingController _description = TextEditingController(text: widget.book?.description);
  final TextEditingController _copyCount = TextEditingController(text: '1');

  static const int _maxAuthors = 10;

  late List<(Key, int?)> _authors = [
    for (final int? id in widget.book?.authorIds ?? const [null]) (UniqueKey(), id),
  ];
  late int? _publisherId = widget.book?.publisherId;
  late int? _categoryId = widget.book?.categoryId;
  late Uint8List? _cover = widget.book?.coverImage == null ? null : base64Decode(widget.book!.coverImage!);
  bool _isLookingUp = false;
  String? _lookupError;
  String? _lookupHint;

  bool get _isNew => widget.book == null;

  @override
  void dispose() {
    _title.dispose();
    _isbn.dispose();
    _year.dispose();
    _description.dispose();
    _copyCount.dispose();
    super.dispose();
  }

  Future<Book> _save() {
    final BookProvider books = context.read<BookProvider>();
    final String description = _description.text.trim();
    final String isbn = Validators.normalizeIsbn(_isbn.text);
    final Map<String, Object?> request = {
      'title': _title.text.trim(),
      'isbn': isbn.isEmpty ? null : isbn,
      'authorIds': [for (final (Key _, int? id) in _authors) id],
      'publisherId': _publisherId,
      'categoryId': _categoryId,
      'publicationYear': int.parse(_year.text),
      'description': description.isEmpty ? null : description,
      'coverImage': _cover == null ? null : base64Encode(_cover!),
      if (_isNew) 'copyCount': int.parse(_copyCount.text),
    };

    return _isNew ? books.insert(request) : books.update(widget.book!.id, request);
  }

  Future<void> _lookupIsbn() async {
    final String isbn = Validators.normalizeIsbn(_isbn.text);
    final String? error = isbn.isEmpty ? 'Unesite ISBN.' : Validators.isbn(isbn);
    setState(() {
      _lookupError = error;
      _lookupHint = null;
    });
    if (error != null) {
      return;
    }

    setState(() => _isLookingUp = true);
    try {
      final IsbnLookup book = await context.read<BookProvider>().lookupIsbn(isbn);
      if (!mounted) {
        return;
      }

      final List<String> missing = [
        for (final String name in book.missingAuthorNames) 'autor $name',
        if (book.publisherId == null && book.publisherName != null) 'izdavač ${book.publisherName}',
      ];
      setState(() {
        _isbn.text = book.isbn;
        _title.text = book.title;
        _year.text = book.publicationYear?.toString() ?? _year.text;
        if (book.authorIds.isNotEmpty) {
          _authors = [for (final int id in book.authorIds) (UniqueKey(), id)];
        }
        _publisherId = book.publisherId ?? _publisherId;
        _cover = book.coverImage == null ? _cover : base64Decode(book.coverImage!);
        _lookupHint = missing.isEmpty
            ? 'Podaci su preuzeti. Provjerite ih i odaberite kategoriju.'
            : 'Nema u bazi: ${missing.join(', ')}. Dodajte ih dugmetom „+“.';
      });
    } on ApiException catch (exception) {
      if (mounted) {
        setState(() => _lookupError = exception.message);
      }
    } finally {
      if (mounted) {
        setState(() => _isLookingUp = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) => FormDialog(
    title: _isNew ? 'Nova knjiga' : 'Izmjena knjige',
    width: 820,
    formKey: formKey,
    isSaving: isSaving,
    error: formError,
    onSubmit: () => submit(_save),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 220,
          child: ImageField(
            image: _cover,
            serverError: serverErrors['coverImage'],
            onChanged: (Uint8List? image) => setState(() => _cover = image),
          ),
        ),
        const SizedBox(width: 24),
        Expanded(child: _buildFields()),
      ],
    ),
  );

  Widget _buildFields() => Column(
    children: [
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: _isbn,
              decoration: InputDecoration(
                labelText: 'ISBN (nije obavezan)',
                errorText: _lookupError,
                errorMaxLines: 2,
                helperText: _lookupHint,
                helperMaxLines: 2,
              ),
              validator: validator('isbn', Validators.isbn),
              onChanged: (String value) {
                if (_lookupError != null || _lookupHint != null) {
                  setState(() {
                    _lookupError = null;
                    _lookupHint = null;
                  });
                }
              },
              onFieldSubmitted: _isNew ? (String value) => _lookupIsbn() : null,
            ),
          ),
          if (_isNew) ...[
            const SizedBox(width: 8),
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: OutlinedButton.icon(
                onPressed: _isLookingUp ? null : _lookupIsbn,
                icon: _isLookingUp
                    ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Icon(Icons.download),
                label: const Text('Preuzmi podatke'),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _title,
        autofocus: true,
        maxLength: 200,
        decoration: const InputDecoration(labelText: 'Naslov'),
        validator: validator('title', Validators.required('Naslov je obavezan.')),
      ),
      const SizedBox(height: 8),
      _buildAuthors(),
      _buildLookup<Publisher>(
        type: publisherType,
        field: 'publisherId',
        requiredMessage: 'Izdavač je obavezan.',
        value: _publisherId,
        onChanged: (int? id) => _publisherId = id,
      ),
      _buildLookup<BookCategory>(
        type: categoryType,
        field: 'categoryId',
        requiredMessage: 'Kategorija je obavezna.',
        value: _categoryId,
        onChanged: (int? id) => _categoryId = id,
      ),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: TextFormField(
              controller: _year,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Godina izdanja'),
              validator: validator(
                'publicationYear',
                Validators.integer(
                  min: 1000,
                  max: DateTime.now().year,
                  message: 'Unesite godinu od 1000 do ${DateTime.now().year}.',
                ),
              ),
            ),
          ),
          if (_isNew) ...[
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _copyCount,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Broj primjeraka'),
                validator: validator(
                  'copyCount',
                  Validators.integer(min: 0, max: 100, message: 'Unesite broj od 0 do 100.'),
                ),
              ),
            ),
          ],
        ],
      ),
      const SizedBox(height: 16),
      TextFormField(
        controller: _description,
        maxLength: 2000,
        minLines: 3,
        maxLines: 6,
        decoration: const InputDecoration(labelText: 'Opis (nije obavezan)', alignLabelWithHint: true),
        validator: validator('description'),
      ),
    ],
  );

  Widget _buildAuthors() => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Column(
      children: [
        for (int index = 0; index < _authors.length; index++)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: LookupDropdown<Author>(
                    key: _authors[index].$1,
                    provider: authorType.provider(context),
                    label: _authors.length == 1 ? 'Autor' : 'Autor ${index + 1}',
                    itemOf: authorType.itemOf,
                    value: _authors[index].$2,
                    onChanged: (int? id) => setState(() => _authors[index] = (_authors[index].$1, id)),
                    validator: index == 0 ? validator('authorIds', _validateAuthor(index)) : _validateAuthor(index),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  tooltip: _authors.length == 1 ? 'Knjiga mora imati bar jednog autora' : 'Ukloni autora',
                  icon: const Icon(Icons.remove_circle_outline),
                  onPressed: _authors.length == 1 ? null : () => setState(() => _authors.removeAt(index)),
                ),
              ],
            ),
          ),
        Row(
          children: [
            Tooltip(
              message: _authors.length < _maxAuthors ? '' : 'Knjiga može imati najviše $_maxAuthors autora',
              child: TextButton.icon(
                onPressed: _authors.length < _maxAuthors
                    ? () => setState(() => _authors.add((UniqueKey(), null)))
                    : null,
                icon: const Icon(Icons.person_add_alt),
                label: const Text('Dodaj još jednog autora'),
              ),
            ),
            const Spacer(),
            IconButton(
              tooltip: 'Autor: novi unos',
              icon: const Icon(Icons.add),
              onPressed: () async {
                final Author? created = await showReferenceForm<Author>(context, authorType);
                if (created == null || !mounted) {
                  return;
                }

                setState(() {
                  final int emptyIndex = _authors.indexWhere(((Key, int?) author) => author.$2 == null);
                  if (emptyIndex >= 0) {
                    _authors[emptyIndex] = (UniqueKey(), created.id);
                  } else if (_authors.length < _maxAuthors) {
                    _authors.add((UniqueKey(), created.id));
                  }
                });
              },
            ),
          ],
        ),
      ],
    ),
  );

  FormFieldValidator<int> _validateAuthor(int index) => (int? id) {
    if (id == null) {
      return index == 0 ? 'Autor je obavezan.' : 'Odaberite autora ili uklonite ovo polje.';
    }
    if (_authors.take(index).any(((Key, int?) author) => author.$2 == id)) {
      return 'Ovaj autor je već odabran.';
    }

    return null;
  };

  Widget _buildLookup<T>({
    required ReferenceType<T> type,
    required String field,
    required String requiredMessage,
    required int? value,
    required ValueChanged<int?> onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(bottom: 16),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: LookupDropdown<T>(
            provider: type.provider(context),
            label: type.itemLabel,
            itemOf: type.itemOf,
            value: value,
            onChanged: (int? id) => setState(() => onChanged(id)),
            validator: validator(field, (int? id) => id == null ? requiredMessage : null),
          ),
        ),
        const SizedBox(width: 8),
        IconButton(
          tooltip: '${type.itemLabel}: novi unos',
          icon: const Icon(Icons.add),
          onPressed: () async {
            final T? created = await showReferenceForm<T>(context, type);
            if (created != null && mounted) {
              setState(() => onChanged(type.itemOf(created).$1));
            }
          },
        ),
      ],
    ),
  );
}
