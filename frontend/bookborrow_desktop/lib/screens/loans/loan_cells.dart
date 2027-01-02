import 'package:bookborrow_shared/bookborrow_shared.dart';
import 'package:material_ui/material_ui.dart';

class LoanMemberCell extends StatelessWidget {
  final Loan loan;

  const LoanMemberCell({super.key, required this.loan});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClipOval(
        child: ApiImage(path: 'users/${loan.userId}/image', title: loan.userFullName, width: 36, height: 36),
      ),
      const SizedBox(width: 10),
      Flexible(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(loan.userFullName, overflow: TextOverflow.ellipsis),
            Text(
              loan.userEmail,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(color: AppColors.muted, fontSize: 12),
            ),
          ],
        ),
      ),
    ],
  );
}

class LoanBookCell extends StatelessWidget {
  final Loan loan;

  const LoanBookCell({super.key, required this.loan});

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      ClipRRect(
        borderRadius: BorderRadius.circular(4),
        child: ApiImage(path: 'books/${loan.bookId}/image', title: loan.bookTitle, width: 38, height: 54),
      ),
      const SizedBox(width: 10),
      Flexible(child: Text(loan.bookTitle, maxLines: 3, overflow: TextOverflow.ellipsis)),
    ],
  );
}
