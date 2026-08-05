import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../finance_service.dart';

class ExcelExportService {
  final FinanceService finance = FinanceService();

  Future<void> exportFinancialSummary() async {
    final now = DateTime.now();
    await exportMonthStatement(year: now.year, month: now.month);
  }

  Future<void> exportMonthStatement({
    required int year,
    required int month,
  }) async {
    final excel = Excel.createExcel();
    final summary = excel['Summary'];
    final income = finance.monthIncome(year, month);
    final expense = finance.monthExpense(year, month);
    final monthName = _monthName(month);

    summary.appendRow([
      TextCellValue('FinanceOS month statement'),
      TextCellValue('$monthName $year'),
    ]);
    summary.appendRow([TextCellValue('Income'), DoubleCellValue(income)]);
    summary.appendRow([TextCellValue('Expense'), DoubleCellValue(expense)]);
    summary.appendRow([
      TextCellValue('Net'),
      DoubleCellValue(income - expense),
    ]);
    summary.appendRow([
      TextCellValue('Bank total'),
      DoubleCellValue(finance.getBankBalance()),
    ]);
    summary.appendRow([
      TextCellValue('Cash'),
      DoubleCellValue(finance.getCashBalance()),
    ]);
    summary.appendRow([
      TextCellValue('Net worth'),
      DoubleCellValue(finance.getNetWorth()),
    ]);

    final emiSheet = excel['EMIs'];
    emiSheet.appendRow([
      TextCellValue('Loan'),
      TextCellValue('Lender'),
      TextCellValue('Due day'),
      TextCellValue('EMI'),
    ]);
    for (final l in finance.getEmisForMonth(year, month)) {
      emiSheet.appendRow([
        TextCellValue(l.loanName),
        TextCellValue(l.lenderName),
        IntCellValue(l.nextEmiDate.day),
        DoubleCellValue(l.emi),
      ]);
    }

    final txnSheet = excel['Transactions'];
    txnSheet.appendRow([
      TextCellValue('Date'),
      TextCellValue('Type'),
      TextCellValue('Title'),
      TextCellValue('Category'),
      TextCellValue('Amount'),
    ]);
    for (final t in finance.getMonthTransactions(year, month)) {
      txnSheet.appendRow([
        TextCellValue('${t.date.day}/$month/$year'),
        TextCellValue(t.isIncome ? 'Income' : 'Expense'),
        TextCellValue(t.title),
        TextCellValue(t.category),
        DoubleCellValue(t.amount),
      ]);
    }

    final bytes = excel.encode();
    if (bytes == null) return;

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/financeos_${year}_${month.toString().padLeft(2, '0')}.xlsx',
    );
    await file.writeAsBytes(bytes);

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'FinanceOS $monthName $year Excel statement',
      ),
    );
  }

  String _monthName(int month) {
    const names = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return names[month - 1];
  }
}
