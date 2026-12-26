import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'learning_records_screen.dart';

class TopicGuidanceScreen extends StatefulWidget {
  const TopicGuidanceScreen({super.key});

  @override
  State<TopicGuidanceScreen> createState() => _TopicGuidanceScreenState();
}

class _TopicGuidanceScreenState extends State<TopicGuidanceScreen> {
  String _category = 'All';

  void _openTopic(LearningTopic topic) {
    final store = VaultaScope.of(context);
    final notesCtrl = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (ctx) {
        final completed = store.isTopicCompleted(topic.id);
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.72,
          minChildSize: 0.5,
          maxChildSize: 0.92,
          builder: (_, scrollCtrl) => ListView(
            controller: scrollCtrl,
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: topic.color.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Icon(topic.icon, color: topic.color),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          topic.title,
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 17,
                          ),
                        ),
                        Text('${topic.category} • ${topic.duration} • ${topic.level}'),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(topic.summary, style: const TextStyle(fontSize: 14.5)),
              const SizedBox(height: 16),
              const Text(
                'Key Takeaways',
                style: TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
              ),
              const SizedBox(height: 8),
              ...topic.keyPoints.map(
                (kp) => Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.check_circle, size: 18, color: topic.color),
                      const SizedBox(width: 8),
                      Expanded(child: Text(kp)),
                    ],
                  ),
                ),
              ),
              if (!completed) ...[
                const SizedBox(height: 12),
                TextField(
                  controller: notesCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Personal reflection / note (optional)',
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton.icon(
                  onPressed: () async {
                    await store.markTopicCompleted(
                      topic,
                      notes: notesCtrl.text.trim(),
                    );
                    if (ctx.mounted) Navigator.pop(ctx);
                    if (mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Saved to Learning Records!'),
                        ),
                      );
                    }
                  },
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Text('Mark Complete & Log Record'),
                ),
              ] else ...[
                const SizedBox(height: 12),
                const StatusPill(
                  label: 'Completed & Logged in Learning Records',
                  color: AppTheme.successGreen,
                  icon: Icons.verified_outlined,
                ),
              ],
            ],
          ),
        );
      },
    ).whenComplete(notesCtrl.dispose);
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final cats = <String>{
      'All',
      ...store.learningTopics.map((t) => t.category),
    }.toList();
    final filtered = store.learningTopics
        .where((t) => _category == 'All' || t.category == _category)
        .toList();
    final doneCount = store.learningTopics
        .where((t) => store.isTopicCompleted(t.id))
        .length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Topic Based Guidance'),
        actions: [
          IconButton(
            tooltip: 'Learning Records',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(
                builder: (_) => const LearningRecordsScreen(),
              ),
            ),
            icon: const Icon(Icons.history_edu_outlined),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 28),
        children: [
          Card(
            child: ListTile(
              leading: const CircleAvatar(
                backgroundColor: AppTheme.accentTeal,
                child: Icon(Icons.history_edu, color: Colors.white),
              ),
              title: const Text(
                'My Learning Records',
                style: TextStyle(fontWeight: FontWeight.w700),
              ),
              subtitle: Text(
                '$doneCount / ${store.learningTopics.length} guides completed • ${store.learningRecords.length} total log(s)',
              ),
              trailing: const Icon(Icons.chevron_right),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => const LearningRecordsScreen(),
                ),
              ),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: cats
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
          const SizedBox(height: 12),
          ...filtered.map((t) {
            final done = store.isTopicCompleted(t.id);
            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Card(
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: () => _openTopic(t),
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: t.color.withValues(alpha: 0.14),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Icon(t.icon, color: t.color),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    t.title,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w700,
                                      fontSize: 15,
                                    ),
                                  ),
                                  Text(
                                    '${t.category} • ${t.duration}',
                                    style:
                                        Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            if (done)
                              const Icon(
                                Icons.check_circle,
                                color: AppTheme.successGreen,
                              ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          t.summary,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 6,
                          children: [
                            StatusPill(label: t.level, color: t.color),
                            StatusPill(
                              label: '${t.keyPoints.length} key points',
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
