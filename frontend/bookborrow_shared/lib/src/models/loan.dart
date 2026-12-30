import 'package:json_annotation/json_annotation.dart';

import 'utc_date_time_converter.dart';

part 'loan.g.dart';

@JsonEnum(fieldRename: FieldRename.pascal)
enum LoanStatus {
  pending('Na čekanju'),
  approved('Odobrena'),
  borrowed('Posuđena'),
  completed('Vraćena'),
  rejected('Odbijena'),
  cancelled('Otkazana');

  const LoanStatus(this.label);

  final String label;
}

@JsonEnum(fieldRename: FieldRename.pascal)
enum ReservationStatus {
  waiting('U redu'),
  notified('Spremna za preuzimanje'),
  fulfilled('Iskorištena'),
  expired('Istekla'),
  cancelled('Otkazana');

  const ReservationStatus(this.label);

  final String label;
}

@JsonSerializable(converters: [UtcDateTimeConverter()])
class Loan {
  final int id;
  final int userId;
  final String userFullName;
  final String userEmail;
  final int bookId;
  final String bookTitle;
  final int? bookCopyId;
  final String? inventoryCode;
  final LoanStatus status;
  final DateTime requestedAt;
  final DateTime? approvedAt;
  final DateTime? borrowedAt;
  final DateTime? dueDate;
  final DateTime? returnedAt;
  final String? rejectionReason;
  final bool isOverdue;
  final double? fineAmount;
  final String? pickupCode;
  final List<String> allowedActions;

  Loan({
    required this.id,
    required this.userId,
    required this.userFullName,
    required this.userEmail,
    required this.bookId,
    required this.bookTitle,
    this.bookCopyId,
    this.inventoryCode,
    required this.status,
    required this.requestedAt,
    this.approvedAt,
    this.borrowedAt,
    this.dueDate,
    this.returnedAt,
    this.rejectionReason,
    required this.isOverdue,
    this.fineAmount,
    this.pickupCode,
    required this.allowedActions,
  });

  factory Loan.fromJson(Map<String, dynamic> json) => _$LoanFromJson(json);
}

@JsonSerializable(converters: [UtcDateTimeConverter()])
class LoanStatusHistory {
  final LoanStatus? fromStatus;
  final LoanStatus toStatus;
  final String changedByName;
  final DateTime changedAt;
  final String? reason;

  LoanStatusHistory({
    this.fromStatus,
    required this.toStatus,
    required this.changedByName,
    required this.changedAt,
    this.reason,
  });

  factory LoanStatusHistory.fromJson(Map<String, dynamic> json) => _$LoanStatusHistoryFromJson(json);
}

@JsonSerializable(converters: [UtcDateTimeConverter()])
class Reservation {
  final int id;
  final int userId;
  final String userFullName;
  final int bookId;
  final String bookTitle;
  final int? bookCopyId;
  final String? inventoryCode;
  final ReservationStatus status;
  final DateTime createdAt;
  final DateTime? notifiedAt;
  final DateTime? expiresAt;

  Reservation({
    required this.id,
    required this.userId,
    required this.userFullName,
    required this.bookId,
    required this.bookTitle,
    this.bookCopyId,
    this.inventoryCode,
    required this.status,
    required this.createdAt,
    this.notifiedAt,
    this.expiresAt,
  });

  factory Reservation.fromJson(Map<String, dynamic> json) => _$ReservationFromJson(json);
}

@JsonSerializable(converters: [UtcDateTimeConverter()])
class Fine {
  final int id;
  final int loanId;
  final int userId;
  final String userFullName;
  final String bookTitle;
  final DateTime dueDate;
  final DateTime returnedAt;
  final int daysLate;
  final double amount;
  final DateTime createdAt;
  final DateTime? paidAt;

  Fine({
    required this.id,
    required this.loanId,
    required this.userId,
    required this.userFullName,
    required this.bookTitle,
    required this.dueDate,
    required this.returnedAt,
    required this.daysLate,
    required this.amount,
    required this.createdAt,
    this.paidAt,
  });

  factory Fine.fromJson(Map<String, dynamic> json) => _$FineFromJson(json);
}
