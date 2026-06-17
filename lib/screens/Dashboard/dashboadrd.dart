import 'package:flutter/material.dart';
import 'package:expense_tracker/screens/Budget/createBudget.dart';
import 'package:expense_tracker/screens/Expensis/expensehistory.dart';
import 'package:expense_tracker/screens/Expensis/addExpense.dart';
import 'package:expense_tracker/screens/Incom/incomeHistory.dart';
import 'package:expense_tracker/screens/Incom/addIncome.dart';
import 'package:expense_tracker/screens/Profile.dart/profile.dart';
import 'package:expense_tracker/screens/Notification/notification.dart';
import 'package:expense_tracker/core/theme.dart';
import 'package:expense_tracker/Models/expense_model.dart';
import 'package:expense_tracker/Models/income_model.dart';
import 'package:expense_tracker/Models/budget_model.dart';
import 'package:expense_tracker/services/budget_service.dart';
import 'package:expense_tracker/services/expense_service.dart';
import 'package:expense_tracker/services/income_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final _expenseService = ExpenseService();
  final _incomeService = IncomeService();
  final _budgetService = BudgetService();

  static const Color _backgroundColor = Color(0xFFF4F8F7);
  static const Color _textColor = Color(0xFF1B2B2A);

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: _backgroundColor,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          physics: const BouncingScrollPhysics(),
          slivers: [
            SliverToBoxAdapter(child: _buildHeader()),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(20, 24, 20, 28),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _buildSectionTitle('Overview', 'This month'),
                  const SizedBox(height: 14),
                  if (user == null)
                    _buildMessageCard('Please sign in to load your dashboard.')
                  else
                    StreamBuilder<List<IncomeModel>>(
                      stream: _incomeService.getIncomes(user.uid),
                      builder: (context, incomeSnapshot) {
                        return StreamBuilder<List<ExpenseModel>>(
                          stream: _expenseService.getExpenses(user.uid),
                          builder: (context, expenseSnapshot) {
                            if (!incomeSnapshot.hasData &&
                                !expenseSnapshot.hasData &&
                                (incomeSnapshot.connectionState ==
                                        ConnectionState.waiting ||
                                    expenseSnapshot.connectionState ==
                                        ConnectionState.waiting)) {
                              return const Center(
                                child: Padding(
                                  padding: EdgeInsets.all(32),
                                  child: CircularProgressIndicator(
                                    color: AppTheme.primaryColor,
                                  ),
                                ),
                              );
                            }

                            if (incomeSnapshot.hasError ||
                                expenseSnapshot.hasError) {
                              return _buildMessageCard(
                                'Could not load dashboard data.',
                              );
                            }

                            return StreamBuilder<BudgetModel?>(
                              stream: _budgetService.getBudget(
                                user.uid,
                                DateTime.now(),
                              ),
                              builder: (context, budgetSnapshot) {
                                return _buildDashboardContent(
                                  incomeSnapshot.data ?? const [],
                                  expenseSnapshot.data ?? const [],
                                  budgetSnapshot.data,
                                );
                              },
                            );
                          },
                        );
                      },
                    ),
                ]),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(30)),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: Colors.white, width: 2),
            ),
            child: const CircleAvatar(
              radius: 24,
              backgroundColor: Colors.white24,
              child: Icon(Icons.person_rounded, color: Colors.white, size: 30),
            ),
          ),
          const SizedBox(width: 13),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back,',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 2),
                Text(
                  FirebaseAuth.instance.currentUser?.displayName?.trim().isNotEmpty ==
                          true
                      ? FirebaseAuth.instance.currentUser!.displayName!
                      : 'Finance User',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 21,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Material(
            color: Colors.white.withOpacity(0.18),
            shape: const CircleBorder(),
            child: IconButton(
              onPressed: () {
                Navigator.of(context).push(PageRouteBuilder(
                  transitionDuration: const Duration(milliseconds: 420),
                  reverseTransitionDuration: const Duration(milliseconds: 320),
                  pageBuilder: (context, animation, secondaryAnimation) => const NotificationScreen(),
                  transitionsBuilder: (context, animation, secondaryAnimation, child) {
                    final position = Tween<Offset>(
                      begin: const Offset(0.2, 0),
                      end: Offset.zero,
                    ).animate(CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeOutCubic,
                    ));
                    final opacity = CurvedAnimation(
                      parent: animation,
                      curve: Curves.easeIn,
                    );
                    return SlideTransition(
                      position: position,
                      child: FadeTransition(opacity: opacity, child: child),
                    );
                  },
                ));
              },
              icon: const Badge(
                smallSize: 8,
                child: Icon(
                  Icons.notifications_none_rounded,
                  color: Colors.white,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(
    String title, [
    String? action,
    VoidCallback? onActionTap,
  ]) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: const TextStyle(
              color: _textColor,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
        if (action != null)
          InkWell(
            onTap: onActionTap,
            borderRadius: BorderRadius.circular(8),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Text(
                action,
                style: const TextStyle(
                  color: AppTheme.primaryColor,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSummaryGridFor({
    required double income,
    required double expenses,
    required double? budget,
  }) {
    final savings = income - expenses;
    final cards = [
      _SummaryData(
        'Total Income',
        _currency(income),
        Icons.arrow_downward_rounded,
        const Color(0xFF2CA58D),
      ),
      _SummaryData(
        'Total Expenses',
        _currency(expenses),
        Icons.arrow_upward_rounded,
        const Color(0xFFFF6B6B),
      ),
      _SummaryData(
        'Savings',
        _currency(savings),
        Icons.savings_outlined,
        const Color(0xFF6C78E5),
      ),
      _SummaryData(
        'Remaining Budget',
        budget == null ? 'Not set' : _currency(budget - expenses),
        Icons.account_balance_wallet_outlined,
        AppTheme.primaryColor,
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final itemWidth = (constraints.maxWidth - 12) / 2;
        return Wrap(
          spacing: 12,
          runSpacing: 12,
          children: cards
              .map(
                (card) =>
                    SizedBox(width: itemWidth, child: _buildSummaryCard(card)),
              )
              .toList(),
        );
      },
    );
  }

  Widget _buildSummaryCard(_SummaryData data) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF43625F).withOpacity(0.08),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 38,
            height: 38,
            decoration: BoxDecoration(
              color: data.color.withOpacity(0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(data.icon, color: data.color, size: 21),
          ),
          const SizedBox(height: 14),
          Text(
            data.label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(color: Color(0xFF748280), fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            data.amount,
            style: const TextStyle(
              color: _textColor,
              fontSize: 20,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuickActions() {
    const actions = [
      _ActionData('Add Expense', Icons.remove_rounded, Color(0xFFFF6B6B)),
      _ActionData('Add Income', Icons.add_rounded, AppTheme.primaryColor),
      _ActionData('Set Budget', Icons.tune_rounded, Color(0xFF6C78E5)),
    ];

    return Row(
      children: actions.map((action) {
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(right: action == actions.last ? 0 : 10),
            child: InkWell(
              onTap: () => _openQuickAction(action.label),
              borderRadius: BorderRadius.circular(16),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  vertical: 16,
                  horizontal: 5,
                ),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: const Color(0xFFE7EFEE)),
                ),
                child: Column(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: action.color.withOpacity(0.12),
                        shape: BoxShape.circle,
                      ),
                      child: Icon(action.icon, color: action.color),
                    ),
                    const SizedBox(height: 9),
                    Text(
                      action.label,
                      maxLines: 1,
                      style: const TextStyle(
                        color: _textColor,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildSpendingChart(List<ExpenseModel> expenses) {
    const days = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    final now = DateTime.now();
    final startOfWeek = DateTime(
      now.year,
      now.month,
      now.day,
    ).subtract(Duration(days: now.weekday - 1));
    final totals = List<double>.filled(7, 0);
    for (final expense in expenses) {
      final day = DateTime(
        expense.date.year,
        expense.date.month,
        expense.date.day,
      );
      final index = day.difference(startOfWeek).inDays;
      if (index >= 0 && index < 7) totals[index] += expense.amount;
    }
    final maxTotal = totals.fold<double>(
      0,
      (maximum, value) => value > maximum ? value : maximum,
    );
    final barHeights = totals
        .map((value) => maxTotal == 0 ? 8.0 : 100 * value / maxTotal + 8)
        .toList();
    final weeklyTotal = totals.fold<double>(0, (sum, value) => sum + value);

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Weekly Spending',
                      style: TextStyle(
                        color: _textColor,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${_currency(weeklyTotal)} this week',
                      style: const TextStyle(
                        color: Color(0xFF7A8886),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 22),
          SizedBox(
            height: 135,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(barHeights.length, (index) {
                final isHighlighted = index == now.weekday - 1;
                return Expanded(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AnimatedContainer(
                        duration: const Duration(milliseconds: 300),
                        width: 18,
                        height: barHeights[index],
                        decoration: BoxDecoration(
                          color: isHighlighted
                              ? AppTheme.secondaryColor
                              : AppTheme.primaryColor.withOpacity(0.28),
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        days[index],
                        style: TextStyle(
                          color: isHighlighted
                              ? AppTheme.primaryColor
                              : const Color(0xFF91A09E),
                          fontSize: 11,
                          fontWeight: isHighlighted
                              ? FontWeight.w700
                              : FontWeight.w400,
                        ),
                      ),
                    ],
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategorySpending(List<ExpenseModel> expenses) {
    final totals = <String, double>{};
    for (final expense in expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    final sorted = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final visible = sorted.take(5).toList();
    final maximum = visible.isEmpty ? 0.0 : visible.first.value;

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Category Spending',
            style: TextStyle(
              color: _textColor,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 18),
          if (visible.isEmpty)
            const Text(
              'No expense data yet.',
              style: TextStyle(color: Color(0xFF879492)),
            )
          else
            ...visible.map(
              (category) => Padding(
              padding: const EdgeInsets.only(bottom: 16),
              child: Column(
                children: [
                  Row(
                    children: [
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: _categoryColor(category.key),
                          shape: BoxShape.circle,
                        ),
                      ),
                      const SizedBox(width: 9),
                      Expanded(
                        child: Text(
                          category.key,
                          style: const TextStyle(
                            color: _textColor,
                            fontSize: 13,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        _currency(category.value),
                        style: const TextStyle(
                          color: _textColor,
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 9),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(6),
                    child: LinearProgressIndicator(
                      value: maximum == 0 ? 0 : category.value / maximum,
                      minHeight: 7,
                      backgroundColor: _categoryColor(
                        category.key,
                      ).withOpacity(0.12),
                      valueColor: AlwaysStoppedAnimation(
                        _categoryColor(category.key),
                      ),
                    ),
                  ),
                ],
              ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildDashboardContent(
    List<IncomeModel> incomes,
    List<ExpenseModel> expenses,
    BudgetModel? budget,
  ) {
    final now = DateTime.now();
    final monthlyIncomes = incomes
        .where(
          (item) =>
              item.date.year == now.year && item.date.month == now.month,
        )
        .toList();
    final monthlyExpenses = expenses
        .where(
          (item) =>
              item.date.year == now.year && item.date.month == now.month,
        )
        .toList();
    final totalIncome = monthlyIncomes.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );
    final totalExpenses = monthlyExpenses.fold<double>(
      0,
      (sum, item) => sum + item.amount,
    );

    return Column(
      children: [
        _buildSummaryGridFor(
          income: totalIncome,
          expenses: totalExpenses,
          budget: budget?.monthlyBudget,
        ),
        const SizedBox(height: 28),
        _buildSectionTitle('Quick Actions'),
        const SizedBox(height: 14),
        _buildQuickActions(),
        const SizedBox(height: 28),
        _buildSectionTitle('Analytics'),
        const SizedBox(height: 14),
        _buildSpendingChart(expenses),
        const SizedBox(height: 16),
        _buildCategorySpending(monthlyExpenses),
      ],
    );
  }

  Widget _buildMessageCard(String message) {
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Center(child: Text(message)),
    );
  }

  void _openQuickAction(String label) {
    final screen = switch (label) {
      'Add Expense' => const AddExpenseScreen(),
      'Add Income' => const AddIncomeScreen(),
      _ => const CreateBudgetScreen(),
    };
    Navigator.push(context, MaterialPageRoute(builder: (_) => screen));
  }

  String _currency(double value) {
    final sign = value < 0 ? '-' : '';
    return '$sign\$${value.abs().toStringAsFixed(2)}';
  }

  Color _categoryColor(String category) {
    switch (category) {
      case 'Food':
        return const Color(0xFFFF8B6A);
      case 'Shopping':
        return const Color(0xFF6C78E5);
      case 'Transport':
        return AppTheme.primaryColor;
      case 'Bills':
        return const Color(0xFFF1B44C);
      case 'Entertainment':
        return const Color(0xFFE26DA5);
      case 'Health':
        return const Color(0xFF4CAF87);
      default:
        return const Color(0xFF7D8A88);
    }
  }

  Widget _buildBottomNavigation() {
    const items = [
      BottomNavigationBarItem(
        icon: Icon(Icons.grid_view_rounded),
        label: 'Dashboard',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.receipt_long_outlined),
        label: 'Expenses',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.trending_up_rounded),
        label: 'Income',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.account_balance_wallet_outlined),
        label: 'Budget',
      ),
      BottomNavigationBarItem(
        icon: Icon(Icons.person_outline_rounded),
        label: 'Profile',
      ),
    ];

    return BottomNavigationBar(
      currentIndex: _selectedIndex,

      onTap: (index) {
        setState(() {
          _selectedIndex = index;
        });

        if (index == 1) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ExpenseHistoryScreen(),
            ),
          );
          return;
        }

        if (index == 2) {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const IncomeHistoryScreen(),
            ),
          );
          return;
        }

        if (index == 3) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const CreateBudgetScreen()),
          );
          return;
        }

        if (index == 4) {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const ProfileScreen()),
          );
          return;
        }
      },
      type: BottomNavigationBarType.fixed,
      backgroundColor: Colors.white,
      selectedItemColor: AppTheme.primaryColor,
      unselectedItemColor: const Color(0xFF9AA7A5),
      selectedLabelStyle: const TextStyle(
        fontSize: 10,
        fontWeight: FontWeight.w600,
      ),
      unselectedLabelStyle: const TextStyle(fontSize: 10),
      elevation: 14,
      items: items,
    );
  }
}

class _SummaryData {
  const _SummaryData(this.label, this.amount, this.icon, this.color);

  final String label;
  final String amount;
  final IconData icon;
  final Color color;
}

class _ActionData {
  const _ActionData(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}
