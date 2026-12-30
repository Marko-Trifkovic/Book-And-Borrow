import 'package:json_annotation/json_annotation.dart';

part 'report.g.dart';

@JsonSerializable()
class ReportSummary {
  final int totalLoans;
  final int returnedLoans;
  final double? averageLoanDays;
  final double overduePercentage;
  final double collectedFines;
  final List<MostBorrowedBook> mostBorrowedBooks;
  final List<MonthlyLoans> loansByMonth;

  ReportSummary({
    required this.totalLoans,
    required this.returnedLoans,
    this.averageLoanDays,
    required this.overduePercentage,
    required this.collectedFines,
    required this.mostBorrowedBooks,
    required this.loansByMonth,
  });

  factory ReportSummary.fromJson(Map<String, dynamic> json) => _$ReportSummaryFromJson(json);
}

@JsonSerializable()
class MostBorrowedBook {
  final String title;
  final String authorName;
  final int loanCount;

  MostBorrowedBook({required this.title, required this.authorName, required this.loanCount});

  factory MostBorrowedBook.fromJson(Map<String, dynamic> json) => _$MostBorrowedBookFromJson(json);
}

@JsonSerializable()
class MonthlyLoans {
  final int year;
  final int month;
  final int loanCount;
  final int overdueCount;

  MonthlyLoans({required this.year, required this.month, required this.loanCount, required this.overdueCount});

  factory MonthlyLoans.fromJson(Map<String, dynamic> json) => _$MonthlyLoansFromJson(json);
}
