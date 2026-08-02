import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../finance_service.dart';

class PdfExportService {
  final FinanceService finance =
      FinanceService();

  Future<void> exportFinancialSummary() async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        build: (_) {
          return pw.Column(
            crossAxisAlignment:
                pw.CrossAxisAlignment.start,
            children: [
              pw.Text(
                "FinanceOS Report",
                style: pw.TextStyle(
                  fontSize: 24,
                  fontWeight:
                      pw.FontWeight.bold,
                ),
              ),

              pw.SizedBox(height: 20),

              pw.Text(
                "Income : ₹${finance.getTotalIncome().toStringAsFixed(2)}",
              ),

              pw.Text(
                "Expense : ₹${finance.getTotalExpense().toStringAsFixed(2)}",
              ),

              pw.Text(
                "Loan : ₹${finance.getLoanAmount().toStringAsFixed(2)}",
              ),

              pw.Text(
                "Investment : ₹${finance.getStockInvestment().toStringAsFixed(2)}",
              ),

              pw.Text(
                "Portfolio : ₹${finance.getCurrentPortfolio().toStringAsFixed(2)}",
              ),

              pw.Text(
                "Net Worth : ₹${finance.getNetWorth().toStringAsFixed(2)}",
              ),
            ],
          );
        },
      ),
    );

    final dir =
        await getApplicationDocumentsDirectory();

    final file = File(
      "${dir.path}/finance_report.pdf",
    );

    await file.writeAsBytes(
      await pdf.save(),
    );

   await SharePlus.instance.share(
  ShareParams(
    files: [
      XFile(file.path),
    ],
    text: "FinanceOS Report",
  ),
);
  }
}