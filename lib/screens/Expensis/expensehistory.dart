import 'package:flutter/material.dart';

import 'package:expense_tracker/core/theme.dart';
import 'package:expense_tracker/Models/expense_model.dart';
import 'package:expense_tracker/screens/Expensis/addExpense.dart';
import 'package:expense_tracker/services/expense_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class ExpenseHistoryScreen extends StatefulWidget {
  const ExpenseHistoryScreen({super.key});

  @override
  State<ExpenseHistoryScreen> createState() => _ExpenseHistoryScreenState();
}

class _ExpenseHistoryScreenState extends State<ExpenseHistoryScreen> {
  static const Color _backgroundColor = Color(0xFFF4F8F7);
  static const Color _textColor = Color(0xFF1B2B2A);

  final TextEditingController _searchController = TextEditingController();
  final ExpenseService _expenseService = ExpenseService();
  String _selectedCategory = 'All';

  List<ExpenseModel> _filteredExpenses(List<ExpenseModel> expenses) {
    final query = _searchController.text.trim().toLowerCase();
    return expenses.where((expense) {
      final matchesCategory =
          _selectedCategory == 'All' || expense.category == _selectedCategory;
      final matchesSearch =
          query.isEmpty ||
          expense.category.toLowerCase().contains(query) ||
          expense.paymentMethod.toLowerCase().contains(query) ||
          expense.description.toLowerCase().contains(query) ||
          _formatDate(expense.date).toLowerCase().contains(query);
      return matchesCategory && matchesSearch;
    }).toList();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Expense History',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        centerTitle: false,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopSection(),
            Expanded(
              child: user == null
                  ? _buildMessageState('Please sign in to view expenses.')
                  : StreamBuilder<List<ExpenseModel>>(
                      stream: _expenseService.getExpenses(user.uid),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                            child: CircularProgressIndicator(
                              color: AppTheme.primaryColor,
                            ),
                          );
                        }
                        if (snapshot.hasError) {
                          return _buildMessageState(
                            'Could not load expenses:\n${snapshot.error}',
                          );
                        }

                        final expenses = _filteredExpenses(
                          snapshot.data ?? const [],
                        );
                        if (expenses.isEmpty) return _buildEmptyState();

                        return ListView.separated(
                          physics: const BouncingScrollPhysics(),
                          padding: const EdgeInsets.fromLTRB(20, 22, 20, 100),
                          itemCount: expenses.length,
                          separatorBuilder: (_, _) =>
                              const SizedBox(height: 13),
                          itemBuilder: (context, index) =>
                              _buildExpenseCard(expenses[index]),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddExpenseScreen()),
          );
        },
        backgroundColor: AppTheme.secondaryColor,
        foregroundColor: Colors.white,
        elevation: 5,
        child: const Icon(Icons.add_rounded, size: 30),
      ),
    );
  }

  Widget _buildTopSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 22),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(bottom: Radius.circular(28)),
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: (_) => setState(() {}),
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Search expenses',
                hintStyle: const TextStyle(color: Color(0xFF8C9997)),
                prefixIcon: const Icon(
                  Icons.search_rounded,
                  color: AppTheme.primaryColor,
                ),
                suffixIcon: _searchController.text.isEmpty
                    ? null
                    : IconButton(
                        onPressed: () {
                          _searchController.clear();
                          setState(() {});
                        },
                        icon: const Icon(Icons.close_rounded),
                      ),
                filled: true,
                fillColor: Colors.white,
                contentPadding: const EdgeInsets.symmetric(vertical: 14),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Material(
            color: Colors.white,
            borderRadius: BorderRadius.circular(15),
            child: InkWell(
              onTap: _showFilterSheet,
              borderRadius: BorderRadius.circular(15),
              child: SizedBox(
                width: 54,
                height: 54,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    const Icon(
                      Icons.tune_rounded,
                      color: AppTheme.primaryColor,
                    ),
                    if (_selectedCategory != 'All')
                      const Positioned(
                        top: 10,
                        right: 10,
                        child: CircleAvatar(
                          radius: 4,
                          backgroundColor: Color(0xFFFF6B6B),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseCard(ExpenseModel expense) {
    final categoryStyle = _categoryStyle(expense.category);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF43625F).withValues(alpha: 0.07),
            blurRadius: 16,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: categoryStyle.color.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(
              categoryStyle.icon,
              color: categoryStyle.color,
              size: 25,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        expense.category,
                        style: const TextStyle(
                          color: _textColor,
                          fontSize: 16,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    Text(
                      '-\$${expense.amount.toStringAsFixed(2)}',
                      style: const TextStyle(
                        color: Color(0xFFFF6B6B),
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 7),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      size: 14,
                      color: Color(0xFF879492),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      _formatDate(expense.date),
                      style: const TextStyle(
                        color: Color(0xFF879492),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.account_balance_wallet_outlined,
                      size: 15,
                      color: AppTheme.primaryColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      expense.paymentMethod,
                      style: const TextStyle(
                        color: AppTheme.primaryColor,
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              Icons.receipt_long_outlined,
              size: 64,
              color: AppTheme.primaryColor.withValues(alpha: 0.45),
            ),
            const SizedBox(height: 14),
            const Text(
              'No expenses found',
              style: TextStyle(
                color: _textColor,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 5),
            const Text(
              'Try changing your search or filter.',
              style: TextStyle(color: Color(0xFF879492)),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageState(String message) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Text(
          message,
          textAlign: TextAlign.center,
          style: const TextStyle(color: Color(0xFF879492), fontSize: 15),
        ),
      ),
    );
  }

  void _showFilterSheet() {
    const categories = [
      'All',
      'Food',
      'Shopping',
      'Transport',
      'Bills',
      'Entertainment',
      'Health',
      'Other',
    ];

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 4,
                    decoration: BoxDecoration(
                      color: const Color(0xFFD9E3E1),
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Filter by category',
                  style: TextStyle(
                    color: _textColor,
                    fontSize: 19,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 9,
                  runSpacing: 9,
                  children: categories.map((category) {
                    final isSelected = category == _selectedCategory;
                    return ChoiceChip(
                      label: Text(category),
                      selected: isSelected,
                      onSelected: (_) {
                        setState(() => _selectedCategory = category);
                        Navigator.pop(context);
                      },
                      selectedColor: AppTheme.primaryColor,
                      backgroundColor: _backgroundColor,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : _textColor,
                        fontWeight: FontWeight.w600,
                      ),
                      side: BorderSide.none,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    );
                  }).toList(),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  String _formatDate(DateTime date) {
    const months = [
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
    return '${months[date.month - 1]} ${date.day}, ${date.year}';
  }

  _CategoryStyle _categoryStyle(String category) {
    switch (category) {
      case 'Food':
        return const _CategoryStyle(
          Icons.restaurant_rounded,
          Color(0xFFFF8B6A),
        );
      case 'Shopping':
        return const _CategoryStyle(
          Icons.shopping_bag_rounded,
          Color(0xFF6C78E5),
        );
      case 'Transport':
        return const _CategoryStyle(
          Icons.directions_car_rounded,
          AppTheme.primaryColor,
        );
      case 'Bills':
        return const _CategoryStyle(
          Icons.receipt_long_rounded,
          Color(0xFFF1B44C),
        );
      case 'Entertainment':
        return const _CategoryStyle(
          Icons.movie_rounded,
          Color(0xFFE26DA5),
        );
      case 'Health':
        return const _CategoryStyle(
          Icons.health_and_safety_rounded,
          Color(0xFF4CAF87),
        );
      default:
        return const _CategoryStyle(
          Icons.more_horiz_rounded,
          Color(0xFF7D8A88),
        );
    }
  }
}

class _CategoryStyle {
  const _CategoryStyle(this.icon, this.color);

  final IconData icon;
  final Color color;
}
