import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/fos_tone.dart';
import '../../../../core/utils/time_greeting.dart';
import '../../../../core/widgets/fos_scaffold.dart';
import '../../../../core/widgets/fos_ui.dart';
import '../../../../database/boxes/bank_account_box.dart';
import '../../../../database/boxes/cash_wallet_box.dart';
import '../../../../database/boxes/loan_box.dart';
import '../../../../database/boxes/stock_box.dart';
import '../../../../database/boxes/transaction_box.dart';
import '../../../../services/auth_service.dart';
import '../../../../services/bank_account_service.dart';
import '../../../../services/finance_service.dart';
import '../../../../services/khata_service.dart';
import '../../../../services/notification/notification_service.dart';
import '../../../bank/presentation/pages/bank_account_page.dart';
import '../../../cash/presentation/pages/cash_wallet_page.dart';
import '../../../emi/presentation/pages/emi_calendar_page.dart';
import '../../../emi/presentation/pages/emi_page.dart';
import '../../../khata/presentation/pages/khata_page.dart';
import '../../../loans/presentation/pages/loan_details_page.dart';
import '../../../loans/presentation/pages/loan_page.dart';
import '../../../reports/presentation/pages/export_report_page.dart';
import '../../../reports/presentation/pages/reports_page.dart';
import '../../../stocks/presentation/pages/stock_page.dart';
import '../../../transactions/presentation/pages/transaction_page.dart';
import '../widgets/quick_action_button.dart';

class DashboardPage extends StatelessWidget {
  DashboardPage({super.key});

  final FinanceService finance = FinanceService();
  final AuthService auth = AuthService();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final khata = KhataService.instance;

    final boxes = Listenable.merge([
      LoanBox.box.listenable(),
      StockBox.box.listenable(),
      TransactionBox.box.listenable(),
      BankAccountBox.box.listenable(),
      CashWalletBox.box.listenable(),
      khata.listenable(),
    ]);

