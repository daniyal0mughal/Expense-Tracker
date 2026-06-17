import 'package:cloud_firestore/cloud_firestore.dart';

class BudgetModel {
  const BudgetModel({
    required this.id,
    required this.userId,
    required this.monthlyBudget,
    required this.foodBudget,
    required this.shoppingBudget,
    required this.transportBudget,
    required this.billsBudget,
    required this.month,
  });

  final String id;
  final String userId;
  final double monthlyBudget;
  final double foodBudget;
  final double shoppingBudget;
  final double transportBudget;
  final double billsBudget;
  final DateTime month;

  double get allocatedBudget =>
      foodBudget + shoppingBudget + transportBudget + billsBudget;

  double get unallocatedBudget => monthlyBudget - allocatedBudget;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'monthlyBudget': monthlyBudget,
      'foodBudget': foodBudget,
      'shoppingBudget': shoppingBudget,
      'transportBudget': transportBudget,
      'billsBudget': billsBudget,
      'month': Timestamp.fromDate(DateTime(month.year, month.month)),
    };
  }

  factory BudgetModel.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final rawMonth = map['month'];

    return BudgetModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      monthlyBudget: _toDouble(map['monthlyBudget']),
      foodBudget: _toDouble(map['foodBudget']),
      shoppingBudget: _toDouble(map['shoppingBudget']),
      transportBudget: _toDouble(map['transportBudget']),
      billsBudget: _toDouble(map['billsBudget']),
      month: switch (rawMonth) {
        Timestamp timestamp => timestamp.toDate(),
        DateTime date => date,
        String value =>
          DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0),
        _ => DateTime.fromMillisecondsSinceEpoch(0),
      },
    );
  }

  static double _toDouble(Object? value) {
    return value is num ? value.toDouble() : 0;
  }
}
