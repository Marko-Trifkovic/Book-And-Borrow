import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';

import '../../widgets/confirm_delete.dart';
import '../../widgets/paged_table.dart';
import 'reference_form.dart';
import 'reference_type.dart';

class ReferencesScreen extends StatelessWidget {
  const ReferencesScreen({super.key});

  @override
  Widget build(BuildContext context) => DefaultTabController(
    length: 5,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TabBar(
          isScrollable: true,
          tabAlignment: TabAlignment.start,
          tabs: [
            Tab(text: 'Kategorije'),
            Tab(text: 'Autori'),
            Tab(text: 'Izdavači'),
            Tab(text: 'Gradovi'),
            Tab(text: 'Države'),
          ],
        ),
        Expanded(
          child: TabBarView(
            children: [
              _ReferenceTab<BookCategory>(type: categoryType),
              _ReferenceTab<Author>(type: authorType),
              _ReferenceTab<Publisher>(type: publisherType),
              _ReferenceTab<City>(type: cityType),
              _ReferenceTab<Country>(type: countryType),
            ],
          ),
        ),
      ],
    ),
  );
}

class _ReferenceTab<T> extends StatefulWidget {
  final ReferenceType<T> type;

  const _ReferenceTab({required this.type});

  @override
  State<_ReferenceTab<T>> createState() => _ReferenceTabState<T>();
}

class _ReferenceTabState<T> extends State<_ReferenceTab<T>> {
  String _search = '';

  Future<void> _openForm([T? item]) async {
    final T? saved = await showReferenceForm<T>(context, widget.type, item: item);
    if (saved != null && mounted) {
      showMessage(context, '"${widget.type.itemOf(saved).$2}" je sačuvano.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final ReferenceType<T> type = widget.type;
    final BaseProvider<T> provider = type.provider(context);

    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        children: [
          Row(
            children: [
              SizedBox(
                width: 320,
                child: SearchField(label: 'Pretraga', onChanged: (String text) => setState(() => _search = text)),
              ),
              const Spacer(),
              FilledButton.icon(onPressed: _openForm, icon: const Icon(Icons.add), label: const Text('Dodaj')),
            ],
          ),
          const SizedBox(height: 16),
          Expanded(
            child: PagedTable<T>(
              provider: provider,
              filter: {'FTS': _search},
              columns: [
                for (final ReferenceField<T> field in type.fields) field.label,
                if (type.countryOf != null) 'Država',
                'Akcije',
              ],
              buildCells: (T item) => [
                for (final ReferenceField<T> field in type.fields)
                  Text(field.valueOf(item), overflow: TextOverflow.ellipsis),
                if (type.countryOf != null) Text(type.countryOf!(item).$2, overflow: TextOverflow.ellipsis),
                Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Izmijeni',
                      icon: const Icon(Icons.edit_outlined),
                      onPressed: () => _openForm(item),
                    ),
                    IconButton(
                      visualDensity: VisualDensity.compact,
                      tooltip: 'Obriši',
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => confirmDelete(
                        context,
                        name: type.itemOf(item).$2,
                        delete: () => provider.delete(type.itemOf(item).$1),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
