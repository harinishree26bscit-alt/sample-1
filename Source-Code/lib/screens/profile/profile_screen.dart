import 'package:flutter/material.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../admin/admin_dashboard_screen.dart';
import '../checklist/checklist_screen.dart';
import '../learn/learning_records_screen.dart';
import '../notifications/notifications_screen.dart';
import '../services/progress_tracker_screen.dart';
import '../support/faq_screen.dart';
import '../support/help_support_screen.dart';
import '../support/whatsapp_group_screen.dart';
import 'security_screen.dart';

class ProfileScreen extends StatelessWidget {
  final ValueChanged<int> onNavigateTab;

  const ProfileScreen({super.key, required this.onNavigateTab});

  Future<void> _editProfile(BuildContext context, VaultaStore store) async {
    final user = store.currentUser;
    if (user == null) return;
    final nameCtrl = TextEditingController(text: user.name);
    final phoneCtrl = TextEditingController(text: user.phone);
    final cityCtrl = TextEditingController(text: user.city);
    final stateCtrl = TextEditingController(text: user.state);
    String occ = user.occupation;
    const occs = [
      'Student',
      'Salaried',
      'Self-Employed',
      'Job Seeker',
      'Farmer',
      'Business Owner',
    ];
    if (!occs.contains(occ)) occ = 'Student';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Edit Profile'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: cityCtrl,
                  decoration: const InputDecoration(labelText: 'City'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: stateCtrl,
                  decoration: const InputDecoration(labelText: 'State'),
                ),
                const SizedBox(height: 10),
                DropdownButtonFormField<String>(
                  initialValue: occ,
                  decoration: const InputDecoration(labelText: 'Occupation'),
                  items: occs
                      .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                      .toList(),
                  onChanged: (v) => setState(() => occ = v ?? occ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await store.updateProfile(
        name: nameCtrl.text.trim(),
        phone: phoneCtrl.text.trim(),
        city: cityCtrl.text.trim(),
        state: stateCtrl.text.trim(),
        occupation: occ,
      );
    }
    nameCtrl.dispose();
    phoneCtrl.dispose();
    cityCtrl.dispose();
    stateCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final user = store.currentUser;
    final isDark = store.themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile & Hub'),
        actions: [
          IconButton(
            tooltip: 'Edit Profile',
            onPressed: () => _editProfile(context, store),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 28,
                    backgroundColor: AppTheme.primaryNavy,
                    child: Text(
                      (user?.name.isNotEmpty ?? false)
                          ? user!.name[0].toUpperCase()
                          : 'V',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                user?.name ?? 'Citizen',
                                style: const TextStyle(
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17,
                                ),
                              ),
                            ),
                            StatusPill(
                              label: (user?.isAdmin ?? false) ? 'ADMIN' : 'USER',
                              color: (user?.isAdmin ?? false)
                                  ? const Color(0xFF7C3AED)
                                  : AppTheme.accentTeal,
                            ),
                          ],
                        ),
                        const SizedBox(height: 2),
                        Text(user?.email ?? ''),
                        Text(
                          '${user?.occupation ?? 'Student'} • ${user?.city ?? ''}, ${user?.state ?? ''}',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Preferences & Security'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                SwitchListTile(
                  secondary: Icon(
                    isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  ),
                  title: const Text('Dark Mode'),
                  subtitle: const Text('Switch between light and dark Material 3 themes'),
                  value: isDark,
                  onChanged: (_) => store.toggleTheme(),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.security_outlined),
                  title: const Text('Document Security'),
                  subtitle: Text(
                    store.hasPin ? 'PIN lock active' : 'Tap to configure 4-digit PIN',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const SecurityScreen()),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'My Workspace'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.timeline_outlined),
                  title: const Text('Progress Tracker'),
                  subtitle: Text('${store.applications.length} application(s)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const ProgressTrackerScreen(),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.checklist_outlined),
                  title: const Text('Personal Checklist'),
                  subtitle: Text('${store.pendingChecklistCount} pending task(s)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const ChecklistScreen()),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.notifications_outlined),
                  title: const Text('Notifications'),
                  subtitle: Text('${store.unreadNotificationCount} unread'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const NotificationsScreen(),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.history_edu_outlined),
                  title: const Text('Learning Records'),
                  subtitle: Text('${store.learningRecords.length} completed record(s)'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const LearningRecordsScreen(),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.admin_panel_settings_outlined,
                      color: Color(0xFF7C3AED)),
                  title: const Text('Admin Dashboard'),
                  subtitle: Text(
                    (user?.isAdmin ?? false)
                        ? 'Full admin access enabled'
                        : 'Sign in as admin@vaulta.local for admin role',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const AdminDashboardScreen(),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Support & Community'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.quiz_outlined),
                  title: const Text('Frequently Asked Questions'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => const FaqScreen()),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.support_agent_outlined),
                  title: const Text('Help and Support'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => const HelpSupportScreen(),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.forum_outlined, color: Color(0xFF16A34A)),
                  title: const Text('Mentor WhatsApp Group'),
                  trailing: const Icon(Icons.chevron_right),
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
          const SizedBox(height: 18),
          OutlinedButton.icon(
            onPressed: () async {
              await store.logout();
            },
            icon: const Icon(Icons.logout),
            label: const Text('Sign Out'),
          ),
          const SizedBox(height: 10),
          Text(
            'Vaulta v1.0.0 • Offline-first Citizen Portal (25 Modules)',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}
