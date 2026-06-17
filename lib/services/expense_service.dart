import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/Models/expense_model.dart';

class ExpenseService {
  ExpenseService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String _collectionName = 'expenses';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _expenses =>
      _firestore.collection(_collectionName);

  Future<void> addExpense({
    required String userId,
    required double amount,
    required String category,
    required String paymentMethod,
    required String description,
    required DateTime date,
  }) async {
    _validateExpense(
      userId: userId,
      amount: amount,
      category: category,
      paymentMethod: paymentMethod,
    );

    final document = _expenses.doc();
    final expense = ExpenseModel(
      id: document.id,
      userId: userId.trim(),
      amount: amount,
      category: category.trim(),
      paymentMethod: paymentMethod.trim(),
      description: description.trim(),
      date: date,
    );

    await document.set(expense.toMap());
  }

  Future<void> updateExpense({
    required String id,
    required String userId,
    required double amount,
    required String category,
    required String paymentMethod,
    required String description,
    required DateTime date,
  }) async {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Expense ID cannot be empty.');
    }

    _validateExpense(
      userId: userId,
      amount: amount,
      category: category,
      paymentMethod: paymentMethod,
    );

    final expense = ExpenseModel(
      id: id.trim(),
      userId: userId.trim(),
      amount: amount,
      category: category.trim(),
      paymentMethod: paymentMethod.trim(),
      description: description.trim(),
      date: date,
    );

    await _expenses.doc(expense.id).update(expense.toMap());
  }

  Future<void> deleteExpense(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Expense ID cannot be empty.');
    }

    await _expenses.doc(id.trim()).delete();
  }

  Stream<List<ExpenseModel>> getExpenses(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'User ID cannot be empty.');
    }

    return _expenses
        .where('userId', isEqualTo: userId.trim())
        .snapshots()
        .map((snapshot) {
          final expenses = snapshot.docs
              .map(
                (document) =>
                    ExpenseModel.fromMap(document.data(), id: document.id),
              )
              .toList();
          expenses.sort((a, b) => b.date.compareTo(a.date));
          return expenses;
        });
  }

  void _validateExpense({
    required String userId,
    required double amount,
    required String category,
    required String paymentMethod,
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
    if (category.trim().isEmpty) {
      throw ArgumentError.value(
        category,
        'category',
        'Category cannot be empty.',
      );
    }
    if (paymentMethod.trim().isEmpty) {
      throw ArgumentError.value(
        paymentMethod,
        'paymentMethod',
        'Payment method cannot be empty.',
      );
    }
  }
}
