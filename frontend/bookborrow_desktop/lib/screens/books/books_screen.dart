import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/confirm_delete.dart';
import '../../widgets/paged_table.dart';
import '../references/reference_type.dart';
import 'book_copies_screen.dart';
import 'book_form.dart';

class BooksScreen extends StatefulWidget {
  const BooksScreen({super.key});

  @override
  State<BooksScreen> createState() => _BooksScreenState();
}

class _BooksScreenState extends State<BooksScreen> {
  late final BookProvider _books = context.read<BookProvider>();

  String _search = '';
  int? _categoryId;
  bool? _isAvailable;

  Future<void> _openForm([Book? book]) async {
    try {
      // Lista ne sadrži sliku, a snimanje bez slike bi je obrisalo, pa se prvo učitaju detalji.
      final Book? details = book == null ? null : await _books.getById(book.id);
      if (!mounted) {
        return;
      }

      final Book? saved = await showBookForm(context, book: details);
      if (saved != null && mounted) {
        showMessage(context, 'Knjiga "${saved.title}" je sačuvana.');
      }
    } on ApiException catch (exception) {
      if (mounted) {
        showError(context, exception);
      }
    }
  }

  Future<void> _openCopies(Book book) async {
    await Navigator.push(
      context,
      MaterialPageRoute<void>(builder: (BuildContext context) => BookCopiesScreen(book: book)),
    );
    _books.refresh();
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            flex: 2,
            child: SearchField(
              label: 'Pretraga po naslovu ili autoru',
              onChanged: (String text) => setState(() => _search = text),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: LookupDropdown<BookCategory>(
              provider: categoryType.provider(context),
              label: 'Kategorija',
              emptyLabel: 'Sve kategorije',
              itemOf: categoryType.itemOf,
              value: _categoryId,
              onChanged: (int? id) => setState(() => _categoryId = id),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<bool?>(
              initialValue: _isAvailable,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Dostupnost'),
              items: const [
                DropdownMenuItem<bool?>(value: null, child: Text('Sve knjige')),
                DropdownMenuItem<bool?>(value: true, child: Text('Dostupne')),
                DropdownMenuItem<bool?>(value: false, child: Text('Nedostupne')),
              ],
              onChanged: (bool? value) => setState(() => _isAvailable = value),
            ),
          ),
          const SizedBox(width: 24),
          FilledButton.icon(onPressed: _openForm, icon: const Icon(Icons.add), label: const Text('Dodaj knjigu')),
        ],
      ),
      const SizedBox(height: 16),
      Expanded(
        child: PagedTable<Book>(
          provider: _books,
          filter: {'FTS': _search, 'categoryId': _categoryId, 'isAvailable': _isAvailable},
          columns: const ['Knjiga', 'Autor', 'Kategorija', 'Godina', 'Slobodno', 'Status', 'Akcije'],
          buildCells: (Book book) => [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: ApiImage(
                    path: 'books/${book.id}/image',
                    title: book.title,
                    version: _books.revision,
                    width: 42,
                    height: 60,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(child: Text(book.title, maxLines: 3, overflow: TextOverflow.ellipsis)),
              ],
            ),
            Text(book.authorName, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(book.categoryName, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text('${book.publicationYear}'),
            Text('${book.availableCopies} / ${book.totalCopies}'),
            book.availableCopies > 0
                ? const StatusBadge(label: 'Dostupna', color: AppColors.success)
                : const StatusBadge(label: 'Nedostupna', color: AppColors.danger),
            _buildActions(book),
          ],
        ),
      ),
    ],
  );

  Widget _buildActions(Book book) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: 'Primjerci',
        icon: const Icon(Icons.library_books_outlined),
        onPressed: () => _openCopies(book),
      ),
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: 'Izmijeni',
        icon: const Icon(Icons.edit_outlined),
        onPressed: () => _openForm(book),
      ),
      IconButton(
        visualDensity: VisualDensity.compact,
        tooltip: book.totalCopies > 0 ? 'Knjiga ima primjerke, pa se ne može obrisati' : 'Obriši',
        icon: const Icon(Icons.delete_outline),
        onPressed: book.totalCopies > 0
            ? null
            : () => confirmDelete(context, name: book.title, delete: () => _books.delete(book.id)),
      ),
    ],
  );
}
