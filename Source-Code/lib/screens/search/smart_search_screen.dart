import 'package:flutter/material.dart';
import '../../state/vaulta_store.dart';
import '../../widgets/common_widgets.dart';
import '../services/scheme_detail_screen.dart';
import '../support/faq_screen.dart';
import '../vault/document_preview_screen.dart';

class SmartSearchScreen extends StatefulWidget {
  const SmartSearchScreen({super.key});

  @override
  State<SmartSearchScreen> createState() => _SmartSearchScreenState();
}

class _SmartSearchScreenState extends State<SmartSearchScreen> {
  final _ctrl = TextEditingController();
  String _query = '';

  static const _suggestions = [
    'Scholarship',
    'Health',
    'National ID',
    'Income',
    'Housing',
    'Passport',
    'PIN',
  ];

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  void _applyQuery(String q) {
    _ctrl.text = q;
    _ctrl.selection = TextSelection.fromPosition(
      TextPosition(offset: q.length),
    );
    setState(() => _query = q.trim());
    if (q.trim().isNotEmpty) {
      VaultaScope.of(context).addRecentSearch(q.trim());
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final q = _query.toLowerCase();

    final serviceMatches = q.isEmpty
        ? []
        : store.services
            .where((s) =>
                s.title.toLowerCase().contains(q) ||
                s.category.toLowerCase().contains(q) ||
                s.department.toLowerCase().contains(q) ||
                s.summary.toLowerCase().contains(q))
            .toList();

    final docMatches = q.isEmpty
        ? []
        : store.documents
            .where((d) =>
                d.title.toLowerCase().contains(q) ||
                d.category.label.toLowerCase().contains(q) ||
                d.tags.any((t) => t.toLowerCase().contains(q)))
            .toList();

    final topicMatches = q.isEmpty
        ? []
        : store.learningTopics
            .where((t) =>
                t.title.toLowerCase().contains(q) ||
                t.category.toLowerCase().contains(q) ||
                t.summary.toLowerCase().contains(q))
            .toList();

    final faqMatches = q.isEmpty
        ? []
        : store.faqs
            .where((f) =>
                f.question.toLowerCase().contains(q) ||
                f.answer.toLowerCase().contains(q))
            .toList();

    final totalMatches = serviceMatches.length +
        docMatches.length +
        topicMatches.length +
        faqMatches.length;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 0,
        title: TextField(
          controller: _ctrl,
          autofocus: true,
          textInputAction: TextInputAction.search,
          onChanged: (v) => setState(() => _query = v.trim()),
          onSubmitted: _applyQuery,
          decoration: InputDecoration(
            hintText: 'Smart search across Vaulta...',
            border: InputBorder.none,
            enabledBorder: InputBorder.none,
            focusedBorder: InputBorder.none,
            filled: false,
            suffixIcon: _query.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () {
                      _ctrl.clear();
                      setState(() => _query = '');
                    },
                  )
                : null,
          ),
        ),
      ),
      body: q.isEmpty
          ? ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (store.recentSearches.isNotEmpty) ...[
                  SectionHeader(
                    title: 'Recent Searches',
                    actionLabel: 'Clear',
                    onAction: store.clearRecentSearches,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: store.recentSearches
                        .map(
                          (item) => ActionChip(
                            avatar: const Icon(Icons.history, size: 16),
                            label: Text(item),
                            onPressed: () => _applyQuery(item),
                          ),
                        )
                        .toList(),
                  ),
                  const SizedBox(height: 22),
                ],
                const SectionHeader(title: 'Popular Topics'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: _suggestions
                      .map(
                        (s) => ActionChip(
                          label: Text(s),
                          onPressed: () => _applyQuery(s),
                        ),
                      )
                      .toList(),
                ),
              ],
            )
          : totalMatches == 0
              ? EmptyState(
                  icon: Icons.search_off_rounded,
                  title: 'No matches for "$_query"',
                  subtitle:
                      'Try searching for Scholarship, Health, National ID, or Income.',
                )
              : ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    Text(
                      '$totalMatches result(s) found',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    if (serviceMatches.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const SectionHeader(title: 'Government Services & Schemes'),
                      const SizedBox(height: 8),
                      ...serviceMatches.map(
                        (s) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              leading: Icon(s.icon, color: s.accent),
                              title: Text(s.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text(s.department),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) =>
                                      SchemeDetailScreen(service: s),
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (docMatches.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const SectionHeader(title: 'Vault Documents'),
                      const SizedBox(height: 8),
                      ...docMatches.map(
                        (d) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              leading: Icon(
                                d.category.icon,
                                color: d.category.color,
                              ),
                              title: Text(d.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text(
                                '${d.category.label} • ${d.formattedSize()}',
                              ),
                              trailing: const Icon(Icons.chevron_right),
                              onTap: () async {
                                if (d.isLocked &&
                                    !await showPinVerifyDialog(
                                        context, store)) {
                                  return;
                                }
                                if (!context.mounted) return;
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) =>
                                        DocumentPreviewScreen(document: d),
                                  ),
                                );
                              },
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (topicMatches.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      const SectionHeader(title: 'Topic Guides'),
                      const SizedBox(height: 8),
                      ...topicMatches.map(
                        (t) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ListTile(
                              leading: Icon(t.icon, color: t.color),
                              title: Text(t.title,
                                  style: const TextStyle(
                                      fontWeight: FontWeight.w600)),
                              subtitle: Text('${t.category} • ${t.duration}'),
                            ),
                          ),
                        ),
                      ),
                    ],
                    if (faqMatches.isNotEmpty) ...[
                      const SizedBox(height: 14),
                      SectionHeader(
                        title: 'FAQs',
                        actionLabel: 'All FAQs',
                        onAction: () => Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => const FaqScreen()),
                        ),
                      ),
                      const SizedBox(height: 8),
                      ...faqMatches.map(
                        (f) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Card(
                            child: ExpansionTile(
                              title: Text(
                                f.question,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 14,
                                ),
                              ),
                              children: [
                                Padding(
                                  padding: const EdgeInsets.fromLTRB(
                                      16, 0, 16, 14),
                                  child: Text(f.answer),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
    );
  }
}
