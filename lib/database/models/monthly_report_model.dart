import 'package:hive/hive.dart';

part 'monthly_report_model.g.dart';

@HiveType(typeId: 9)
class MonthlyReportModel extends HiveObject {
  @HiveField(0)
  String month;

  @HiveField(1)
  double income;

  @HiveField(2)
  double expense;

  @HiveField(3)
  double investment;

  @HiveField(4)
  double loan;

  MonthlyReportModel({
    required this.month,
    required this.income,
    required this.expense,
    required this.investment,
    required this.loan,
  });
}