import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:lucide_icons_flutter/lucide_icons.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/constants/app_constants.dart';
import '../../../../core/widgets/empty_state.dart';
import '../../../../services/firestore/data_providers.dart';
import '../../../../features/auth/providers/auth_provider.dart';
import '../domain/app_notification.dart';

class NotificationsScreen extends ConsumerWidget {
  const NotificationsScreen({super.key});

  IconData _iconForType(String type) {
    switch (type) {
      case 'booking':
        return LucideIcons.calendarCheck;
      case 'status':
        return LucideIcons.info;
      case 'payment':
        return LucideIcons.dollarSign;
      case 'alert':
        return LucideIcons.alertTriangle;
      case 'review':
        return LucideIcons.star;
      default:
        return LucideIcons.bell;
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final notificationsAsync = ref.watch(userNotificationsProvider);
    final user = ref.watch(authProvider).user;

    return notificationsAsync.when(
      data: (notifications) {
        final sorted = List<AppNotification>.from(notifications)
          ..sort((a, b) => b.createdAt.compareTo(a.createdAt));

        final hasUnread = sorted.any((n) => !n.read);

        return Scaffold(
          appBar: AppBar(
            title: const Text('Notifications'),
            actions: [
              if (hasUnread)
                TextButton(
                  onPressed: () async {
                    if (user == null) return;
                    final svc = ref.read(dataServiceProvider);
                    for (final n in sorted.where((n) => !n.read)) {
                      await svc.markNotificationRead(user.id, n.id);
                    }
                    ref.invalidate(userNotificationsProvider);
                  },
                  child: const Text(
                    'Mark all as read',
                    style: TextStyle(color: AppColors.accent, fontSize: 13),
                  ),
                ),
            ],
          ),
          body: sorted.isEmpty
              ? const EmptyState(
                  icon: LucideIcons.bell,
                  title: 'No Notifications Yet',
                  description: 'You\'ll see notifications about bookings and updates here.',
                )
              : ListView.separated(
                  padding: const EdgeInsets.all(AppConstants.spacingLg),
                  itemCount: sorted.length,
                  separatorBuilder: (_, __) => const SizedBox(height: AppConstants.spacingSm),
                  itemBuilder: (context, index) {
                    final notif = sorted[index];
                    final type = notif.type;
                    final title = notif.title;
                    final body = notif.body;
                    final read = notif.read;
                    final createdAt = notif.createdAt;
                    final data = notif.data;

                    return GestureDetector(
                      onTap: () async {
                        if (!read && user != null) {
                          final svc = ref.read(dataServiceProvider);
                          await svc.markNotificationRead(user.id, notif.id);
                          ref.invalidate(userNotificationsProvider);
                        }
                        if (data != null && data['bookingId'] != null) {
                          context.push('/customer/booking/${data['bookingId']}');
                        }
                      },
                      child: Container(
                        padding: const EdgeInsets.all(AppConstants.spacingMd),
                        decoration: BoxDecoration(
                          color: read ? AppColors.bgSecondary : AppColors.bgTertiary,
                          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
                          border: Border.all(
                            color: read ? AppColors.border : AppColors.accent.withValues(alpha: 0.3),
                          ),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(
                                color: read
                                    ? AppColors.bgTertiary
                                    : AppColors.accent.withValues(alpha: 0.15),
                                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
                              ),
                              child: Icon(
                                _iconForType(type),
                                size: 20,
                                color: read ? AppColors.textMuted : AppColors.accent,
                              ),
                            ),
                            const SizedBox(width: AppConstants.spacingMd),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          title,
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: read ? FontWeight.w400 : FontWeight.w600,
                                            color: read ? AppColors.textSecondary : AppColors.textPrimary,
                                          ),
                                        ),
                                      ),
                                      if (!read)
                                        Container(
                                          width: 8,
                                          height: 8,
                                          decoration: const BoxDecoration(
                                            shape: BoxShape.circle,
                                            color: AppColors.accent,
                                          ),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: AppConstants.spacingXs),
                                  Text(
                                    body,
                                    style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  const SizedBox(height: AppConstants.spacingXs),
                                  Text(
                                    _timeAgo(createdAt),
                                    style: const TextStyle(fontSize: 11, color: AppColors.textMuted),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
        );
      },
      loading: () => Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: const Center(child: CircularProgressIndicator()),
      ),
      error: (e, _) => Scaffold(
        appBar: AppBar(title: const Text('Notifications')),
        body: Center(child: Text('Failed to load notifications: $e')),
      ),
    );
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    if (diff.inDays < 7) return '${diff.inDays}d ago';
    return '${dt.day}/${dt.month}/${dt.year}';
  }
}
