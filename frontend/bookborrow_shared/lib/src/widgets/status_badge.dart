import 'package:material_ui/material_ui.dart';

import '../models/book.dart';
import '../models/loan.dart';
import '../theme.dart';

class StatusBadge extends StatelessWidget {
  final String label;
  final Color color;

  const StatusBadge({super.key, required this.label, required this.color});

  StatusBadge.loan(LoanStatus status, {super.key})
    : label = status.label,
      color = switch (status) {
        LoanStatus.pending => AppColors.info,
        LoanStatus.approved || LoanStatus.borrowed => AppColors.success,
        LoanStatus.rejected => AppColors.danger,
        LoanStatus.completed || LoanStatus.cancelled => AppColors.muted,
      };

  StatusBadge.reservation(ReservationStatus status, {super.key})
    : label = status.label,
      color = switch (status) {
        ReservationStatus.waiting => AppColors.info,
        ReservationStatus.notified => AppColors.success,
        ReservationStatus.expired => AppColors.danger,
        ReservationStatus.fulfilled || ReservationStatus.cancelled => AppColors.muted,
      };

  StatusBadge.copy(BookCopyStatus status, {super.key})
    : label = status.label,
      color = switch (status) {
        BookCopyStatus.available => AppColors.success,
        BookCopyStatus.reserved || BookCopyStatus.borrowed => AppColors.info,
        BookCopyStatus.lost => AppColors.danger,
      };

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
    decoration: BoxDecoration(
      color: color.withValues(alpha: 0.1),
      border: Border.all(color: color.withValues(alpha: 0.35)),
      borderRadius: BorderRadius.circular(20),
    ),
    child: Text(
      label,
      style: TextStyle(color: color, fontSize: 12, fontWeight: FontWeight.w600),
    ),
  );
}
