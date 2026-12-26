import 'package:flutter/material.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class NotificationsScreen extends StatelessWidget {
  const NotificationsScreen({super.key});

  IconData _iconFor(String type) {
    switch (type) {
      case 'application':
        return Icons.assignment_turned_in_outlined;
      case 'document':
        return Icons.description_outlined;
      case 'admin':
        return Icons.campaign_outlined;
      default:
        return Icons.notifications_active_outlined;
    }
  }

  Color _colorFor(String type) {
    switch (type) {
      case 'application':
        return AppTheme.primaryBlue;
      case 'document':
        return AppTheme.amberWarn;
      case 'admin':
        return const Color(0xFF7C3AED);
      default:
        return AppTheme.accentTeal;
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final items = store.notifications;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Notifications'),
        actions: [
          if (items.any((n) => !n.isRead))
            TextButton(
              onPressed: store.markAllNotificationsRead,
              child: const Text('Read all'),
            ),
          if (items.isNotEmpty)
            IconButton(
              tooltip: 'Clear all',
              onPressed: store.clearNotifications,
              icon: const Icon(Icons.delete_sweep_outlined),
            ),
        ],
      ),
      body: items.isEmpty
          ? const EmptyState(
              icon: Icons.notifications_off_outlined,
              title: 'All caught up',
              subtitle:
                  'Application status changes, expiry reminders, and admin broadcasts appear here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, _) => const SizedBox(height: 10),
              itemBuilder: (context, idx) {
                final n = items[idx];
                final color = _colorFor(n.type);
                return Card(
                  color: n.isRead
                      ? null
                      : color.withValues(alpha: 0.06),
                  child: ListTile(
                    contentPadding: const EdgeInsets.all(14),
                    leading: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.14),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(_iconFor(n.type), color: color),
                    ),
                    title: Row(
                      children: [
                        Expanded(
                          child: Text(
                            n.title,
                            style: TextStyle(
                              fontWeight:
                                  n.isRead ? FontWeight.w600 : FontWeight.w800,
                            ),
                          ),
                        ),
                        if (!n.isRead)
                          Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: color,
                              shape: BoxShape.circle,
                            ),
                          ),
                      ],
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 4),
                        Text(n.body),
                        const SizedBox(height: 6),
                        Text(
                          formatShortDate(n.createdAt),
                          style: Theme.of(context).textTheme.labelSmall,
                        ),
                      ],
                    ),
                    onTap: () => store.markNotificationRead(n.id),
                  ),
                );
              },
            ),
    );
  }
}
