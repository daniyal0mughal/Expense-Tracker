import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/Models/income_model.dart';

class IncomeService {
  IncomeService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String _collectionName = 'incomes';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _incomes =>
      _firestore.collection(_collectionName);

  Future<void> addIncome({
    required String userId,
    required double amount,
    required String source,
    required DateTime date,
  }) async {
    _validateIncome(userId: userId, amount: amount, source: source);

    final document = _incomes.doc();
    final income = IncomeModel(
      id: document.id,
      userId: userId.trim(),
      amount: amount,
      source: source.trim(),
      date: date,
    );

    await document.set(income.toMap());
  }

  Future<void> updateIncome({
    required String id,
    required String userId,
    required double amount,
    required String source,
    required DateTime date,
  }) async {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Income ID cannot be empty.');
    }

    _validateIncome(userId: userId, amount: amount, source: source);

    final income = IncomeModel(
      id: id.trim(),
      userId: userId.trim(),
      amount: amount,
      source: source.trim(),
      date: date,
    );

    await _incomes.doc(income.id).update(income.toMap());
  }

  Future<void> deleteIncome(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Income ID cannot be empty.');
    }

    await _incomes.doc(id.trim()).delete();
  }

  Stream<List<IncomeModel>> getIncomes(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'User ID cannot be empty.');
    }

    return _incomes.where('userId', isEqualTo: userId.trim()).snapshots().map((
      snapshot,
    ) {
      final incomes = snapshot.docs
          .map(
            (document) => IncomeModel.fromMap(document.data(), id: document.id),
          )
          .toList();
      incomes.sort((a, b) => b.date.compareTo(a.date));
      return incomes;
    });
  }

  void _validateIncome({
    required String userId,
    required double amount,
    required String source,
  }) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'User ID cannot be empty.');
    }
    if (!amount.isFinite || amount <= 0) {
      throw ArgumentError.value(
        amount,
        'amount',
        'Amount must be greater than zero.',
      );
    }
    if (source.trim().isEmpty) {
      throw ArgumentError.value(
        source,
        'source',
        'Income source cannot be empty.',
      );
    }
  }
}
