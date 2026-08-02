import 'dart:io';

import 'package:excel/excel.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../finance_service.dart';

class ExcelExportService {
  final FinanceService finance =
      FinanceService();

  Future<void> exportFinancialSummary() async {
    final excel = Excel.createExcel();

    final sheet = excel['Finance Report'];

    sheet.appendRow([
      TextCellValue("Category"),
      TextCellValue("Amount"),
    ]);

    sheet.appendRow([
      TextCellValue("Income"),
      DoubleCellValue(finance.getTotalIncome()),
    ]);

    sheet.appendRow([
      TextCellValue("Expense"),
      DoubleCellValue(finance.getTotalExpense()),
    ]);

    sheet.appendRow([
      TextCellValue("Loan"),
      DoubleCellValue(finance.getLoanAmount()),
    ]);

    sheet.appendRow([
      TextCellValue("Investment"),
      DoubleCellValue(finance.getStockInvestment()),
    ]);

    sheet.appendRow([
      TextCellValue("Portfolio"),
      DoubleCellValue(finance.getCurrentPortfolio()),
    ]);

    sheet.appendRow([
      TextCellValue("Net Worth"),
      DoubleCellValue(finance.getNetWorth()),
    ]);

    final bytes = excel.encode();

    if (bytes == null) return;

    final dir =
        await getApplicationDocumentsDirectory();

    final file = File(
      "${dir.path}/finance_report.xlsx",
    );

    await file.writeAsBytes(bytes);

    await SharePlus.instance.share(
  ShareParams(
    files: [
      XFile(file.path),
    ],
    text: "FinanceOS Excel Report",
  ),
);
  }
}