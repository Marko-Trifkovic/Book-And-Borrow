import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/confirm_delete.dart';
import '../../widgets/paged_table.dart';
import 'news_form.dart';

class NewsScreen extends StatefulWidget {
  const NewsScreen({super.key});

  @override
  State<NewsScreen> createState() => _NewsScreenState();
}

class _NewsScreenState extends State<NewsScreen> {
  late final NewsProvider _news = context.read<NewsProvider>();

  String _search = '';

  Future<void> _openForm([News? news]) async {
    try {
      final News? details = news == null ? null : await _news.getById(news.id);
      if (!mounted) {
        return;
      }

      final News? saved = await showNewsForm(context, news: details);
      if (saved != null && mounted) {
        showMessage(context, 'Vijest "${saved.title}" je sačuvana.');
      }
    } on ApiException catch (exception) {
      if (mounted) {
        showError(context, exception);
      }
    }
  }

  @override
  Widget build(BuildContext context) => Column(
    children: [
      Row(
        children: [
          Expanded(
            child: SearchField(
              label: 'Pretraga po naslovu ili tekstu',
              onChanged: (String text) => setState(() => _search = text),
            ),
          ),
          const SizedBox(width: 24),
          FilledButton.icon(onPressed: _openForm, icon: const Icon(Icons.add), label: const Text('Dodaj vijest')),
        ],
      ),
      const SizedBox(height: 16),
      Expanded(
        child: PagedTable<News>(
          provider: _news,
          filter: {'FTS': _search},
          columns: const ['Vijest', 'Tekst', 'Autor', 'Objavljeno', 'Akcije'],
          buildCells: (News news) => [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: ApiImage(
                    path: 'news/${news.id}/image',
                    title: news.title,
                    version: _news.revision,
                    width: 72,
                    height: 48,
                  ),
                ),
                const SizedBox(width: 12),
                Flexible(child: Text(news.title, maxLines: 3, overflow: TextOverflow.ellipsis)),
              ],
            ),
            Text(news.body, maxLines: 2, overflow: TextOverflow.ellipsis),
            Text(news.authorName),
            Text(formatDate(news.publishedAt)),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Izmijeni',
                  icon: const Icon(Icons.edit_outlined),
                  onPressed: () => _openForm(news),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Obriši',
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => confirmDelete(context, name: news.title, delete: () => _news.delete(news.id)),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
