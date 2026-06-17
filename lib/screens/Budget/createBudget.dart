import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'package:expense_tracker/core/theme.dart';
import 'package:expense_tracker/Models/budget_model.dart';
import 'package:expense_tracker/Models/expense_model.dart';
import 'package:expense_tracker/services/budget_service.dart';
import 'package:expense_tracker/services/expense_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class CreateBudgetScreen extends StatefulWidget {
  const CreateBudgetScreen({super.key});

  @override
  State<CreateBudgetScreen> createState() => _CreateBudgetScreenState();
}

class _CreateBudgetScreenState extends State<CreateBudgetScreen> {
  static const Color _backgroundColor = Color(0xFFF4F8F7);
  static const Color _textColor = Color(0xFF1B2B2A);

  final _formKey = GlobalKey<FormState>();
  final _monthlyController = TextEditingController(text: '4000');
  final _foodController = TextEditingController(text: '1200');
  final _shoppingController = TextEditingController(text: '800');
  final _transportController = TextEditingController(text: '600');
  final _billsController = TextEditingController(text: '900');
  final _budgetService = BudgetService();
  final _expenseService = ExpenseService();

  Map<String, double> _spentAmounts = const {};
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    for (final controller in _controllers) {
      controller.addListener(_refreshProgress);
    }
    _loadBudget();
  }

  List<TextEditingController> get _controllers => [
    _monthlyController,
    _foodController,
    _shoppingController,
    _transportController,
    _billsController,
  ];

  @override
  void dispose() {
    for (final controller in _controllers) {
      controller.removeListener(_refreshProgress);
      controller.dispose();
    }
    super.dispose();
  }

  void _refreshProgress() => setState(() {});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: _backgroundColor,
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Create Budget',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          physics: const BouncingScrollPhysics(),
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _buildOverview(),
                const SizedBox(height: 22),
                _buildBudgetForm(),
                const SizedBox(height: 22),
                _buildUsageCard(),
                const SizedBox(height: 24),
                ElevatedButton.icon(
                  onPressed: _isSaving ? null : _saveBudget,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppTheme.primaryColor,
                    foregroundColor: Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  icon: _isSaving
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.check_rounded),
                  label: Text(
                    _isSaving ? 'Saving...' : 'Save Budget',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildOverview() {
    final monthly = _valueOf(_monthlyController);
    final allocated = _categoryTotal;
    final remaining = monthly - allocated;

    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primaryColor, AppTheme.secondaryColor],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Monthly Budget Plan',
            style: TextStyle(
              color: Colors.white,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Set limits and track how much you have used.',
            style: TextStyle(color: Colors.white70, fontSize: 12),
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              Expanded(child: _overviewValue('Allocated', allocated)),
              Container(width: 1, height: 38, color: Colors.white30),
              Expanded(
                child: _overviewValue(
                  'Unallocated',
                  remaining > 0 ? remaining : 0,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _overviewValue(String label, double value) {
    return Column(
      children: [
        Text(
          '\$${value.toStringAsFixed(0)}',
          style: const TextStyle(
            color: Colors.white,
            fontSize: 21,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          label,
          style: const TextStyle(color: Colors.white70, fontSize: 12),
        ),
      ],
    );
  }

  Widget _buildBudgetForm() {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF43625F).withOpacity(0.07),
            blurRadius: 18,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Budget Limits',
            style: TextStyle(
              color: _textColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 18),
          _budgetField(
            label: 'Monthly Budget',
            controller: _monthlyController,
            icon: Icons.account_balance_wallet_outlined,
          ),
          _budgetField(
            label: 'Food Budget',
            controller: _foodController,
            icon: Icons.restaurant_rounded,
          ),
          _budgetField(
            label: 'Shopping Budget',
            controller: _shoppingController,
            icon: Icons.shopping_bag_rounded,
          ),
          _budgetField(
            label: 'Transport Budget',
            controller: _transportController,
            icon: Icons.directions_car_rounded,
          ),
          _budgetField(
            label: 'Bills Budget',
            controller: _billsController,
            icon: Icons.receipt_long_rounded,
            bottomPadding: 0,
          ),
        ],
      ),
    );
  }

  Widget _budgetField({
    required String label,
    required TextEditingController controller,
    required IconData icon,
    double bottomPadding = 18,
  }) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: TextFormField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        inputFormatters: [
          FilteringTextInputFormatter.allow(RegExp(r'^\d*\.?\d{0,2}')),
        ],
        decoration: InputDecoration(
          labelText: label,
          prefixIcon: Icon(icon, color: AppTheme.primaryColor, size: 21),
          prefixText: '\$ ',
          filled: true,
          fillColor: _backgroundColor,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(color: Color(0xFFE5ECEB)),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: const BorderSide(
              color: AppTheme.primaryColor,
              width: 1.5,
            ),
          ),
        ),
        validator: (value) {
          final budget = double.tryParse(value?.trim() ?? '');
          return budget == null || budget <= 0 ? 'Enter a valid budget' : null;
        },
      ),
    );
  }

  Widget _buildUsageCard() {
    final items = [
      _UsageData(
        'Food',
        _spentAmounts['Food'] ?? 0,
        _valueOf(_foodController),
        const Color(0xFFFF8B6A),
      ),
      _UsageData(
        'Shopping',
        _spentAmounts['Shopping'] ?? 0,
        _valueOf(_shoppingController),
        const Color(0xFF6C78E5),
      ),
      _UsageData(
        'Transport',
        _spentAmounts['Transport'] ?? 0,
        _valueOf(_transportController),
        AppTheme.primaryColor,
      ),
      _UsageData(
        'Bills',
        _spentAmounts['Bills'] ?? 0,
        _valueOf(_billsController),
        const Color(0xFFF1B44C),
      ),
    ];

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
            'Budget Usage',
            style: TextStyle(
              color: _textColor,
              fontSize: 17,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 5),
          const Text(
            'Current spending compared with each limit',
            style: TextStyle(color: Color(0xFF879492), fontSize: 12),
          ),
          const SizedBox(height: 20),
          ...items.map(_buildProgressItem),
        ],
      ),
    );
  }

  Widget _buildProgressItem(_UsageData item) {
    final progress = item.budget <= 0
        ? 0.0
        : (item.spent / item.budget).clamp(0.0, 1.0);
    final percentage = item.budget <= 0
        ? 0
        : ((item.spent / item.budget) * 100).round();
    final color = percentage > 100 ? const Color(0xFFFF6B6B) : item.color;

    return Padding(
      padding: const EdgeInsets.only(bottom: 19),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.label,
                  style: const TextStyle(
                    color: _textColor,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                '\$${item.spent.toStringAsFixed(0)} / '
                '\$${item.budget.toStringAsFixed(0)}',
                style: const TextStyle(color: Color(0xFF748280), fontSize: 12),
              ),
              const SizedBox(width: 8),
              Text(
                '$percentage%',
                style: TextStyle(
                  color: color,
                  fontSize: 12,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 9),
          ClipRRect(
            borderRadius: BorderRadius.circular(7),
            child: LinearProgressIndicator(
              value: progress,
              minHeight: 9,
              backgroundColor: color.withOpacity(0.12),
              valueColor: AlwaysStoppedAnimation(color),
            ),
          ),
        ],
      ),
    );
  }

  double _valueOf(TextEditingController controller) {
    return double.tryParse(controller.text.trim()) ?? 0;
  }

  double get _categoryTotal =>
      _valueOf(_foodController) +
      _valueOf(_shoppingController) +
      _valueOf(_transportController) +
      _valueOf(_billsController);

  Future<void> _loadBudget() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    final now = DateTime.now();
    try {
      final results = await Future.wait([
        _budgetService.getBudget(user.uid, now).first,
        _expenseService.getExpenses(user.uid).first,
      ]);
      if (!mounted) return;

      final budget = results[0] as BudgetModel?;
      final expenses = results[1] as List<ExpenseModel>;
      final monthlyExpenses = expenses.where(
        (expense) =>
            expense.date.year == now.year && expense.date.month == now.month,
      );
      final spentAmounts = <String, double>{};
      for (final expense in monthlyExpenses) {
        spentAmounts.update(
          expense.category,
          (value) => value + expense.amount,
          ifAbsent: () => expense.amount,
        );
      }

      if (budget != null) {
        _monthlyController.text = budget.monthlyBudget.toStringAsFixed(2);
        _foodController.text = budget.foodBudget.toStringAsFixed(2);
        _shoppingController.text = budget.shoppingBudget.toStringAsFixed(2);
        _transportController.text = budget.transportBudget.toStringAsFixed(2);
        _billsController.text = budget.billsBudget.toStringAsFixed(2);
      }

      setState(() {
        _spentAmounts = spentAmounts;
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not load budget: $error')),
      );
    }
  }

  Future<void> _saveBudget() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    if (_categoryTotal > _valueOf(_monthlyController)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Category budgets cannot exceed the monthly budget.'),
          backgroundColor: Color(0xFFFF6B6B),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please sign in to save a budget.')),
      );
      return;
    }

    setState(() => _isSaving = true);
    try {
      await _budgetService.saveBudget(
        userId: user.uid,
        monthlyBudget: _valueOf(_monthlyController),
        foodBudget: _valueOf(_foodController),
        shoppingBudget: _valueOf(_shoppingController),
        transportBudget: _valueOf(_transportController),
        billsBudget: _valueOf(_billsController),
        month: DateTime.now(),
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Budget saved successfully.'),
          backgroundColor: AppTheme.primaryColor,
        ),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Firestore error (${error.code}): '
            '${error.message ?? 'Could not save budget.'}',
          ),
        ),
      );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not save budget: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }
}

class _UsageData {
  const _UsageData(this.label, this.spent, this.budget, this.color);

  final String label;
  final double spent;
  final double budget;
  final Color color;
}
