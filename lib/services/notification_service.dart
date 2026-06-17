import 'package:cloud_firestore/cloud_firestore.dart';

class AppNotification {
  const AppNotification({
    required this.id,
    required this.userId,
    required this.title,
    required this.message,
    required this.type,
    required this.createdAt,
    required this.isRead,
  });

  final String id;
  final String userId;
  final String title;
  final String message;
  final String type;
  final DateTime createdAt;
  final bool isRead;

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'title': title,
      'message': message,
      'type': type,
      'createdAt': Timestamp.fromDate(createdAt),
      'isRead': isRead,
    };
  }

  factory AppNotification.fromMap(
    Map<String, dynamic> map, {
    required String id,
  }) {
    final rawDate = map['createdAt'];

    return AppNotification(
      id: id,
      userId: map['userId'] as String? ?? '',
      title: map['title'] as String? ?? '',
      message: map['message'] as String? ?? '',
      type: map['type'] as String? ?? 'general',
      createdAt: switch (rawDate) {
        Timestamp timestamp => timestamp.toDate(),
        DateTime date => date,
        String value =>
          DateTime.tryParse(value) ?? DateTime.fromMillisecondsSinceEpoch(0),
        _ => DateTime.fromMillisecondsSinceEpoch(0),
      },
      isRead: map['isRead'] as bool? ?? false,
    );
  }
}

class NotificationService {
  NotificationService({FirebaseFirestore? firestore})
    : _firestore = firestore ?? FirebaseFirestore.instance;

  static const String _collectionName = 'notifications';

  final FirebaseFirestore _firestore;

  CollectionReference<Map<String, dynamic>> get _notifications =>
      _firestore.collection(_collectionName);

  Future<void> addNotification({
    required String userId,
    required String title,
    required String message,
    String type = 'general',
  }) async {
    _validateText(userId, 'userId', 'User ID');
    _validateText(title, 'title', 'Title');
    _validateText(message, 'message', 'Message');

    final document = _notifications.doc();
    final notification = AppNotification(
      id: document.id,
      userId: userId.trim(),
      title: title.trim(),
      message: message.trim(),
      type: type.trim().isEmpty ? 'general' : type.trim(),
      createdAt: DateTime.now(),
      isRead: false,
    );

    await document.set(notification.toMap());
  }

  Stream<List<AppNotification>> getNotifications(String userId) {
    _validateText(userId, 'userId', 'User ID');

    return _notifications
        .where('userId', isEqualTo: userId.trim())
        .snapshots()
        .map((snapshot) {
          final notifications = snapshot.docs
              .map(
                (document) => AppNotification.fromMap(
                  document.data(),
                  id: document.id,
                ),
              )
              .toList();
          notifications.sort(
            (a, b) => b.createdAt.compareTo(a.createdAt),
          );
          return notifications;
        });
  }

  Stream<int> getUnreadCount(String userId) {
    return getNotifications(userId).map(
      (notifications) =>
          notifications.where((notification) => !notification.isRead).length,
    );
  }

  Future<void> markAsRead(String notificationId) async {
    _validateText(
      notificationId,
      'notificationId',
      'Notification ID',
    );
    await _notifications.doc(notificationId.trim()).update({'isRead': true});
  }

  Future<void> markAllAsRead(String userId) async {
    _validateText(userId, 'userId', 'User ID');

    final snapshot = await _notifications
        .where('userId', isEqualTo: userId.trim())
        .where('isRead', isEqualTo: false)
        .get();

    if (snapshot.docs.isEmpty) return;

    final batch = _firestore.batch();
    for (final document in snapshot.docs) {
      batch.update(document.reference, {'isRead': true});
    }
    await batch.commit();
  }

  Future<void> deleteNotification(String notificationId) async {
    _validateText(
      notificationId,
      'notificationId',
      'Notification ID',
    );
    await _notifications.doc(notificationId.trim()).delete();
  }

  void _validateText(String value, String name, String label) {
    if (value.trim().isEmpty) {
      throw ArgumentError.value(value, name, '$label cannot be empty.');
    }
  }
}
