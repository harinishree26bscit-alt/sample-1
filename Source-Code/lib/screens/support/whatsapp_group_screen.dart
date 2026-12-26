import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../state/vaulta_store.dart';
import '../../widgets/common_widgets.dart';

class WhatsappGroupScreen extends StatelessWidget {
  const WhatsappGroupScreen({super.key});

  Future<void> _launchGroup(BuildContext context, String url) async {
    final uri = Uri.tryParse(url);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Link copied — open in WhatsApp once invite URL is set.'),
        ),
      );
      Clipboard.setData(ClipboardData(text: url));
    }
  }

  Future<void> _editLink(BuildContext context, VaultaStore store) async {
    final ctrl = TextEditingController(text: store.whatsappInviteUrl);
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Update Group Invite Link'),
        content: TextField(
          controller: ctrl,
          decoration: const InputDecoration(
            labelText: 'WhatsApp Invite URL',
            hintText: 'https://chat.whatsapp.com/...',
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
    );
    if (ok == true) {
      await store.updateWhatsappInviteUrl(ctrl.text);
    }
    ctrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final url = store.whatsappInviteUrl;
    const green = Color(0xFF16A34A);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mentor WhatsApp Group'),
        actions: [
          IconButton(
            tooltip: 'Edit invite link',
            onPressed: () => _editLink(context, store),
            icon: const Icon(Icons.edit_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [green, Color(0xFF0F766E)],
              ),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Icon(Icons.forum_rounded, color: Colors.white, size: 40),
                const SizedBox(height: 12),
                const Text(
                  'Vaulta Citizen Mentors',
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w800,
                    fontSize: 21,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  'Ask questions about government schemes, scholarship deadlines, document verification, and application forms with vetted mentors.',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.92),
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        style: FilledButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: green,
                        ),
                        onPressed: () => _launchGroup(context, url),
                        icon: const Icon(Icons.open_in_new),
                        label: const Text('Join on WhatsApp'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    IconButton.filledTonal(
                      style: IconButton.styleFrom(
                        backgroundColor: Colors.white.withValues(alpha: 0.2),
                        foregroundColor: Colors.white,
                      ),
                      onPressed: () {
                        Clipboard.setData(ClipboardData(text: url));
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Invite link copied')),
                        );
                      },
                      icon: const Icon(Icons.copy),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Mentor Office Hours'),
          const SizedBox(height: 8),
          const Card(
            child: Column(
              children: [
                ListTile(
                  leading: Icon(Icons.schedule, color: green),
                  title: Text('Monday – Friday'),
                  subtitle: Text('6:00 PM – 8:00 PM IST (Application Clinics)'),
                ),
                Divider(),
                ListTile(
                  leading: Icon(Icons.school_outlined, color: green),
                  title: Text('Saturday'),
                  subtitle: Text('10:00 AM – 12:00 PM IST (Scholarship Q&A)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Community Guidelines'),
          const SizedBox(height: 8),
          const Card(
            child: Padding(
              padding: EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('• Never post full ID numbers, OTPs, or unmasked documents in the group.'),
                  SizedBox(height: 6),
                  Text('• Be respectful and keep questions focused on public services and guidance.'),
                  SizedBox(height: 6),
                  Text('• Cross-check official portal links before making any payment.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            'Configured invite link: $url',
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    );
  }
}
