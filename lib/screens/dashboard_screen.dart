import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/invoice.dart';
import '../models/expense.dart';
import '../services/firestore_service.dart';
import '../theme/app_theme.dart';
import '../widgets/wave_painters.dart';
import 'add_expense_screen.dart';
import 'receipt_screen.dart';
import 'sales_history_screen.dart';
import 'expense_history_screen.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final FirestoreService _firestoreService = FirestoreService();

  // Cache streams to prevent parent rebuilds from resetting StreamBuilders
  // and causing dashboard flickering or empty states.
  late final Stream<List<Invoice>> _invoicesStream;
  late final Stream<List<Expense>> _expensesStream;

  @override
  void initState() {
    super.initState();
    _invoicesStream = _firestoreService.getTodayInvoices();
    _expensesStream = _firestoreService.getTodayExpenses();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<Invoice>>(
      stream: _invoicesStream,
      builder: (context, invoiceSnapshot) {
        if (invoiceSnapshot.connectionState == ConnectionState.waiting) {
          return const _DashboardSkeleton();
        }

        if (invoiceSnapshot.hasError) {
          return Center(
            child: Text(
              'Failed to load invoices: ${invoiceSnapshot.error}',
              style: TextStyle(color: Colors.grey.shade600),
            ),
          );
        }

        final invoices = invoiceSnapshot.data ?? [];

        int totalItemsSold = 0;
        double totalRevenue = 0;

        for (var invoice in invoices) {
          totalItemsSold += invoice.totalItemCount;
          totalRevenue += invoice.total;
        }

        return StreamBuilder<List<Expense>>(
          stream: _expensesStream,
          builder: (context, expenseSnapshot) {
            if (expenseSnapshot.connectionState == ConnectionState.waiting) {
              return const _DashboardSkeleton();
            }

            if (expenseSnapshot.hasError) {
              return Center(
                child: Text(
                  'Failed to load expenses: ${expenseSnapshot.error}',
                  style: TextStyle(color: Colors.grey.shade600),
                ),
              );
            }

            final expenses = expenseSnapshot.data ?? [];

            double totalExpense = 0;
            for (var expense in expenses) {
              totalExpense += expense.amount;
            }

            final netAmount = totalRevenue - totalExpense;

            return SingleChildScrollView(
              padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.of(context).padding.bottom),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 4,
                        height: 24,
                        decoration: BoxDecoration(
                          color: AppColors.primary,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                      const SizedBox(width: 10),
                      const Icon(Icons.bar_chart_rounded, color: AppColors.primary, size: 24),
                      const SizedBox(width: 6),
                      const Text(
                        "Today's Summary",
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          title: 'Items Sold',
                          value: totalItemsSold.toString(),
                          color: AppColors.textDark,
                          iconColor: const Color(0xFF2563EB),
                          circleColor: const Color(0xFFBFDBFE),
                          waveColor: const Color(0xFFDBEAFE),
                          icon: Icons.shopping_bag_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          title: 'Revenue',
                          value: '৳${totalRevenue.toStringAsFixed(2)}',
                          color: AppColors.primary,
                          iconColor: AppColors.primary,
                          circleColor: const Color(0xFFB7E4C7),
                          waveColor: const Color(0xFFD1F0DC),
                          icon: Icons.trending_up_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _SummaryCard(
                          title: 'Expenses',
                          value: '৳${totalExpense.toStringAsFixed(2)}',
                          color: const Color(0xFFDC2626),
                          iconColor: const Color(0xFFDC2626),
                          circleColor: const Color(0xFFFECACA),
                          waveColor: const Color(0xFFFEE2E2),
                          icon: Icons.trending_down_rounded,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: _SummaryCard(
                          title: 'Net Amount',
                          value: '৳${netAmount.toStringAsFixed(2)}',
                          color: netAmount >= 0 ? AppColors.primary : const Color(0xFFDC2626),
                          iconColor: netAmount >= 0 ? AppColors.primary : const Color(0xFFDC2626),
                          circleColor: netAmount >= 0 ? const Color(0xFFB7E4C7) : const Color(0xFFFECACA),
                          waveColor: netAmount >= 0 ? const Color(0xFFD1F0DC) : const Color(0xFFFEE2E2),
                          icon: Icons.account_balance_wallet_rounded,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 22),
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: _buildInvoicesColumn(context, invoices),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildExpensesColumn(context, expenses),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  // ------------------------------------------------------------
  // RECENT INVOICES COLUMN
  // ------------------------------------------------------------
  Widget _buildInvoicesColumn(BuildContext context, List<Invoice> invoices) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionPill(
          icon: Icons.description_outlined,
          title: 'Recent Invoices',
          trailing: const Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'All',
                style: TextStyle(color: Colors.white, fontSize: 12, fontWeight: FontWeight.w700),
              ),
              SizedBox(width: 2),
              Icon(Icons.arrow_forward_rounded, color: Colors.white, size: 15),
            ],
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SalesHistoryScreen()),
            );
          },
        ),
        const SizedBox(height: 10),
        invoices.isEmpty
            ? _EmptyStateCard(message: 'No sales yet today', icon: Icons.receipt_outlined, compact: true)
            : Column(
                children: invoices.take(3).map((invoice) {
                  final time = DateFormat('hh:mm a').format(invoice.date.toDate());
                  return _CompactListCard(
                    icon: Icons.description_outlined,
                    iconColor: AppColors.primary,
                    iconBgColor: const Color(0xFFD8EFE2),
                    title: 'Invoice #${invoice.invoiceNumber}',
                    subtitle: time,
                    amount: '৳${invoice.total.toStringAsFixed(2)}',
                    amountColor: AppColors.primary,
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => ReceiptScreen(invoice: invoice)),
                      );
                    },
                  );
                }).toList(),
              ),
      ],
    );
  }

  // ------------------------------------------------------------
  // TODAY'S EXPENSES COLUMN
  // ------------------------------------------------------------
  Widget _buildExpensesColumn(BuildContext context, List<Expense> expenses) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _SectionPill(
          icon: Icons.account_balance_wallet_outlined,
          title: "Today's Expenses",
          trailing: GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const AddExpenseScreen()),
              );
            },
            child: Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(color: Colors.white, shape: BoxShape.circle),
              child: const Icon(Icons.add_rounded, color: AppColors.primary, size: 20),
            ),
          ),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const ExpenseHistoryScreen()),
            );
          },
        ),
        const SizedBox(height: 10),
        expenses.isEmpty
            ? _EmptyStateCard(message: 'No expenses added today', icon: Icons.money_off_outlined, compact: true)
            : Column(
                children: expenses.take(3).map((expense) {
                  return _CompactListCard(
                    icon: Icons.payments_outlined,
                    iconColor: const Color(0xFFDC2626),
                    iconBgColor: const Color(0xFFFEE2E2),
                    title: expense.title,
                    subtitle: expense.category,
                    amount: '৳${expense.amount.toStringAsFixed(2)}',
                    amountColor: const Color(0xFFDC2626),
                  );
                }).toList(),
              ),
      ],
    );
  }
}

