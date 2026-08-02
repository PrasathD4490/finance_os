import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../database/boxes/loan_box.dart';
import '../../../../database/models/loan_model.dart';
import '../../../../services/loan_service.dart';
import '../../../../services/notification/notification_service.dart';
import 'add_loan_page.dart';
import 'edit_loan_page.dart';
import 'loan_details_page.dart';

class LoanPage extends StatelessWidget {
  LoanPage({super.key});

  final LoanService _loanService = LoanService();

  Future<void> deleteLoan(int index) async {
    await _loanService.deleteLoan(index);
  }

  Future<void> openAddLoanPage(BuildContext context) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AddLoanPage(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Loans'),
      ),
      body: ValueListenableBuilder(
        valueListenable: LoanBox.box.listenable(),
        builder: (context, box, _) {
          final List<LoanModel> loans = box.values.toList();

          if (loans.isEmpty) {
            return const Center(
              child: Text('No loans added'),
            );
          }

          return ListView.builder(
            itemCount: loans.length,
            itemBuilder: (context, index) {
              final loan = loans[index];

              return Card(
                margin: const EdgeInsets.all(10),
                child: ListTile(
                  onTap: () async {
                    await Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => LoanDetailsPage(
                          index: index,
                          loan: loan,
                        ),
                      ),
                    );
                  },
                  onLongPress: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditLoanPage(
                          index: index,
                          loan: loan,
                        ),
                      ),
                    );
                  },
                  title: Text(
                    loan.loanName,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: Text(
                    'Type : ${loan.loanType}\n'
                    'Bank : ${loan.lenderName}\n'
                    'Outstanding : ₹${loan.outstandingAmount.toStringAsFixed(2)}\n'
                    'Next EMI Day : ${loan.emiDueDay}',
                  ),
                  trailing: SizedBox(
                    width: 90,
                    child: Column(
                      mainAxisAlignment:
                          MainAxisAlignment.center,
                      children: [
                        Text(
                          loan.status,
                          style: TextStyle(
                            color: loan.status == "Active"
                                ? Colors.green
                                : Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        IconButton(
                          icon: const Icon(
                            Icons.notifications_active,
                            color: Colors.orange,
                          ),
                          tooltip: "Test EMI Reminder",
                          onPressed: () async {
                            await NotificationService.instance
                                .showEmiReminder(
                              loan.loanName,
                              loan.emi,
                            );

                            if (context.mounted) {
                              ScaffoldMessenger.of(context)
                                  .showSnackBar(
                                const SnackBar(
                                  content: Text(
                                    "EMI reminder sent.",
                                  ),
                                ),
                              );
                            }
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete),
                          onPressed: () async {
                            final confirm =
                                await showDialog<bool>(
                              context: context,
                              builder: (context) {
                                return AlertDialog(
                                  title: const Text(
                                    "Delete Loan",
                                  ),
                                  content: const Text(
                                    "Are you sure you want to delete this loan?",
                                  ),
                                  actions: [
                                    TextButton(
                                      onPressed: () =>
                                          Navigator.pop(
                                        context,
                                        false,
                                      ),
                                      child: const Text(
                                        "Cancel",
                                      ),
                                    ),
                                    ElevatedButton(
                                      onPressed: () =>
                                          Navigator.pop(
                                        context,
                                        true,
                                      ),
                                      child: const Text(
                                        "Delete",
                                      ),
                                    ),
                                  ],
                                );
                              },
                            );

                            if (confirm == true) {
                              await deleteLoan(index);
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => openAddLoanPage(context),
        child: const Icon(Icons.add),
      ),
    );
  }
}