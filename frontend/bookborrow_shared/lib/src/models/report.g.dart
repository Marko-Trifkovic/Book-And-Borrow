// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'report.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

ReportSummary _$ReportSummaryFromJson(Map<String, dynamic> json) =>
    ReportSummary(
      totalLoans: (json['totalLoans'] as num).toInt(),
      returnedLoans: (json['returnedLoans'] as num).toInt(),
      averageLoanDays: (json['averageLoanDays'] as num?)?.toDouble(),
      overduePercentage: (json['overduePercentage'] as num).toDouble(),
      collectedFines: (json['collectedFines'] as num).toDouble(),
      mostBorrowedBooks: (json['mostBorrowedBooks'] as List<dynamic>)
          .map((e) => MostBorrowedBook.fromJson(e as Map<String, dynamic>))
          .toList(),
      loansByMonth: (json['loansByMonth'] as List<dynamic>)
          .map((e) => MonthlyLoans.fromJson(e as Map<String, dynamic>))
          .toList(),
    );

MostBorrowedBook _$MostBorrowedBookFromJson(Map<String, dynamic> json) =>
    MostBorrowedBook(
      title: json['title'] as String,
      authorName: json['authorName'] as String,
      loanCount: (json['loanCount'] as num).toInt(),
    );

MonthlyLoans _$MonthlyLoansFromJson(Map<String, dynamic> json) => MonthlyLoans(
  year: (json['year'] as num).toInt(),
  month: (json['month'] as num).toInt(),
  loanCount: (json['loanCount'] as num).toInt(),
  overdueCount: (json['overdueCount'] as num).toInt(),
);
