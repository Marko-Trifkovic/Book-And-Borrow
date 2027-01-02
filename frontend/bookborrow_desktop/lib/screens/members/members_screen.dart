import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../widgets/paged_table.dart';
import 'member_details_dialog.dart';

class MembersScreen extends StatefulWidget {
  const MembersScreen({super.key});

  @override
  State<MembersScreen> createState() => _MembersScreenState();
}

class _MembersScreenState extends State<MembersScreen> {
  late final UserProvider _users = context.read<UserProvider>();

  String _search = '';
  bool? _isActive;

  Future<void> _setActive(User user) async {
    final bool activate = !user.isActive;
    final bool confirmed = await showConfirmDialog(
      context,
      title: activate ? 'Aktivacija' : 'Deaktivacija',
      message: activate
          ? 'Želite li ponovo aktivirati račun člana ${user.fullName}? Član će se moći prijaviti.'
          : 'Želite li deaktivirati račun člana ${user.fullName}? Član će biti odjavljen i neće se moći prijaviti.',
      confirmLabel: activate ? 'Aktiviraj' : 'Deaktiviraj',
      isDestructive: !activate,
    );
    if (!confirmed) {
      return;
    }

    try {
      await _users.setActive(user.id, activate);
      if (mounted) {
        showMessage(context, 'Račun člana ${user.fullName} je ${activate ? 'aktiviran' : 'deaktiviran'}.');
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
            flex: 2,
            child: SearchField(
              label: 'Pretraga po imenu, korisničkom imenu ili e-mailu',
              onChanged: (String text) => setState(() => _search = text),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButtonFormField<bool?>(
              initialValue: _isActive,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Status računa'),
              items: const [
                DropdownMenuItem<bool?>(value: null, child: Text('Svi članovi')),
                DropdownMenuItem<bool?>(value: true, child: Text('Aktivni')),
                DropdownMenuItem<bool?>(value: false, child: Text('Deaktivirani')),
              ],
              onChanged: (bool? value) => setState(() => _isActive = value),
            ),
          ),
          const Spacer(),
        ],
      ),
      const SizedBox(height: 16),
      Expanded(
        child: PagedTable<User>(
          provider: _users,
          filter: {'FTS': _search, 'isActive': _isActive, 'role': 'Member'},
          columns: const ['Član', 'Korisničko ime', 'Grad', 'Telefon', 'Član od', 'Status', 'Akcije'],
          buildCells: (User user) => [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipOval(
                  child: ApiImage(
                    path: 'users/${user.id}/image',
                    title: user.fullName,
                    version: _users.revision,
                    width: 36,
                    height: 36,
                  ),
                ),
                const SizedBox(width: 10),
                Flexible(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.fullName, overflow: TextOverflow.ellipsis),
                      Text(
                        user.email,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: AppColors.muted, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Text(user.username),
            Text(user.cityName),
            Text(user.phoneNumber ?? '–'),
            Text(formatDate(user.createdAt)),
            user.isActive
                ? const StatusBadge(label: 'Aktivan', color: AppColors.success)
                : const StatusBadge(label: 'Deaktiviran', color: AppColors.danger),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: 'Detalji',
                  icon: const Icon(Icons.info_outline),
                  onPressed: () => showMemberDetails(context, user),
                ),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  tooltip: user.isActive ? 'Deaktiviraj' : 'Aktiviraj',
                  color: user.isActive ? AppColors.danger : AppColors.success,
                  icon: Icon(user.isActive ? Icons.person_off_outlined : Icons.person_add_alt),
                  onPressed: () => _setActive(user),
                ),
              ],
            ),
          ],
        ),
      ),
    ],
  );
}
