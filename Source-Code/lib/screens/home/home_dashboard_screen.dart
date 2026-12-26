import 'package:flutter/material.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../checklist/checklist_screen.dart';
import '../notifications/notifications_screen.dart';
import '../search/smart_search_screen.dart';
import '../services/eligibility_checker_screen.dart';
import '../services/progress_tracker_screen.dart';
import '../services/scheme_detail_screen.dart';
import '../support/whatsapp_group_screen.dart';
import '../vault/document_upload_screen.dart';

class HomeDashboardScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const HomeDashboardScreen({super.key, required this.onNavigateTab});

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final user = store.currentUser;
    final scheme = Theme.of(context).colorScheme;
    final firstName = (user?.name ?? 'Citizen').split(' ').first;
    final featuredSchemes = store.services.where((s) => s.isScheme).take(3).toList();
    final pendingItems = store.checklist.where((c) => !c.isDone).take(3).toList();

    return Scaffold(
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppTheme.primaryNavy,
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.shield_rounded,
                color: Colors.white,
                size: 18,
              ),
            ),
            const SizedBox(width: 10),
            const Text('Vaulta'),
          ],
        ),
        actions: [
          IconButton(
            tooltip: 'Smart Search',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SmartSearchScreen()),
            ),
            icon: const Icon(Icons.search),
          ),
          NotificationBellButton(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const NotificationsScreen()),
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: () async => Future<void>.delayed(const Duration(milliseconds: 250)),
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 28),
          children: [
            // Hero welcome banner
            Container(
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppTheme.primaryNavy, Color(0xFF0F766E)],
                ),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Hello, $firstName 👋',
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Your documents, schemes & progress — all offline-ready.',
                              style: TextStyle(
                                color: Colors.white.withValues(alpha: 0.88),
                                fontSize: 13.5,
                              ),
                            ),
                          ],
                        ),
                      ),
                      if (user?.isAdmin ?? false)
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 10,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: const Text(
                            'ADMIN',
                            style: TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.w800,
                              fontSize: 11,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const SmartSearchScreen(),
                      ),
                    ),
                    borderRadius: BorderRadius.circular(12),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 12,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Row(
                        children: [
                          Icon(Icons.search, color: Color(0xFF475569), size: 20),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Search schemes, documents, FAQs, guides...',
                              style: TextStyle(
                                color: Color(0xFF64748B),
                                fontSize: 13.5,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 18),
            // Key stats grid
            GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 1.38,
              children: [
                StatCard(
                  label: 'Stored Documents',
                  value: '${store.documents.length}',
                  icon: Icons.folder_copy_outlined,
                  color: AppTheme.primaryBlue,
                  onTap: () => onNavigateTab(2),
                ),
                StatCard(
                  label: 'Active Applications',
                  value: '${store.activeApplicationCount}',
                  icon: Icons.track_changes_outlined,
                  color: AppTheme.amberWarn,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProgressTrackerScreen(),
                    ),
                  ),
                ),
                StatCard(
                  label: 'Pending Checklist',
                  value: '${store.pendingChecklistCount}',
                  icon: Icons.checklist_outlined,
                  color: AppTheme.accentTeal,
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ChecklistScreen(),
                    ),
                  ),
                ),
                StatCard(
                  label: 'Expiring Soon',
                  value: '${store.expiringSoonCount}',
                  icon: Icons.event_busy_outlined,
                  color: AppTheme.dangerRed,
                  onTap: () => onNavigateTab(2),
                ),
              ],
            ),
            const SizedBox(height: 20),
            const SectionHeader(title: 'Quick Actions'),
            const SizedBox(height: 10),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _QuickActionTile(
                    icon: Icons.upload_file_outlined,
                    label: 'Upload Doc',
                    color: AppTheme.primaryBlue,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const DocumentUploadScreen(),
                      ),
                    ),
                  ),
                  _QuickActionTile(
                    icon: Icons.fact_check_outlined,
                    label: 'Eligibility',
                    color: AppTheme.successGreen,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const EligibilityCheckerScreen(),
                      ),
                    ),
                  ),
                  _QuickActionTile(
                    icon: Icons.timeline_outlined,
                    label: 'Track Apps',
                    color: AppTheme.amberWarn,
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ProgressTrackerScreen(),
                      ),
                    ),
                  ),
                  _QuickActionTile(
                    icon: Icons.checklist_rtl_outlined,
                    label: 'Checklist',
                    color: const Color(0xFF7C3AED),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const ChecklistScreen(),
                      ),
                    ),
                  ),
                  _QuickActionTile(
                    icon: Icons.groups_outlined,
                    label: 'Mentors',
                    color: const Color(0xFF16A34A),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const WhatsappGroupScreen(),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            SectionHeader(
              title: 'Featured Government Schemes',
              actionLabel: 'View all',
              onAction: () => onNavigateTab(1),
            ),
            const SizedBox(height: 10),
            ...featuredSchemes.map(
              (s) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: ListTile(
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    leading: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        color: s.accent.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(s.icon, color: s.accent),
                    ),
                    title: Text(
                      s.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(
                      s.benefits,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                    trailing: const Icon(Icons.chevron_right),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SchemeDetailScreen(service: s),
                      ),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 12),
            SectionHeader(
              title: 'Personal Checklist',
              actionLabel: 'Open',
              onAction: () => Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ChecklistScreen()),
              ),
            ),
            const SizedBox(height: 8),
            Card(
              child: pendingItems.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(16),
                      child: Row(
                        children: [
                          Icon(Icons.check_circle, color: AppTheme.successGreen),
                          SizedBox(width: 10),
                          Text('All checklist items completed!'),
                        ],
                      ),
                    )
                  : Column(
                      children: pendingItems
                          .map(
                            (item) => CheckboxListTile(
                              value: item.isDone,
                              onChanged: (_) =>
                                  store.toggleChecklistItem(item.id),
                              title: Text(
                                item.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                '${item.category} • ${item.priority} priority',
                              ),
                              controlAffinity: ListTileControlAffinity.leading,
                            ),
                          )
                          .toList(),
                    ),
            ),
            const SizedBox(height: 18),
            // Mentor WhatsApp Group banner (#24)
            Card(
              color: const Color(0xFF16A34A).withValues(alpha: 0.08),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(
                  color: const Color(0xFF16A34A).withValues(alpha: 0.25),
                ),
              ),
              child: ListTile(
                contentPadding: const EdgeInsets.all(14),
                leading: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: const Color(0xFF16A34A),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(Icons.forum_outlined, color: Colors.white),
                ),
                title: const Text(
                  'Join Mentor WhatsApp Group',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
                subtitle: Text(
                  'Get guided help with scheme forms, checklists & approvals.',
                  style: TextStyle(color: scheme.onSurfaceVariant),
                ),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const WhatsappGroupScreen(),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(right: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        child: Container(
          width: 84,
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 6),
          decoration: BoxDecoration(
            color: Theme.of(context).cardTheme.color,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: Theme.of(context).dividerTheme.color ?? Colors.grey.shade200,
            ),
          ),
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(9),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.12),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
