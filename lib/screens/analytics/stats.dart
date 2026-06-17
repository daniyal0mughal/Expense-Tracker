import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'package:expense_tracker/core/theme.dart';
import 'package:expense_tracker/Models/expense_model.dart';
import 'package:expense_tracker/Models/income_model.dart';
import 'package:expense_tracker/services/expense_service.dart';
import 'package:expense_tracker/services/income_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({super.key});

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  static const _background = Color(0xFFF8FAF9);
  static const _text = Color(0xFF1F2928);

  int _selectedPeriod = 2;
  String _selectedType = 'Expenses';
  final _expenseService = ExpenseService();
  final _incomeService = IncomeService();

  static const _periods = ['Day', 'Week', 'Month', 'Year'];

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: _background,
      appBar: AppBar(
        backgroundColor: _background,
        foregroundColor: _text,
        elevation: 0,
        centerTitle: true,
        title: const Text(
          'Statistics',
          style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
        ),
        actions: [
          IconButton(
            onPressed: () {},
            icon: const Icon(Icons.ios_share_outlined),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: user == null
          ? const Center(child: Text('Please sign in to view statistics.'))
          : StreamBuilder<List<IncomeModel>>(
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
                        child: CircularProgressIndicator(
                          color: AppTheme.primaryColor,
                        ),
                      );
                    }
                    if (incomeSnapshot.hasError || expenseSnapshot.hasError) {
                      return const Center(
                        child: Text('Could not load statistics.'),
                      );
                    }

                    final incomes = incomeSnapshot.data ?? const [];
                    final expenses = expenseSnapshot.data ?? const [];
                    final range = _selectedRange();
                    final filteredIncomes = incomes
                        .where((item) => _inRange(item.date, range))
                        .toList();
                    final filteredExpenses = expenses
                        .where((item) => _inRange(item.date, range))
                        .toList();

                    return ListView(
                      physics: const BouncingScrollPhysics(),
                      padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                      children: [
                        _buildPeriodSelector(),
                        const SizedBox(height: 22),
                        _buildSummaryCards(filteredIncomes, filteredExpenses),
                        const SizedBox(height: 22),
                        _buildLineChart(incomes, expenses, range),
                        const SizedBox(height: 18),
                        _buildPieChart(filteredExpenses),
                      ],
                    );
                  },
                );
              },
            ),
    );
  }

  Widget _buildPeriodSelector() {
    return Row(
      children: List.generate(_periods.length, (index) {
        final selected = index == _selectedPeriod;
        return Expanded(
          child: Padding(
            padding: EdgeInsets.only(
              right: index == _periods.length - 1 ? 0 : 8,
            ),
            child: InkWell(
              onTap: () => setState(() => _selectedPeriod = index),
              borderRadius: BorderRadius.circular(10),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 200),
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selected ? AppTheme.primaryColor : Colors.transparent,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  _periods[index],
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: selected ? Colors.white : const Color(0xFF7C8785),
                    fontSize: 12,
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                  ),
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildSummaryCards(
    List<IncomeModel> incomes,
    List<ExpenseModel> expenses,
  ) {
    final income = incomes.fold<double>(0, (sum, item) => sum + item.amount);
    final expense = expenses.fold<double>(0, (sum, item) => sum + item.amount);
    final items = [
      _SummaryData(
        'Income',
        _currency(income),
        Icons.arrow_downward_rounded,
        AppTheme.primaryColor,
      ),
      _SummaryData(
        'Expenses',
        _currency(expense),
        Icons.arrow_upward_rounded,
        Color(0xFFFF6B6B),
      ),
      _SummaryData(
        'Savings',
        _currency(income - expense),
        Icons.savings_outlined,
        Color(0xFF6C78E5),
      ),
    ];

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - 20) / 3;
        return Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: List.generate(items.length, (index) {
            final item = items[index];
            return Padding(
              padding: EdgeInsets.only(
                right: index == items.length - 1 ? 0 : 10,
              ),
              child: SizedBox(
                width: width,
                child: Container(
                  padding: const EdgeInsets.all(13),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: const Color(0xFFE8EEED)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(item.icon, color: item.color, size: 21),
                      const SizedBox(height: 10),
                      Text(
                        item.label,
                        style: const TextStyle(
                          color: Color(0xFF84908E),
                          fontSize: 10,
                        ),
                      ),
                      const SizedBox(height: 4),
                      FittedBox(
                        child: Text(
                          item.amount,
                          style: const TextStyle(
                            color: _text,
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          }),
        );
      },
    );
  }

  Widget _buildLineChart(
    List<IncomeModel> incomes,
    List<ExpenseModel> expenses,
    _DateRange range,
  ) {
    final activity = _buildActivity(
      _selectedType == 'Income' ? incomes : expenses,
      range,
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EEED)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Monthly Activity',
                      style: TextStyle(
                        color: _text,
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      _rangeLabel(range),
                      style: const TextStyle(
                        color: Color(0xFF8A9593),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              DropdownButtonHideUnderline(
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  decoration: BoxDecoration(
                    border: Border.all(color: const Color(0xFFCAD3D1)),
                    borderRadius: BorderRadius.circular(9),
                  ),
                  child: DropdownButton<String>(
                    value: _selectedType,
                    isDense: true,
                    style: const TextStyle(color: _text, fontSize: 12),
                    items: const [
                      DropdownMenuItem(
                        value: 'Expenses',
                        child: Text('Expenses'),
                      ),
                      DropdownMenuItem(value: 'Income', child: Text('Income')),
                    ],
                    onChanged: (value) {
                      if (value != null) {
                        setState(() => _selectedType = value);
                      }
                    },
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            height: 210,
            width: double.infinity,
            child: CustomPaint(
              painter: _StatisticsLinePainter(
                showIncome: _selectedType == 'Income',
                values: activity.values,
              ),
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: activity.labels
                .map((label) => Text(label, style: _axisStyle))
                .toList(),
          ),
        ],
      ),
    );
  }

  Widget _buildPieChart(List<ExpenseModel> expenses) {
    final totals = <String, double>{};
    for (final expense in expenses) {
      totals.update(
        expense.category,
        (value) => value + expense.amount,
        ifAbsent: () => expense.amount,
      );
    }
    final total = totals.values.fold<double>(0, (sum, value) => sum + value);
    final entries = totals.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    final categories = entries.take(5).map((entry) {
      final fraction = total == 0 ? 0.0 : entry.value / total;
      return _CategoryData(
        entry.key,
        '${(fraction * 100).round()}%',
        _categoryColor(entry.key),
        fraction,
      );
    }).toList();

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: const Color(0xFFE8EEED)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Expense Categories',
            style: TextStyle(
              color: _text,
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'Your spending distribution',
            style: TextStyle(color: Color(0xFF8A9593), fontSize: 11),
          ),
          const SizedBox(height: 20),
          if (categories.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: Text('No expense data for this period.')),
            )
          else
            Row(
              children: [
                SizedBox(
                  width: 135,
                  height: 135,
                  child: CustomPaint(
                    painter: _StatisticsPiePainter(categories: categories),
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    children: categories.map((category) {
                      return Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Row(
                          children: [
                            CircleAvatar(
                              radius: 5,
                              backgroundColor: category.color,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                category.label,
                                style: const TextStyle(
                                  color: _text,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                            Text(
                              category.value,
                              style: const TextStyle(
                                color: _text,
                                fontSize: 12,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      );
                    }).toList(),
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  _DateRange _selectedRange() {
    final now = DateTime.now();
    final end = DateTime(now.year, now.month, now.day, 23, 59, 59, 999);
    final start = switch (_selectedPeriod) {
      0 => DateTime(now.year, now.month, now.day),
      1 => DateTime(
        now.year,
        now.month,
        now.day,
      ).subtract(Duration(days: now.weekday - 1)),
      2 => DateTime(now.year, now.month),
      _ => DateTime(now.year),
    };
    return _DateRange(start, end);
  }

  bool _inRange(DateTime date, _DateRange range) {
    return !date.isBefore(range.start) && !date.isAfter(range.end);
  }

  _ActivityData _buildActivity(List<dynamic> records, _DateRange range) {
    final bucketCount = switch (_selectedPeriod) {
      0 => 6,
      1 => 7,
      2 => 5,
      _ => 12,
    };
    final totals = List<double>.filled(bucketCount, 0);

    for (final record in records) {
      final date = record.date as DateTime;
      if (!_inRange(date, range)) continue;
      final index = switch (_selectedPeriod) {
        0 => math.min(5, date.hour ~/ 4),
        1 => date.weekday - 1,
        2 => math.min(4, (date.day - 1) ~/ 7),
        _ => date.month - 1,
      };
      totals[index] += record.amount as double;
    }

    final labels = List.generate(bucketCount, (index) {
      return switch (_selectedPeriod) {
        0 => '${(index * 4).toString().padLeft(2, '0')}:00',
        1 => const ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'][index],
        2 => index == 4 ? '29+' : '${index * 7 + 1}-${index * 7 + 7}',
        _ => const [
          'Jan',
          'Feb',
          'Mar',
          'Apr',
          'May',
          'Jun',
          'Jul',
          'Aug',
          'Sep',
          'Oct',
          'Nov',
          'Dec',
        ][index],
      };
    });
    return _ActivityData(totals, labels);
  }

  String _rangeLabel(_DateRange range) {
    return '${_shortDate(range.start)} - ${_shortDate(range.end)}';
  }

  String _shortDate(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  String _currency(double value) {
    final sign = value < 0 ? '-' : '';
    return '$sign\$${value.abs().toStringAsFixed(2)}';
  }

  Color _categoryColor(String category) {
    return switch (category) {
      'Food' => const Color(0xFFFF8B6A),
      'Shopping' => const Color(0xFF6C78E5),
      'Bills' => const Color(0xFFF1B44C),
      'Transport' => AppTheme.primaryColor,
      'Entertainment' => const Color(0xFFE26DA5),
      'Health' => const Color(0xFF4CAF87),
      _ => const Color(0xFF7D8A88),
    };
  }
}

const _axisStyle = TextStyle(color: Color(0xFF8A9593), fontSize: 10);

class _StatisticsLinePainter extends CustomPainter {
  const _StatisticsLinePainter({
    required this.showIncome,
    required this.values,
  });

  final bool showIncome;
  final List<double> values;

  @override
  void paint(Canvas canvas, Size size) {
    final maximum = values.fold<double>(
      0,
      (current, value) => value > current ? value : current,
    );
    final points = values
        .map((value) => maximum == 0 ? 0.9 : 0.9 - (value / maximum * 0.75))
        .toList();
    final color = showIncome ? const Color(0xFF6C78E5) : AppTheme.primaryColor;
    final path = Path();

    for (var i = 0; i < points.length; i++) {
      final point = Offset(
        size.width * i / (points.length - 1),
        size.height * points[i],
      );
      i == 0
          ? path.moveTo(point.dx, point.dy)
          : path.lineTo(point.dx, point.dy);
    }

    final fillPath = Path.from(path)
      ..lineTo(size.width, size.height)
      ..lineTo(0, size.height)
      ..close();
    canvas.drawPath(
      fillPath,
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [color.withValues(alpha: 0.18), Colors.transparent],
        ).createShader(Offset.zero & size),
    );
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );

    final highlightIndex = points.length - 1;
    final highlight = Offset(size.width, size.height * points[highlightIndex]);
    canvas.drawLine(
      highlight,
      Offset(highlight.dx, size.height),
      Paint()
        ..color = const Color(0xFF7E8987)
        ..strokeWidth = 1
        ..style = PaintingStyle.stroke,
    );
    canvas.drawCircle(
      highlight,
      9,
      Paint()..color = color.withValues(alpha: 0.18),
    );
    canvas.drawCircle(highlight, 5, Paint()..color = color);
  }

  @override
  bool shouldRepaint(covariant _StatisticsLinePainter oldDelegate) =>
      oldDelegate.showIncome != showIncome ||
      !_sameValues(oldDelegate.values, values);

  bool _sameValues(List<double> first, List<double> second) {
    if (first.length != second.length) return false;
    for (var index = 0; index < first.length; index++) {
      if (first[index] != second[index]) return false;
    }
    return true;
  }
}

class _StatisticsPiePainter extends CustomPainter {
  const _StatisticsPiePainter({required this.categories});

  final List<_CategoryData> categories;

  @override
  void paint(Canvas canvas, Size size) {
    var start = -math.pi / 2;
    for (final category in categories) {
      final sweep = math.pi * 2 * category.fraction;
      canvas.drawArc(
        (Offset.zero & size).deflate(10),
        start,
        sweep - 0.035,
        false,
        Paint()
          ..color = category.color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 23
          ..strokeCap = StrokeCap.round,
      );
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(covariant _StatisticsPiePainter oldDelegate) =>
      oldDelegate.categories != categories;
}

class _SummaryData {
  const _SummaryData(this.label, this.amount, this.icon, this.color);

  final String label;
  final String amount;
  final IconData icon;
  final Color color;
}

class _CategoryData {
  const _CategoryData(this.label, this.value, this.color, this.fraction);

  final String label;
  final String value;
  final Color color;
  final double fraction;
}

class _DateRange {
  const _DateRange(this.start, this.end);

  final DateTime start;
  final DateTime end;
}

class _ActivityData {
  const _ActivityData(this.values, this.labels);

  final List<double> values;
  final List<String> labels;
}
