import 'package:cloud_firestore/cloud_firestore.dart';

class ExpenseModel {
  final String id;
  final String userId;
  final double amount;
  final String category;
  final String paymentMethod;
  final String description;
  final DateTime date;

  ExpenseModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.category,
    required this.paymentMethod,
    required this.description,
    required this.date,
  });

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'amount': amount,
      'category': category,
      'paymentMethod': paymentMethod,
      'description': description,
      'date': Timestamp.fromDate(date),
    };
  }

  factory ExpenseModel.fromMap(Map<String, dynamic> map, {required String id}) {
    final rawAmount = map['amount'];
    final rawDate = map['date'];

    return ExpenseModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      amount: rawAmount is num ? rawAmount.toDouble() : 0,
      category: map['category'] as String? ?? '',
      paymentMethod: map['paymentMethod'] as String? ?? '',
      description: map['description'] as String? ?? '',
      date: switch (rawDate) {
        Timestamp timestamp => timestamp.toDate(),
        DateTime date => date,
        String value => DateTime.tryParse(value) ??
            DateTime.fromMillisecondsSinceEpoch(0),
        _ => DateTime.fromMillisecondsSinceEpoch(0),
      },
    );
  }
}
