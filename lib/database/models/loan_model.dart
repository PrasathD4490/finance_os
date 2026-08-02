import 'package:hive/hive.dart';

part 'loan_model.g.dart';

@HiveType(typeId: 0)
class LoanModel extends HiveObject {
  // Basic
  @HiveField(0)
  String loanName;

  @HiveField(1)
  String loanType;

  @HiveField(2)
  String lenderName;

  @HiveField(3)
  String status;

  // Financial
  @HiveField(4)
  double principalAmount;

  @HiveField(5)
  double interestRate;

  @HiveField(6)
  int tenureMonths;

  @HiveField(7)
  double processingFee;

  @HiveField(8)
  double gst;

  @HiveField(9)
  double insurance;

  @HiveField(10)
  double documentationCharges;

  @HiveField(11)
  double otherCharges;

  @HiveField(12)
  bool chargesIncluded;

  // EMI
  @HiveField(13)
  double emi;

  @HiveField(14)
  double totalCharges;

  @HiveField(15)
  double totalInterest;

  @HiveField(16)
  double totalRepayment;

  // Dates
  @HiveField(17)
  DateTime startDate;

  @HiveField(18)
  int emiDueDay;

  @HiveField(19)
  DateTime nextEmiDate;

  @HiveField(20)
  DateTime? lastEmiPaidDate;

  // Tracking
  @HiveField(21)
  double principalPaid;

  @HiveField(22)
  double interestPaid;

  @HiveField(23)
  double outstandingPrincipal;

  @HiveField(24)
  double outstandingAmount;

  @HiveField(25)
  int remainingMonths;

  @HiveField(26)
String description;

@HiveField(27)
List<String> paymentHistory;

  LoanModel({
    required this.loanName,
    required this.loanType,
    required this.lenderName,
    required this.status,
    required this.principalAmount,
    required this.interestRate,
    required this.tenureMonths,
    this.processingFee = 0,
    this.gst = 0,
    this.insurance = 0,
    this.documentationCharges = 0,
    this.otherCharges = 0,
    this.chargesIncluded = false,
    required this.emi,
    required this.totalCharges,
    required this.totalInterest,
    required this.totalRepayment,
    required this.startDate,
    required this.emiDueDay,
    required this.nextEmiDate,
    this.lastEmiPaidDate,
    this.principalPaid = 0,
    this.interestPaid = 0,
    required this.outstandingPrincipal,
    required this.outstandingAmount,
    required this.remainingMonths,
    this.description = '',
    required this.paymentHistory,
  });
}