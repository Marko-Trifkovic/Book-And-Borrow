import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../api/api_client.dart';
import '../theme.dart';

/// Slika sa API-ja (npr. "books/5/image"); ako je nema, prikazuje prvo slovo naslova.
class ApiImage extends StatelessWidget {
  final String path;
  final String title;
  final int version;
  final double? width;
  final double? height;

  const ApiImage({super.key, required this.path, required this.title, this.version = 0, this.width, this.height});

  @override
  Widget build(BuildContext context) {
    final ApiClient api = context.read<ApiClient>();

    return Image.network(
      api.uri(path, {'v': version}).toString(),
      headers: api.authHeaders,
      width: width,
      height: height,
      fit: BoxFit.cover,
      gaplessPlayback: true,
      semanticLabel: title,
      errorBuilder: (BuildContext context, Object error, StackTrace? stackTrace) => Container(
        width: width,
        height: height,
        color: AppColors.navy,
        alignment: Alignment.center,
        child: Text(
          title.isEmpty ? '?' : title.characters.first.toUpperCase(),
          style: headingStyle.copyWith(fontSize: 24, color: Colors.white70),
        ),
      ),
    );
  }
}
