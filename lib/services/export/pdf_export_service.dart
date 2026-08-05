import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';

import '../../database/models/transaction_model.dart';
import '../finance_service.dart';

class PdfExportService {
  final FinanceService finance = FinanceService();

  Future<void> exportFinancialSummary() async {
    final now = DateTime.now();
    await exportMonthStatement(year: now.year, month: now.month);
  }

  Future<void> exportMonthStatement({
    required int year,
    required int month,
  }) async {
    final pdf = pw.Document();
    final income = finance.monthIncome(year, month);
    final expense = finance.monthExpense(year, month);
    final emis = finance.getEmisForMonth(year, month);
    final txns = finance.getMonthTransactions(year, month);
    final monthName = _monthName(month);

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (_) => [
          pw.Text(
            'FinanceOS · $monthName $year',
            style: pw.TextStyle(
              fontSize: 22,
              fontWeight: pw.FontWeight.bold,
            ),
          ),
          pw.SizedBox(height: 8),
          pw.Text('Monthly statement'),
          pw.SizedBox(height: 16),
          pw.Text('Income: ₹${income.toStringAsFixed(2)}'),
          pw.Text('Expense: ₹${expense.toStringAsFixed(2)}'),
          pw.Text(
            'Net: ₹${(income - expense).toStringAsFixed(2)}',
          ),
          pw.Text(
            'Bank total: ₹${finance.getBankBalance().toStringAsFixed(2)}',
          ),
          pw.Text(
            'Cash: ₹${finance.getCashBalance().toStringAsFixed(2)}',
          ),
          pw.Text(
            'Net worth: ₹${finance.getNetWorth().toStringAsFixed(2)}',
          ),
          pw.SizedBox(height: 16),
          pw.Text(
            'EMIs due this month',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          if (emis.isEmpty)
            pw.Text('None')
          else
            ...emis.map(
              (l) => pw.Text(
                '${l.loanName} (${l.lenderName}) — ₹${l.emi.toStringAsFixed(2)} '
                'on ${l.nextEmiDate.day}/$month/$year',
              ),
            ),
          pw.SizedBox(height: 16),
          pw.Text(
            'Transactions',
            style: pw.TextStyle(fontWeight: pw.FontWeight.bold),
          ),
          if (txns.isEmpty)
            pw.Text('No transactions this month')
          else
            ...txns.take(40).map((TransactionModel tx) {
              final kind = tx.isIncome ? 'IN' : 'OUT';
              return pw.Text(
                '${tx.date.day}/$month · $kind · ${tx.title} · '
                '₹${tx.amount.toStringAsFixed(2)} (${tx.category})',
              );
            }),
        ],
      ),
    );

    final dir = await getApplicationDocumentsDirectory();
    final file = File(
      '${dir.path}/financeos_${year}_${month.toString().padLeft(2, '0')}.pdf',
    );
    await file.writeAsBytes(await pdf.save());

    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'FinanceOS $monthName $year statement',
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
