import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class AdminDashboardScreen extends StatelessWidget {
  const AdminDashboardScreen({super.key});

  Future<void> _broadcastDialog(BuildContext context, VaultaStore store) async {
    final titleCtrl = TextEditingController();
    final bodyCtrl = TextEditingController();
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Broadcast Announcement'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: 'Title'),
            ),
            const SizedBox(height: 10),
            TextField(
              controller: bodyCtrl,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Message'),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(
              ctx,
              titleCtrl.text.trim().isNotEmpty &&
                  bodyCtrl.text.trim().isNotEmpty,
            ),
            child: const Text('Send'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await store.broadcastAnnouncement(
        title: titleCtrl.text.trim(),
        body: bodyCtrl.text.trim(),
      );
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Announcement pushed to Notifications')),
        );
      }
    }
    titleCtrl.dispose();
    bodyCtrl.dispose();
  }

  Future<void> _replyTicket(
    BuildContext context,
    VaultaStore store,
    SupportTicket ticket,
  ) async {
    final replyCtrl = TextEditingController(text: ticket.adminReply ?? '');
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Reply & Resolve Ticket'),
        content: TextField(
          controller: replyCtrl,
          maxLines: 3,
          decoration: const InputDecoration(labelText: 'Admin reply'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(ctx, true),
            child: const Text('Mark Resolved'),
          ),
        ],
      ),
    );
    if (ok == true) {
      await store.resolveSupportTicket(
        ticketId: ticket.id,
        status: 'Resolved',
        adminReply: replyCtrl.text.trim(),
      );
    }
    replyCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final openTickets =
        store.tickets.where((t) => t.status != 'Resolved').length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Admin Dashboard'),
        actions: [
          IconButton(
            tooltip: 'Broadcast Announcement',
            onPressed: () => _broadcastDialog(context, store),
            icon: const Icon(Icons.campaign_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _broadcastDialog(context, store),
        icon: const Icon(Icons.campaign_outlined),
        label: const Text('Broadcast'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          if (!(store.currentUser?.isAdmin ?? false))
            Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Card(
                color: AppTheme.amberWarn.withValues(alpha: 0.1),
                child: const ListTile(
                  leading: Icon(Icons.info_outline, color: AppTheme.amberWarn),
                  title: Text('Previewing Admin Console'),
                  subtitle: Text(
                    'Sign in as admin@vaulta.local / admin123 for full admin badge.',
                  ),
                ),
              ),
            ),
          GridView.count(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            childAspectRatio: 1.4,
            children: [
              StatCard(
                label: 'Registered Users',
                value: '${store.users.length}',
                icon: Icons.people_outline,
                color: AppTheme.primaryBlue,
              ),
              StatCard(
                label: 'Stored Documents',
                value: '${store.documents.length}',
                icon: Icons.folder_copy_outlined,
                color: AppTheme.accentTeal,
              ),
              StatCard(
                label: 'Applications',
                value: '${store.applications.length}',
                icon: Icons.assignment_outlined,
                color: const Color(0xFF7C3AED),
              ),
              StatCard(
                label: 'Open Tickets',
                value: '$openTickets',
                icon: Icons.support_agent_outlined,
                color: AppTheme.amberWarn,
              ),
            ],
          ),
          const SizedBox(height: 20),
          const SectionHeader(title: 'Manage Applications'),
          const SizedBox(height: 8),
          ...store.applications.map(
            (a) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  title: Text(
                    a.serviceTitle,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${a.applicantName} • ${a.referenceNumber}'),
                  trailing: DropdownButton<ApplicationStatus>(
                    value: a.status,
                    underline: const SizedBox.shrink(),
                    items: ApplicationStatus.values
                        .map(
                          (s) => DropdownMenuItem(
                            value: s,
                            child: Text(s.label),
                          ),
                        )
                        .toList(),
                    onChanged: (next) {
                      if (next != null) {
                        store.updateApplicationStatus(
                          applicationId: a.id,
                          newStatus: next,
                        );
                      }
                    },
                  ),
                ),
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Support Queue'),
          const SizedBox(height: 8),
          ...store.tickets.map(
            (t) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  title: Text(
                    t.subject,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text('${t.submittedBy} • ${t.status}'),
                  trailing: TextButton(
                    onPressed: () => _replyTicket(context, store, t),
                    child: Text(t.status == 'Resolved' ? 'Edit' : 'Resolve'),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
