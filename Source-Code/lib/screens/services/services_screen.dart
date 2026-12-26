import 'package:flutter/material.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'eligibility_checker_screen.dart';
import 'progress_tracker_screen.dart';
import 'scheme_detail_screen.dart';

class ServicesScreen extends StatefulWidget {
  const ServicesScreen({super.key});

  @override
  State<ServicesScreen> createState() => _ServicesScreenState();
}

class _ServicesScreenState extends State<ServicesScreen> {
  String _category = 'All';
  bool _onlySchemes = false;
  bool _onlySaved = false;

  static const _categories = [
    'All',
    'Identity',
    'Education',
    'Health',
    'Housing',
    'Finance',
    'Employment',
  ];

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final items = store.services.where((s) {
      if (_category != 'All' && s.category != _category) return false;
      if (_onlySchemes && !s.isScheme) return false;
      if (_onlySaved && !store.bookmarks.contains(s.id)) return false;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Government Services'),
        actions: [
          IconButton(
            tooltip: 'Eligibility Checker',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const EligibilityCheckerScreen(),
              ),
            ),
            icon: const Icon(Icons.fact_check_outlined),
          ),
          IconButton(
            tooltip: 'Progress Tracker',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const ProgressTrackerScreen(),
              ),
            ),
            icon: const Icon(Icons.timeline_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          // Eligibility shortcut card
          Card(
            color: AppTheme.primaryNavy.withValues(alpha: 0.06),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 6,
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: AppTheme.primaryNavy,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Icon(Icons.fact_check_outlined, color: Colors.white),
              ),
              title: const Text(
                'Check Your Scheme Eligibility',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: const Text('Instant match using your age, income & role'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const EligibilityCheckerScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: _categories
                  .map(
                    (c) => Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ChoiceChip(
                        label: Text(c),
                        selected: _category == c,
                        onSelected: (_) => setState(() => _category = c),
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              FilterChip(
                label: const Text('Schemes Only'),
                selected: _onlySchemes,
                onSelected: (v) => setState(() => _onlySchemes = v),
              ),
              const SizedBox(width: 8),
              FilterChip(
                label: const Text('Bookmarked'),
                selected: _onlySaved,
                onSelected: (v) => setState(() => _onlySaved = v),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (items.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: EmptyState(
                icon: Icons.account_balance_outlined,
                title: 'No services match filters',
                subtitle: 'Try switching categories or clearing the filter chips.',
              ),
            )
          else
            ...items.map((s) {
              final saved = store.bookmarks.contains(s.id);
              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => SchemeDetailScreen(service: s),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Container(
                                width: 46,
                                height: 46,
                                decoration: BoxDecoration(
                                  color: s.accent.withValues(alpha: 0.12),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Icon(s.icon, color: s.accent),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      s.title,
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w700,
                                        fontSize: 15.5,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      s.department,
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => store.toggleBookmark(s.id),
                                icon: Icon(
                                  saved
                                      ? Icons.bookmark_rounded
                                      : Icons.bookmark_border_rounded,
                                  color: saved ? s.accent : null,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Text(
                            s.summary,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: Theme.of(context).textTheme.bodyMedium,
                          ),
                          const SizedBox(height: 10),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              StatusPill(
                                label: s.isScheme ? 'Scheme' : 'Service',
                                color: s.accent,
                              ),
                              StatusPill(
                                label: s.fee,
                                color: AppTheme.successGreen,
                              ),
                              StatusPill(
                                label: s.processingTime,
                                color: Colors.blueGrey,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            }),
        ],
      ),
    );
  }
}
