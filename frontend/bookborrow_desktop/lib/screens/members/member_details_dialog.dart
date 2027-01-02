import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';

Future<void> showMemberDetails(BuildContext context, User user) => showDialog<void>(
  context: context,
  builder: (BuildContext context) => Dialog(
    backgroundColor: AppColors.cream,
    child: SizedBox(
      width: 520,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(child: Text('Detalji člana', style: Theme.of(context).textTheme.titleLarge)),
                IconButton(tooltip: 'Zatvori', icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: ApiImage(path: 'users/${user.id}/image', title: user.fullName, width: 120, height: 120),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildRow('Ime i prezime', user.fullName),
                      _buildRow('Korisničko ime', user.username),
                      _buildRow('E-mail', user.email),
                      _buildRow('Telefon', user.phoneNumber ?? 'Nije unesen'),
                      _buildRow('Grad', user.cityName),
                      _buildRow('Član od', formatDate(user.createdAt)),
                      _buildRow('Status', user.isActive ? 'Aktivan' : 'Deaktiviran'),
                    ],
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    ),
  ),
);

Widget _buildRow(String label, String value) => Padding(
  padding: const EdgeInsets.symmetric(vertical: 4),
  child: Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      SizedBox(
        width: 120,
        child: Text(label, style: const TextStyle(color: AppColors.muted)),
      ),
      Expanded(child: Text(value)),
    ],
  ),
);
