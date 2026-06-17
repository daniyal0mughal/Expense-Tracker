import 'package:cloud_firestore/cloud_firestore.dart';

class IncomeModel {
  const IncomeModel({
    required this.id,
    required this.userId,
    required this.amount,
    required this.source,
    required this.date,
  });

  final String id;
  final String userId;
  final double amount;
  final String source;
  final DateTime date;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'amount': amount,
      'source': source,
      'date': Timestamp.fromDate(date),
    };
  }

  factory IncomeModel.fromMap(Map<String, dynamic> map, {required String id}) {
    final rawAmount = map['amount'];
    final rawDate = map['date'];

    return IncomeModel(
      id: id,
      userId: map['userId'] as String? ?? '',
      amount: rawAmount is num ? rawAmount.toDouble() : 0,
      source: map['source'] as String? ?? '',
      date: switch (rawDate) {
        Timestamp timestamp => timestamp.toDate(),
        DateTime date => date,
        String value =>
          DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0),
        _ => DateTime.fromMillisecondsSinceEpoch(0),
      },
    );
  }
}
