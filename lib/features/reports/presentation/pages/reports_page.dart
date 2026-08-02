import 'package:flutter/material.dart';

import '../../../../services/report_service.dart';
import '../widgets/report_summary_card.dart';
import '../widgets/income_expense_chart.dart';
import 'export_report_page.dart';

class ReportsPage extends StatelessWidget {
  ReportsPage({super.key});

  final ReportService reportService = ReportService();

  @override
  Widget build(BuildContext context) {
    final summary = reportService.summary();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Reports & Analytics"),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ReportSummaryCard(
            title: "Net Worth",
            value: "₹${summary["netWorth"]!.toStringAsFixed(2)}",
            icon: Icons.account_balance_wallet,
            color: Colors.green,
          ),

          const SizedBox(height: 20),

          IncomeExpenseChart(
            income: summary["income"]!,
            expense: summary["expense"]!,
          ),

          const SizedBox(height: 20),

          ReportSummaryCard(
            title: "Total Income",
            value: "₹${summary["income"]!.toStringAsFixed(2)}",
            icon: Icons.arrow_downward,
            color: Colors.green,
          ),

          ReportSummaryCard(
            title: "Total Expense",
            value: "₹${summary["expense"]!.toStringAsFixed(2)}",
            icon: Icons.arrow_upward,
            color: Colors.red,
          ),

          ReportSummaryCard(
            title: "Loan Amount",
            value: "₹${summary["loan"]!.toStringAsFixed(2)}",
            icon: Icons.account_balance,
            color: Colors.orange,
          ),

          ReportSummaryCard(
            title: "Investment",
            value: "₹${summary["investment"]!.toStringAsFixed(2)}",
            icon: Icons.show_chart,
            color: Colors.indigo,
          ),

          ReportSummaryCard(
            title: "Portfolio Value",
            value: "₹${summary["portfolio"]!.toStringAsFixed(2)}",
            icon: Icons.trending_up,
            color: Colors.teal,
          ),

          const SizedBox(height: 24),

          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              icon: const Icon(Icons.download),
              label: const Text("Export Reports"),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => ExportReportPage(),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}