// ------------------------------------------------------------
// DARK GREEN SECTION HEADER PILL
// ------------------------------------------------------------
class _SectionPill extends StatelessWidget {
  final IconData icon;
  final String title;
  final Widget trailing;
  final VoidCallback onTap;

  const _SectionPill({
    required this.icon,
    required this.title,
    required this.trailing,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        borderRadius: BorderRadius.circular(22),
        onTap: onTap,
        // Fixed height keeps both section pills the same size.
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Row(
            children: [
              Icon(icon, color: Colors.white, size: 17),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              const SizedBox(width: 4),
              trailing,
            ],
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// SUMMARY CARD (icon circle, title, value, wave at the bottom)
// ------------------------------------------------------------
class _SummaryCard extends StatelessWidget {
  final String title;
  final String value;
  final Color color;
  final Color iconColor;
  final Color circleColor;
  final Color waveColor;
  final IconData icon;

  const _SummaryCard({
    required this.title,
    required this.value,
    required this.color,
    required this.iconColor,
    required this.circleColor,
    required this.waveColor,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.06),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(painter: CardWavePainter(color: waveColor)),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 16, 12, 22),
              child: Row(
                children: [
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(color: circleColor, shape: BoxShape.circle),
                    child: Icon(icon, size: 22, color: iconColor),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12.5,
                            color: AppColors.textDark,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        const SizedBox(height: 4),
                        FittedBox(
                          fit: BoxFit.scaleDown,
                          alignment: Alignment.centerLeft,
                          child: Text(
                            value,
                            maxLines: 1,
                            style: TextStyle(
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                              color: color,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EmptyStateCard extends StatelessWidget {
  final String message;
  final IconData icon;
  final bool compact;

  const _EmptyStateCard({required this.message, required this.icon, this.compact = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(vertical: compact ? 14 : 20, horizontal: compact ? 8 : 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        children: [
          Icon(icon, size: compact ? 24 : 32, color: Colors.grey.shade400),
          SizedBox(height: compact ? 4 : 6),
          Text(
            message,
            textAlign: TextAlign.center,
            style: TextStyle(color: Colors.grey.shade500, fontSize: compact ? 11 : 13),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------
// COMPACT LIST CARD (used in the side-by-side columns)
// ------------------------------------------------------------
class _CompactListCard extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final Color iconBgColor;
  final String title;
  final String subtitle;
  final String amount;
  final Color amountColor;
  final VoidCallback? onTap;

  const _CompactListCard({
    required this.icon,
    required this.iconColor,
    required this.iconBgColor,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.amountColor,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        elevation: 2,
        shadowColor: Colors.black.withValues(alpha: 0.08),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 10),
            child: Row(
              children: [
                Container(
                  width: 34,
                  height: 34,
                  decoration: BoxDecoration(color: iconBgColor, shape: BoxShape.circle),
                  child: Icon(icon, size: 18, color: iconColor),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontWeight: FontWeight.w800,
                          fontSize: 12.5,
                          color: AppColors.textDark,
                        ),
                      ),
                      const SizedBox(height: 1),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontSize: 10.5, color: Colors.grey.shade600),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        amount,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(fontWeight: FontWeight.w800, fontSize: 13.5, color: amountColor),
                      ),
                    ],
                  ),
                ),
                if (onTap != null)
                  Icon(Icons.chevron_right_rounded, size: 20, color: Colors.grey.shade600),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ------------------------------------------------------------
// SHIMMER PRIMITIVE
// ------------------------------------------------------------
class _ShimmerBox extends StatefulWidget {
  final double? width;
  final double height;
  final BorderRadius borderRadius;

  const _ShimmerBox({
    this.width,
    required this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  State<_ShimmerBox> createState() => _ShimmerBoxState();
}

class _ShimmerBoxState extends State<_ShimmerBox> with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _opacity;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat(reverse: true);
    _opacity = Tween<double>(begin: 0.4, end: 1.0).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _opacity,
      builder: (context, child) {
        return Opacity(
          opacity: _opacity.value,
          child: Container(
            width: widget.width,
            height: widget.height,
            decoration: BoxDecoration(
              color: Colors.grey.shade300,
              borderRadius: widget.borderRadius,
            ),
          ),
        );
      },
    );
  }
}

// ------------------------------------------------------------
// DASHBOARD SKELETON (shown while streams are first loading)
// ------------------------------------------------------------
class _DashboardSkeleton extends StatelessWidget {
  const _DashboardSkeleton();

  Widget _summaryCardSkeleton() {
    return Container(
      padding: const EdgeInsets.all(14.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Row(
        children: [
          _ShimmerBox(width: 42, height: 42, borderRadius: BorderRadius.all(Radius.circular(21))),
          SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(width: 60, height: 10),
                SizedBox(height: 10),
                _ShimmerBox(width: 80, height: 16),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _compactCardSkeleton() {
    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: const Row(
        children: [
          _ShimmerBox(width: 34, height: 34, borderRadius: BorderRadius.all(Radius.circular(17))),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _ShimmerBox(height: 10),
                SizedBox(height: 8),
                _ShimmerBox(width: 50, height: 9),
                SizedBox(height: 6),
                _ShimmerBox(width: 40, height: 12),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(16, 4, 16, 24 + MediaQuery.of(context).padding.bottom),
      physics: const NeverScrollableScrollPhysics(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: _ShimmerBox(width: 160, height: 20),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(child: _summaryCardSkeleton()),
              const SizedBox(width: 12),
              Expanded(child: _summaryCardSkeleton()),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(child: _summaryCardSkeleton()),
              const SizedBox(width: 12),
              Expanded(child: _summaryCardSkeleton()),
            ],
          ),
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _ShimmerBox(height: 34, borderRadius: BorderRadius.all(Radius.circular(22))),
                    const SizedBox(height: 10),
                    _compactCardSkeleton(),
                    _compactCardSkeleton(),
                    _compactCardSkeleton(),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const _ShimmerBox(height: 34, borderRadius: BorderRadius.all(Radius.circular(22))),
                    const SizedBox(height: 10),
                    _compactCardSkeleton(),
                    _compactCardSkeleton(),
                    _compactCardSkeleton(),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
