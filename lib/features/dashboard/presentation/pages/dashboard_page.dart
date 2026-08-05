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
      animation: Listenable.merge([boxes, auth]),
      builder: (context, _) {
        final netWorth = finance.getNetWorth();
        final name = auth.greetingName;
        final upcoming = finance.getUpcomingEmis();
        return FosScaffold(
          tone: FosTone.home,
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
                  child: Text(
                    'FinanceOS',
                    style: theme.textTheme.displayMedium?.copyWith(
                      color: isDark ? Colors.white : AppColors.ink,
                    ),
                  ),
                ),
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 140),
                  children: [
                    Text(
                      '${TimeGreeting.fromNow()}, $name',
                      style: theme.textTheme.titleMedium?.copyWith(
                        color: isDark ? AppColors.brass : AppColors.inkSoft,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Your money, clearly composed.',
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.lg),
                FosSurface(
                  emphasized: true,
                  padding: const EdgeInsets.fromLTRB(24, 26, 24, 24),
                  onTap: () => Navigator.push(
                    context,
                    fosRoute(const BankAccountPage()),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'NET WORTH',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: AppColors.brass,
                          letterSpacing: 1.4,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        '₹${netWorth.toStringAsFixed(0)}',
                        style: theme.textTheme.displayMedium?.copyWith(
                          color: Colors.white,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(alpha: 0.08),
                          borderRadius: BorderRadius.circular(14),
                        ),
                        child: Text(
                          'Banks ₹${finance.getBankBalance().toStringAsFixed(0)}'
                          '   ·   EMI ₹${finance.getMonthlyEMI().toStringAsFixed(0)}',
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: Colors.white70,
                          ),
                        ),
                      ),
                      if (BankAccountService().isLowForEmi(
                        finance.getMonthlyEMI(),
                      )) ...[
                        const SizedBox(height: 12),
                        Text(
                          'Low bank vs EMI  tap to fund.',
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
                  const SizedBox(height: AppSpacing.xl),
                  Text('Next dues', style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 6),
                  Text(
                    'Soonest EMI obligations',
                    style: theme.textTheme.bodyMedium,
                  ),
                  const SizedBox(height: AppSpacing.md),
                  ...upcoming.take(3).map((loan) {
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
                      child: Row(
                        children: [
                          Container(
                            width: 4,
                            height: 48,
                            decoration: BoxDecoration(
                              color: accent,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  loan.loanName,
                                  style: theme.textTheme.titleMedium,
                                ),
                                Text(
                                  finance.emiDueLabel(loan),
                                  style: theme.textTheme.bodySmall?.copyWith(
                                    color: accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          Text(
                            '₹${loan.emi.toStringAsFixed(0)}',
                            style: theme.textTheme.headlineSmall,
                          ),
                        ],
                      ),
                    );
                  }),
                ],
                const SizedBox(height: AppSpacing.xl),
                Text('Move money', style: theme.textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'Banks, loans, markets, statements',
                  style: theme.textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Row(
                  children: [
                    QuickActionButton(
                      icon: Icons.account_balance_rounded,
                      label: 'Bank',
                      color: AppColors.inkSoft,
                      onTap: () => Navigator.push(
                        context,
                        fosRoute(const BankAccountPage()),
                      ),
                    ),
                    QuickActionButton(
                      icon: Icons.menu_book_rounded,
                      label: 'Khata',
                      color: const Color(0xFF1F7A6E),
                      onTap: () => Navigator.push(
                        context,
                        fosRoute(const KhataPage()),
                      ),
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
                      onTap: () => Navigator.push(
                        context,
                        fosRoute(const StockPage()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    QuickActionButton(
                      icon: Icons.calendar_month_outlined,
                      label: 'Calendar',
                      color: AppColors.brass,
                      onTap: () => Navigator.push(
                        context,
                        fosRoute(const EmiCalendarPage()),
                      ),
                    ),
                    QuickActionButton(
                      icon: Icons.picture_as_pdf_outlined,
                      label: 'Statement',
                      color: AppColors.brassDeep,
                      onTap: () => Navigator.push(
                        context,
                        fosRoute(const ExportReportPage()),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xl),
                Text('Liquidity', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                FosMetricTile(
                  label: 'Bank',
                  value: '₹${finance.getBankBalance().toStringAsFixed(0)}',
                  icon: Icons.account_balance_rounded,
                  color: AppColors.brassDeep,
                  onTap: () => Navigator.push(
                    context,
                    fosRoute(const BankAccountPage()),
                  ),
                ),
                FosMetricTile(
                  label: 'Cash',
                  value: '₹${finance.getCashBalance().toStringAsFixed(0)}',
                  icon: Icons.payments_rounded,
                  color: AppColors.brass,
                  onTap: () =>
                      Navigator.push(context, fosRoute(CashWalletPage())),
                ),
                FosMetricTile(
                  label: 'Portfolio',
                  value:
                      '₹${finance.getCurrentPortfolio().toStringAsFixed(0)}',
                  icon: Icons.trending_up_rounded,
                  color: AppColors.mint,
                  onTap: () => Navigator.push(
                    context,
                    fosRoute(const StockPage()),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Obligations', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                FosMetricTile(
                  label: 'Loans outstanding',
                  value: '₹${finance.getLoanAmount().toStringAsFixed(0)}',
                  icon: Icons.handshake_outlined,
                  color: AppColors.coral,
                  onTap: () => Navigator.push(context, fosRoute(LoanPage())),
                ),
                FosMetricTile(
                  label: 'Monthly EMI',
                  value: '₹${finance.getMonthlyEMI().toStringAsFixed(0)}',
                  icon: Icons.calendar_month_outlined,
                  color: AppColors.inkSoft,
                  onTap: () =>
                      Navigator.push(context, fosRoute(const EMIPage())),
                ),
                FosMetricTile(
                  label: 'Khata net',
                  value: '₹${khata.netKhata.toStringAsFixed(0)}',
                  icon: Icons.menu_book_rounded,
                  color: AppColors.mint,
                  onTap: () => Navigator.push(
                    context,
                    fosRoute(const KhataPage()),
                  ),
                ),
                const SizedBox(height: AppSpacing.lg),
                Text('Cashflow', style: theme.textTheme.headlineSmall),
                const SizedBox(height: AppSpacing.md),
                FosMetricTile(
                  label: 'Income',
                  value: '₹${finance.getTotalIncome().toStringAsFixed(0)}',
                  icon: Icons.south_west_rounded,
                  color: AppColors.mint,
                  onTap: () =>
                      Navigator.push(context, fosRoute(TransactionPage())),
                ),
                FosMetricTile(
                  label: 'Expenses',
                  value: '₹${finance.getTotalExpense().toStringAsFixed(0)}',
                  icon: Icons.north_east_rounded,
                  color: AppColors.coral,
                  onTap: () =>
                      Navigator.push(context, fosRoute(TransactionPage())),
                ),
                FosMetricTile(
                  label: 'Health score',
                  value: '${finance.getFinancialHealthScore()}/100',
                  icon: Icons.favorite_outline_rounded,
                  color: AppColors.brass,
                ),
                const SizedBox(height: AppSpacing.md),
                    FosSecondaryButton(
                      label: 'Open full reports',
                      icon: Icons.assessment_outlined,
                      onPressed: () =>
                          Navigator.push(context, fosRoute(ReportsPage())),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
