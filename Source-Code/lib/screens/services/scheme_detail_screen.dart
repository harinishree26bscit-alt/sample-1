import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'application_process_screen.dart';
import 'eligibility_checker_screen.dart';
import 'guidance_screen.dart';
import 'required_docs_screen.dart';

class SchemeDetailScreen extends StatelessWidget {
  final GovService service;

  const SchemeDetailScreen({super.key, required this.service});

  Future<void> _openPortal(BuildContext context) async {
    final uri = Uri.tryParse(service.officialPortal);
    if (uri != null && await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Official portal: ${service.officialPortal}')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final saved = store.bookmarks.contains(service.id);
    final readyCount =
        service.requiredDocs.where(store.hasDocumentByTitle).length;

    return Scaffold(
      appBar: AppBar(
        title: Text(service.isScheme ? 'Scheme Details' : 'Service Details'),
        actions: [
          IconButton(
            tooltip: 'Bookmark',
            onPressed: () => store.toggleBookmark(service.id),
            icon: Icon(
              saved ? Icons.bookmark_rounded : Icons.bookmark_border_rounded,
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: FilledButton.icon(
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => ApplicationProcessScreen(service: service),
              ),
            ),
            icon: const Icon(Icons.send_outlined),
            label: const Text('Start Application Process'),
          ),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: service.accent.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(18),
              border: Border.all(
                color: service.accent.withValues(alpha: 0.25),
              ),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: service.accent,
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(service.icon, color: Colors.white, size: 28),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        service.title,
                        style: Theme.of(context).textTheme.titleLarge?.copyWith(
                              fontWeight: FontWeight.w800,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(service.department),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 6,
                        children: [
                          StatusPill(
                            label: service.category,
                            color: service.accent,
                          ),
                          StatusPill(
                            label: service.fee,
                            color: AppTheme.successGreen,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Overview & Benefits'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(service.summary),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.card_giftcard_outlined,
                        size: 18,
                        color: AppTheme.successGreen,
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          service.benefits,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule_outlined, size: 18),
                      const SizedBox(width: 8),
                      Text('Processing: ${service.processingTime}'),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          // Workflow shortcuts (#6, #7, #8)
          const SectionHeader(title: 'Prepare & Verify'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.fact_check_outlined, color: AppTheme.successGreen),
                  title: const Text('Eligibility Checker'),
                  subtitle: const Text('Verify if your profile meets criteria'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) =>
                          EligibilityCheckerScreen(focusService: service),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.folder_copy_outlined, color: AppTheme.primaryBlue),
                  title: const Text('Required Documents'),
                  subtitle: Text(
                    '$readyCount of ${service.requiredDocs.length} ready in your Vault',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => RequiredDocsScreen(service: service),
                    ),
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.route_outlined, color: AppTheme.amberWarn),
                  title: const Text('Step-by-step Guidance'),
                  subtitle: Text('${service.steps.length} guided steps with tips'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => GuidanceScreen(service: service),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'Eligibility Highlights'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: service.eligibilityPoints
                    .map(
                      (pt) => Padding(
                        padding: const EdgeInsets.only(bottom: 8),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Icon(
                              Icons.check_circle_outline,
                              size: 18,
                              color: AppTheme.successGreen,
                            ),
                            const SizedBox(width: 8),
                            Expanded(child: Text(pt)),
                          ],
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: () => _openPortal(context),
            icon: const Icon(Icons.open_in_new),
            label: Text('Official Portal (${Uri.tryParse(service.officialPortal)?.host ?? service.officialPortal})'),
          ),
        ],
      ),
    );
  }
}
