import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:expense_tracker/Models/budget_model.dart';

class BudgetService {
  BudgetService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String _collectionName = 'budgets';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _budgets =>
      _firestore.collection(_collectionName);

  Future<void> saveBudget({
    required String userId,
    required double monthlyBudget,
    required double foodBudget,
    required double shoppingBudget,
    required double transportBudget,
    required double billsBudget,
    required DateTime month,
  }) async {
    _validateBudget(
      userId: userId,
      monthlyBudget: monthlyBudget,
      categoryBudgets: [
        foodBudget,
        shoppingBudget,
        transportBudget,
        billsBudget,
      ],
    );

    final normalizedMonth = DateTime(month.year, month.month);
    final documentId = _documentId(userId, normalizedMonth);
    final budget = BudgetModel(
      id: documentId,
      userId: userId.trim(),
      monthlyBudget: monthlyBudget,
      foodBudget: foodBudget,
      shoppingBudget: shoppingBudget,
      transportBudget: transportBudget,
      billsBudget: billsBudget,
      month: normalizedMonth,
    );

    await _budgets.doc(documentId).set(budget.toMap());
  }

  Future<void> updateBudget(BudgetModel budget) async {
    if (budget.id.trim().isEmpty) {
      throw ArgumentError.value(
        budget.id,
        'id',
        'Budget ID cannot be empty.',
      );
    }

    _validateBudget(
      userId: budget.userId,
      monthlyBudget: budget.monthlyBudget,
      categoryBudgets: [
        budget.foodBudget,
        budget.shoppingBudget,
        budget.transportBudget,
        budget.billsBudget,
      ],
    );

    await _budgets.doc(budget.id.trim()).update(budget.toMap());
  }

  Future<void> deleteBudget(String id) async {
    if (id.trim().isEmpty) {
      throw ArgumentError.value(id, 'id', 'Budget ID cannot be empty.');
    }

    await _budgets.doc(id.trim()).delete();
  }

  Stream<BudgetModel?> getBudget(String userId, DateTime month) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'User ID cannot be empty.');
    }

    final documentId = _documentId(userId, month);
    return _budgets.doc(documentId).snapshots().map((snapshot) {
      final data = snapshot.data();
      if (!snapshot.exists || data == null) return null;
      return BudgetModel.fromMap(data, id: snapshot.id);
    });
  }

  Stream<List<BudgetModel>> getBudgets(String userId) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'User ID cannot be empty.');
    }

    return _budgets
        .where('userId', isEqualTo: userId.trim())
        .snapshots()
        .map((snapshot) {
          final budgets = snapshot.docs
              .map(
                (document) =>
                    BudgetModel.fromMap(document.data(), id: document.id),
              )
              .toList();
          budgets.sort((a, b) => b.month.compareTo(a.month));
          return budgets;
        });
  }

  String _documentId(String userId, DateTime month) {
    final normalizedUserId = userId.trim();
    final paddedMonth = month.month.toString().padLeft(2, '0');
    return '${normalizedUserId}_${month.year}_$paddedMonth';
  }

  void _validateBudget({
    required String userId,
    required double monthlyBudget,
    required List<double> categoryBudgets,
  }) {
    if (userId.trim().isEmpty) {
      throw ArgumentError.value(userId, 'userId', 'User ID cannot be empty.');
    }
    if (!monthlyBudget.isFinite || monthlyBudget <= 0) {
      throw ArgumentError.value(
        monthlyBudget,
        'monthlyBudget',
        'Monthly budget must be greater than zero.',
      );
    }
    if (categoryBudgets.any((value) => !value.isFinite || value < 0)) {
      throw ArgumentError(
        'Category budgets must be zero or greater.',
      );
    }
    final allocated = categoryBudgets.fold<double>(
      0,
      (total, value) => total + value,
    );
    if (allocated > monthlyBudget) {
      throw ArgumentError(
        'Category budgets cannot exceed the monthly budget.',
      );
    }
  }
}
