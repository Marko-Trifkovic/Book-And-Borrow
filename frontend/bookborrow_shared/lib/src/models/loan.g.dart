// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'loan.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Loan _$LoanFromJson(Map<String, dynamic> json) => Loan(
  id: (json['id'] as num).toInt(),
  userId: (json['userId'] as num).toInt(),
  userFullName: json['userFullName'] as String,
  userEmail: json['userEmail'] as String,
  bookId: (json['bookId'] as num).toInt(),
  bookTitle: json['bookTitle'] as String,
  bookCopyId: (json['bookCopyId'] as num?)?.toInt(),
  inventoryCode: json['inventoryCode'] as String?,
  status: $enumDecode(_$LoanStatusEnumMap, json['status']),
  requestedAt: const UtcDateTimeConverter().fromJson(
    json['requestedAt'] as String,
  ),
  approvedAt: _$JsonConverterFromJson<String, DateTime>(
    json['approvedAt'],
    const UtcDateTimeConverter().fromJson,
  ),
  borrowedAt: _$JsonConverterFromJson<String, DateTime>(
    json['borrowedAt'],
    const UtcDateTimeConverter().fromJson,
  ),
  dueDate: _$JsonConverterFromJson<String, DateTime>(
    json['dueDate'],
    const UtcDateTimeConverter().fromJson,
  ),
  returnedAt: _$JsonConverterFromJson<String, DateTime>(
    json['returnedAt'],
    const UtcDateTimeConverter().fromJson,
  ),
  rejectionReason: json['rejectionReason'] as String?,
  isOverdue: json['isOverdue'] as bool,
  fineAmount: (json['fineAmount'] as num?)?.toDouble(),
  pickupCode: json['pickupCode'] as String?,
  allowedActions: (json['allowedActions'] as List<dynamic>)
      .map((e) => e as String)
      .toList(),
);

const _$LoanStatusEnumMap = {
  LoanStatus.pending: 'Pending',
  LoanStatus.approved: 'Approved',
  LoanStatus.borrowed: 'Borrowed',
  LoanStatus.completed: 'Completed',
  LoanStatus.rejected: 'Rejected',
  LoanStatus.cancelled: 'Cancelled',
};

Value? _$JsonConverterFromJson<Json, Value>(
  Object? json,
  Value? Function(Json json) fromJson,
) => json == null ? null : fromJson(json as Json);

LoanStatusHistory _$LoanStatusHistoryFromJson(Map<String, dynamic> json) =>
    LoanStatusHistory(
      fromStatus: $enumDecodeNullable(_$LoanStatusEnumMap, json['fromStatus']),
      toStatus: $enumDecode(_$LoanStatusEnumMap, json['toStatus']),
      changedByName: json['changedByName'] as String,
      changedAt: const UtcDateTimeConverter().fromJson(
        json['changedAt'] as String,
      ),
      reason: json['reason'] as String?,
    );

Reservation _$ReservationFromJson(Map<String, dynamic> json) => Reservation(
  id: (json['id'] as num).toInt(),
  userId: (json['userId'] as num).toInt(),
  userFullName: json['userFullName'] as String,
  bookId: (json['bookId'] as num).toInt(),
  bookTitle: json['bookTitle'] as String,
  bookCopyId: (json['bookCopyId'] as num?)?.toInt(),
  inventoryCode: json['inventoryCode'] as String?,
  status: $enumDecode(_$ReservationStatusEnumMap, json['status']),
  createdAt: const UtcDateTimeConverter().fromJson(json['createdAt'] as String),
  notifiedAt: _$JsonConverterFromJson<String, DateTime>(
    json['notifiedAt'],
    const UtcDateTimeConverter().fromJson,
  ),
  expiresAt: _$JsonConverterFromJson<String, DateTime>(
    json['expiresAt'],
    const UtcDateTimeConverter().fromJson,
  ),
);

const _$ReservationStatusEnumMap = {
  ReservationStatus.waiting: 'Waiting',
  ReservationStatus.notified: 'Notified',
  ReservationStatus.fulfilled: 'Fulfilled',
  ReservationStatus.expired: 'Expired',
  ReservationStatus.cancelled: 'Cancelled',
};

Fine _$FineFromJson(Map<String, dynamic> json) => Fine(
  id: (json['id'] as num).toInt(),
  loanId: (json['loanId'] as num).toInt(),
  userId: (json['userId'] as num).toInt(),
  userFullName: json['userFullName'] as String,
  bookTitle: json['bookTitle'] as String,
  dueDate: const UtcDateTimeConverter().fromJson(json['dueDate'] as String),
  returnedAt: const UtcDateTimeConverter().fromJson(
    json['returnedAt'] as String,
  ),
  daysLate: (json['daysLate'] as num).toInt(),
  amount: (json['amount'] as num).toDouble(),
  createdAt: const UtcDateTimeConverter().fromJson(json['createdAt'] as String),
  paidAt: _$JsonConverterFromJson<String, DateTime>(
    json['paidAt'],
    const UtcDateTimeConverter().fromJson,
  ),
);
