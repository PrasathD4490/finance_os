import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../database/boxes/loan_box.dart';
import '../../../../database/boxes/stock_box.dart';
import '../../../../database/boxes/transaction_box.dart';
import '../../../../services/finance_service.dart';
import '../widgets/quick_action_button.dart';
import '../../../bank/presentation/pages/bank_account_page.dart';
import '../../../loans/presentation/pages/loan_page.dart';
import '../../../stocks/presentation/pages/stock_page.dart';
import '../../../reports/presentation/pages/reports_page.dart';
import '../../../../services/notification/notification_service.dart';


class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});

  final FinanceService finance = FinanceService();

  Widget card(String title, String value, IconData icon, Color color) {
    return Card(
      elevation: 3,
      margin: const EdgeInsets.only(bottom: 15),
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: color.withValues(alpha: 0.15),
          child: Icon(icon, color: color),
        ),
        title: Text(title),
        subtitle: Text(
          value,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder(
      valueListenable: LoanBox.box.listenable(),
      builder: (_, _, _) {
        return ValueListenableBuilder(
          valueListenable: StockBox.box.listenable(),
          builder: (_, _, _) {
            return ValueListenableBuilder(
              valueListenable: TransactionBox.box.listenable(),
              builder: (_, _, _) {
                return Scaffold(
                  appBar: AppBar(title: const Text("Finance Dashboard")),
                  body: ListView(
                    padding: const EdgeInsets.all(16),
                    children: [
                      Card(
                        color: Colors.orange.shade50,
                        child: ListTile(
                          leading: const Icon(
                            Icons.notifications_active,
                            color: Colors.orange,
                          ),
                          title: const Text(
                            "Upcoming EMI",
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                          subtitle: Text(
                            "Monthly EMI : ₹${finance.getMonthlyEMI().toStringAsFixed(2)}",
                          ),
                        ),
                      ),

                      const SizedBox(height: 15),
                      const Text(
                        "Quick Actions",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Row(
                        children: [
                          QuickActionButton(
                            icon: Icons.account_balance,
                            label: "Bank",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BankAccountPage(),
                                ),
                              );
                            },
                          ),
                          QuickActionButton(
                            icon: Icons.payments,
                            label: "Loans",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => LoanPage()),
                              );
                            },
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          QuickActionButton(
                            icon: Icons.show_chart,
                            label: "Stocks",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(builder: (_) => StockPage()),
                              );
                            },
                          ),
                          QuickActionButton(
                            icon: Icons.assessment,
                            label: "Reports",
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ReportsPage(),
                                ),
                              );
                            },
                          ),
                        ],
                      ),
                      const SizedBox(height: 15),

                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton.icon(
                          icon: const Icon(Icons.notifications),
                          label: const Text("Test Notification"),
                          onPressed: () async {
                            await NotificationService.instance.showNotification(
                              title: "FinanceOS",
                              body: "Notifications are working successfully!",
                            );
                          },
                        ),
                      ),

                      const SizedBox(height: 20),

                      card(
                        "Net Worth",
                        "₹${finance.getNetWorth().toStringAsFixed(2)}",
                        Icons.account_balance_wallet,
                        Colors.green,
                      ),

                      card(
                        "Total Assets",
                        "₹${finance.getTotalAssets().toStringAsFixed(2)}",
                        Icons.account_balance,
                        Colors.cyan,
                      ),

                      card(
                        "Available Balance",
                        "₹${finance.getBalance().toStringAsFixed(2)}",
                        Icons.account_balance_wallet,
                        Colors.blue,
                      ),

                      card(
                        "Bank Balance",
                        "₹${finance.getBankBalance().toStringAsFixed(2)}",
                        Icons.account_balance,
                        Colors.blueGrey,
                      ),

                      card(
                        "Cash Wallet",
                        "₹${finance.getCashBalance().toStringAsFixed(2)}",
                        Icons.account_balance_wallet,
                        Colors.amber,
                      ),

                      card(
                        "Total Income",
                        "₹${finance.getTotalIncome().toStringAsFixed(2)}",
                        Icons.arrow_downward,
                        Colors.green,
                      ),

                      card(
                        "Total Expenses",
                        "₹${finance.getTotalExpense().toStringAsFixed(2)}",
                        Icons.arrow_upward,
                        Colors.red,
                      ),

                      card(
                        "Loan Amount",
                        "₹${finance.getLoanAmount().toStringAsFixed(2)}",
                        Icons.account_balance,
                        Colors.orange,
                      ),

                      card(
                        "Active Loans",
                        "${LoanBox.box.values.where((e) => e.status == "Active").length}",
                        Icons.fact_check,
                        Colors.green,
                      ),

                      card(
                        "Monthly EMI",
                        "₹${finance.getMonthlyEMI().toStringAsFixed(2)}",
                        Icons.payments,
                        Colors.deepPurple,
                      ),

                      card(
                        "Outstanding Loans",
                        "₹${finance.getLoanAmount().toStringAsFixed(2)}",
                        Icons.credit_score,
                        Colors.red,
                      ),

                      card(
                        "Stock Investment",
                        "₹${finance.getStockInvestment().toStringAsFixed(2)}",
                        Icons.show_chart,
                        Colors.indigo,
                      ),

                      card(
                        "Current Portfolio",
                        "₹${finance.getCurrentPortfolio().toStringAsFixed(2)}",
                        Icons.trending_up,
                        Colors.teal,
                      ),

                      card(
                        "Profit / Loss",
                        "₹${finance.getProfitLoss().toStringAsFixed(2)}",
                        finance.getProfitLoss() >= 0
                            ? Icons.trending_up
                            : Icons.trending_down,
                        finance.getProfitLoss() >= 0
                            ? Colors.green
                            : Colors.red,
                      ),
                      card(
                        "Financial Health Score",
                        "${finance.getFinancialHealthScore()}/100",
                        Icons.favorite,
                        Colors.pink,
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }
}
