import 'package:flutter/material.dart';
import 'package:expense_tracker/core/theme.dart';
import 'package:expense_tracker/services/notification_service.dart';
import 'package:firebase_auth/firebase_auth.dart';

class NotificationScreen extends StatefulWidget {
  const NotificationScreen({super.key});

  @override
  State<NotificationScreen> createState() => _NotificationScreenState();
}

class _NotificationScreenState extends State<NotificationScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeAnimation;
  late final Animation<Offset> _slideAnimation;
  final _notificationService = NotificationService();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 420),
    );
    _fadeAnimation = CurvedAnimation(
      parent: _controller,
      curve: Curves.easeOut,
    );
    _slideAnimation = Tween<Offset>(
      begin: const Offset(0, 0.08),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOutCubic));

    _controller.forward();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: AppTheme.primaryColor.withOpacity(0.08),
      appBar: AppBar(
        backgroundColor: AppTheme.primaryColor,
        elevation: 0,
        title: const Text('Notifications'),
        centerTitle: true,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: SlideTransition(
          position: _slideAnimation,
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Recent alerts',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                ),
                const SizedBox(height: 18),
                Expanded(
                  child: user == null
                      ? _buildMessageState(
                          'Please sign in to view notifications.',
                        )
                      : StreamBuilder<List<AppNotification>>(
                          stream: _notificationService.getNotifications(
                            user.uid,
                          ),
                          builder: (context, snapshot) {
                            if (snapshot.connectionState ==
                                    ConnectionState.waiting &&
                                !snapshot.hasData) {
                              return const Center(
                                child: CircularProgressIndicator(
                                  color: AppTheme.primaryColor,
                                ),
                              );
                            }
                            if (snapshot.hasError) {
                              return _buildMessageState(
                                'Could not load notifications.',
                              );
                            }

                            final notifications = snapshot.data ?? const [];
                            if (notifications.isEmpty) {
                              return _buildMessageState(
                                'You have no notifications yet.',
                              );
                            }

                            _markVisibleNotificationsAsRead(notifications);
                            return ListView.separated(
                              physics: const BouncingScrollPhysics(),
                              itemCount: notifications.length,
                              separatorBuilder: (_, _) =>
                                  const SizedBox(height: 14),
                              itemBuilder: (context, index) {
                                final notification = notifications[index];
                                return _buildDismissibleCard(
                                  notification,
                                  index,
                                );
                              },
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildDismissibleCard(AppNotification item, int index) {
    final style = _styleFor(item.type);
    return Dismissible(
      key: ValueKey(item.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 24),
        decoration: BoxDecoration(
          color: const Color(0xFFFF6B6B),
          borderRadius: BorderRadius.circular(22),
        ),
        child: const Icon(Icons.delete_outline_rounded, color: Colors.white),
      ),
      onDismissed: (_) => _deleteNotification(item),
      child: _buildNotificationCard(item, style, index),
    );
  }

  Widget _buildNotificationCard(
    AppNotification item,
    _NotificationStyle style,
    int index,
  ) {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 380),
      curve: Curves.easeOut,

      builder: (context, value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 16 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(22),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              width: 48,
              height: 48,
              decoration: BoxDecoration(
                color: style.color.withOpacity(0.14),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Icon(style.icon, color: style.color, size: 26),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    item.message,
                    style: TextStyle(fontSize: 13, color: Colors.grey[700]),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            if (!item.isRead)
              const CircleAvatar(
                radius: 4,
                backgroundColor: AppTheme.primaryColor,
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageState(String message) {
    return Center(
      child: Text(
        message,
        textAlign: TextAlign.center,
        style: const TextStyle(color: Color(0xFF748280), fontSize: 14),
      ),
    );
  }

  void _markVisibleNotificationsAsRead(
    List<AppNotification> notifications,
  ) {
    final unread = notifications.where((item) => !item.isRead).toList();
    if (unread.isEmpty) return;

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      for (final notification in unread) {
        try {
          await _notificationService.markAsRead(notification.id);
        } catch (_) {
          // A later stream update or screen visit can retry the read state.
        }
      }
    });
  }

  Future<void> _deleteNotification(AppNotification notification) async {
    try {
      await _notificationService.deleteNotification(notification.id);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(content: Text('Notification removed.')),
        );
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('Could not remove notification: $error')),
        );
    }
  }

  _NotificationStyle _styleFor(String type) {
    return switch (type.toLowerCase()) {
      'budget' => const _NotificationStyle(
        Icons.bar_chart_rounded,
        Color(0xFF5CAAA5),
      ),
      'expense' => const _NotificationStyle(
        Icons.shopping_bag_rounded,
        Color(0xFFFF6B6B),
      ),
      'income' => const _NotificationStyle(
        Icons.attach_money_rounded,
        Color(0xFF6C78E5),
      ),
      _ => const _NotificationStyle(
        Icons.notifications_none_rounded,
        AppTheme.primaryColor,
      ),
    };
  }
}

class _NotificationStyle {
  final IconData icon;
  final Color color;

  const _NotificationStyle(this.icon, this.color);
}