    return AnimatedBuilder(
      animation: boxes,
      builder: (context, _) {
        final netWorth = finance.getNetWorth();
        final name = auth.greetingName;
        final upcoming = finance.getUpcomingEmis();

        return FosScaffold(
          title: 'Overview',
          tone: FosTone.home,
          body: ListView(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 28),
            children: [
              Text(
                '${TimeGreeting.fromNow()}, $name',
                style: theme.textTheme.headlineSmall?.copyWith(
                  color: isDark ? Colors.white : AppColors.ink,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                TimeGreeting.subtitle(),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: isDark ? AppColors.darkMuted : AppColors.muted,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              FosSurface(
                emphasized: true,
                padding: const EdgeInsets.all(22),
                onTap: () =>
                    Navigator.push(context, fosRoute(const BankAccountPage())),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Net worth',
                      style: theme.textTheme.labelMedium?.copyWith(
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '₹${netWorth.toStringAsFixed(2)}',
                      style: theme.textTheme.displaySmall?.copyWith(
                        color: Colors.white,
                      ),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        const Icon(
                          Icons.payments_outlined,
                          size: 16,
                          color: AppColors.brass,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            'Banks ₹${finance.getBankBalance().toStringAsFixed(0)}'
                            '  ·  EMI due ₹${finance.getMonthlyEMI().toStringAsFixed(0)}',
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ),
                      ],
                    ),
                    if (BankAccountService().isLowForEmi(
                      finance.getMonthlyEMI(),
                    )) ...[
                      const SizedBox(height: 10),
                      Text(
                        'Low bank balance vs EMI — tap Banks to add salary.',
                        style: theme.textTheme.titleSmall?.copyWith(
                          color: AppColors.brass,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              if (upcoming.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.lg),
                const FosSectionHeader(
                  title: 'EMI due',
                  subtitle: 'Loan name, lender, and days left',
                ),
                ...upcoming.take(5).map((loan) {
                  final days = finance.daysUntilEmi(loan);
                  final accent =
                      days < 0 ? AppColors.coral : AppColors.brass;
                  final index = LoanBox.box.values.toList().indexOf(loan);
                  return FosSurface(
                    margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                    onTap: index < 0
                        ? null
                        : () {
                            Navigator.push(
                              context,
                              fosRoute(
                                LoanDetailsPage(index: index, loan: loan),
                              ),
                            );
                          },
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            FosIconBadge(
                              icon: Icons.calendar_month_outlined,
                              color: accent,
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    loan.loanName,
                                    style: theme.textTheme.titleMedium,
                                  ),
                                  Text(
                                    loan.lenderName,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            Text(
                              '₹${loan.emi.toStringAsFixed(0)}',
                              style: theme.textTheme.titleMedium,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          finance.emiTickerLine(loan),
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: accent,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                    ),
                  );
                }),
              ],
              const SizedBox(height: AppSpacing.lg),
              const FosSectionHeader(
                title: 'Quick actions',
                subtitle: 'Move through your accounts faster',
              ),
              Row(
                children: [
                  QuickActionButton(
                    icon: Icons.account_balance_rounded,
                    label: 'Bank',
                    color: AppColors.inkSoft,
                    onTap: () =>
                        Navigator.push(context, fosRoute(const BankAccountPage())),
                  ),
                  QuickActionButton(
                    icon: Icons.menu_book_rounded,
                    label: 'Khata',
                    color: const Color(0xFF1F6F6A),
                    onTap: () =>
                        Navigator.push(context, fosRoute(const KhataPage())),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  QuickActionButton(
                    icon: Icons.account_balance_wallet_rounded,
                    label: 'Loans',
                    color: AppColors.coral,
                    onTap: () =>
                        Navigator.push(context, fosRoute(LoanPage())),
                  ),
                  QuickActionButton(
                    icon: Icons.show_chart_rounded,
                    label: 'Stocks',
                    color: AppColors.mint,
                    onTap: () =>
                        Navigator.push(context, fosRoute(const StockPage())),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  QuickActionButton(
                    icon: Icons.assessment_outlined,
                    label: 'Reports',
                    color: AppColors.brassDeep,
                    onTap: () =>
                        Navigator.push(context, fosRoute(ReportsPage())),
                  ),
                  QuickActionButton(
                    icon: Icons.calendar_month_outlined,
                    label: 'EMI cal',
                    color: AppColors.brass,
                    onTap: () => Navigator.push(
                      context,
                      fosRoute(const EmiCalendarPage()),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  QuickActionButton(
                    icon: Icons.picture_as_pdf_outlined,
                    label: 'Statement',
                    color: AppColors.inkSoft,
                    onTap: () => Navigator.push(
                      context,
                      fosRoute(const ExportReportPage()),
                    ),
                  ),
                  const Expanded(child: SizedBox()),
                ],
              ),
              const SizedBox(height: AppSpacing.md),
              const FosSectionHeader(
                title: 'Khata book',
                subtitle: 'Friends give & take',
              ),
              FosMetricTile(
                label: 'To receive',
                value: '₹${khata.totalReceivable.toStringAsFixed(2)}',
                icon: Icons.call_received_rounded,
                color: AppColors.mint,
                onTap: () =>
                    Navigator.push(context, fosRoute(const KhataPage())),
              ),
              FosMetricTile(
                label: 'To pay',
                value: '₹${khata.totalPayable.toStringAsFixed(2)}',
                icon: Icons.call_made_rounded,
                color: AppColors.coral,
                onTap: () =>
                    Navigator.push(context, fosRoute(const KhataPage())),
              ),
              FosMetricTile(
                label: 'Khata net',
                value: '₹${khata.netKhata.toStringAsFixed(2)}',
                icon: Icons.menu_book_rounded,
                color: AppColors.brass,
                onTap: () =>
                    Navigator.push(context, fosRoute(const KhataPage())),
              ),
              const SizedBox(height: AppSpacing.md),
              FosSecondaryButton(
                label: 'Send test notification',
                icon: Icons.notifications_active_outlined,
                onPressed: () async {
                  await NotificationService.instance.showNotification(
                    title: 'FinanceOS',
                    body: 'Notifications are working successfully!',
                  );
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        NotificationService.instance.lastMessage ??
                            'Check notification shade',
                      ),
                      duration: const Duration(seconds: 4),
                    ),
                  );
                },
              ),
              const SizedBox(height: AppSpacing.lg),
              const FosSectionHeader(
                title: 'Balances',
                subtitle: 'Liquidity across wallets and banks',
              ),
              FosMetricTile(
                label: 'Total assets',
                value: '₹${finance.getTotalAssets().toStringAsFixed(2)}',
                icon: Icons.pie_chart_outline_rounded,
                color: AppColors.mint,
              ),
              FosMetricTile(
                label: 'Available balance',
                value: '₹${finance.getBalance().toStringAsFixed(2)}',
                icon: Icons.savings_outlined,
                color: AppColors.inkSoft,
              ),
              FosMetricTile(
                label: 'Bank balance',
                value: '₹${finance.getBankBalance().toStringAsFixed(2)}',
                icon: Icons.account_balance_rounded,
                color: AppColors.brassDeep,
                onTap: () =>
                    Navigator.push(context, fosRoute(const BankAccountPage())),
              ),
              FosMetricTile(
                label: 'Cash wallet',
                value: '₹${finance.getCashBalance().toStringAsFixed(2)}',
                icon: Icons.payments_rounded,
                color: AppColors.brass,
                onTap: () =>
                    Navigator.push(context, fosRoute(CashWalletPage())),
              ),
              const SizedBox(height: AppSpacing.md),
              const FosSectionHeader(title: 'Cashflow'),
              FosMetricTile(
                label: 'Total income',
                value: '₹${finance.getTotalIncome().toStringAsFixed(2)}',
                icon: Icons.south_west_rounded,
                color: AppColors.mint,
                onTap: () =>
                    Navigator.push(context, fosRoute(TransactionPage())),
              ),
              FosMetricTile(
                label: 'Total expenses',
                value: '₹${finance.getTotalExpense().toStringAsFixed(2)}',
                icon: Icons.north_east_rounded,
                color: AppColors.coral,
                onTap: () =>
                    Navigator.push(context, fosRoute(TransactionPage())),
              ),
              const SizedBox(height: AppSpacing.md),
              const FosSectionHeader(title: 'Credit & markets'),
              FosMetricTile(
                label: 'Loan amount',
                value: '₹${finance.getLoanAmount().toStringAsFixed(2)}',
                icon: Icons.handshake_outlined,
                color: AppColors.coral,
                onTap: () => Navigator.push(context, fosRoute(LoanPage())),
              ),
              FosMetricTile(
                label: 'Active loans',
                value:
                    '${LoanBox.box.values.where((e) => e.status == "Active").length}',
                icon: Icons.fact_check_outlined,
                color: AppColors.mint,
                onTap: () => Navigator.push(context, fosRoute(LoanPage())),
              ),
              FosMetricTile(
                label: 'Monthly EMI',
                value: '₹${finance.getMonthlyEMI().toStringAsFixed(2)}',
                icon: Icons.calendar_month_outlined,
                color: AppColors.inkSoft,
                onTap: () =>
                    Navigator.push(context, fosRoute(const EMIPage())),
              ),
              FosMetricTile(
                label: 'Outstanding loans',
                value: '₹${finance.getLoanAmount().toStringAsFixed(2)}',
                icon: Icons.credit_score_outlined,
                color: AppColors.coral,
                onTap: () => Navigator.push(context, fosRoute(LoanPage())),
              ),
              FosMetricTile(
                label: 'Stock investment',
                value: '₹${finance.getStockInvestment().toStringAsFixed(2)}',
                icon: Icons.show_chart_rounded,
                color: AppColors.ink,
                onTap: () => Navigator.push(context, fosRoute(const StockPage())),
              ),
              FosMetricTile(
                label: 'Current portfolio',
                value: '₹${finance.getCurrentPortfolio().toStringAsFixed(2)}',
                icon: Icons.trending_up_rounded,
                color: AppColors.mint,
                onTap: () => Navigator.push(context, fosRoute(const StockPage())),
              ),
              FosMetricTile(
                label: 'Profit / loss',
                value: '₹${finance.getProfitLoss().toStringAsFixed(2)}',
                icon: finance.getProfitLoss() >= 0
                    ? Icons.trending_up_rounded
                    : Icons.trending_down_rounded,
                color: finance.getProfitLoss() >= 0
                    ? AppColors.mint
                    : AppColors.coral,
              ),
                           FosMetricTile(
                label: 'Financial health score',
                value: '${finance.getFinancialHealthScore()}/100',
                icon: Icons.favorite_outline_rounded,
                color: AppColors.brass,
              ),
            ],
          ),
        );
      },
    );
  }
}
