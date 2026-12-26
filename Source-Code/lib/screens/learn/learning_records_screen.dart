import 'package:flutter/material.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class LearningRecordsScreen extends StatelessWidget {
  const LearningRecordsScreen({super.key});

  Future<void> _addCustomNote(BuildContext context, VaultaStore store) async {
    final titleCtrl = TextEditingController();
    final noteCtrl = TextEditingController();
    String category = 'Digital Identity';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: const Text('Add Learning Record'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                decoration: const InputDecoration(labelText: 'Topic / Workshop'),
              ),
              const SizedBox(height: 10),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const [
                  'Digital Identity',
                  'Education',
                  'Healthcare',
                  'Tax & Finance',
                  'Property & Housing',
                  'Career & Startup',
                ]
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setState(() => category = v ?? category),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: noteCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Key takeaway'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () =>
                  Navigator.pop(ctx, titleCtrl.text.trim().isNotEmpty),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
    if (ok == true) {
      await store.addCustomLearningRecord(
        title: titleCtrl.text,
        category: category,
        notes: noteCtrl.text,
      );
    }
    titleCtrl.dispose();
    noteCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final records = store.learningRecords;
    final totalTopics = store.learningTopics.length;
    final completedTopics =
        store.learningTopics.where((t) => store.isTopicCompleted(t.id)).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Learning Records')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _addCustomNote(context, store),
        icon: const Icon(Icons.add),
        label: const Text('Log Note'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SizedBox(
                    width: 64,
                    height: 64,
                    child: CircularProgressIndicator(
                      value: totalTopics == 0 ? 0 : completedTopics / totalTopics,
                      strokeWidth: 7,
                      backgroundColor: Colors.grey.withValues(alpha: 0.2),
                      color: AppTheme.accentTeal,
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '$completedTopics of $totalTopics Topics Completed',
                          style: const TextStyle(
                            fontWeight: FontWeight.w800,
                            fontSize: 15.5,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          '${records.length} recorded learning milestone(s)',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          const SectionHeader(title: 'History'),
          const SizedBox(height: 8),
          if (records.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 32),
              child: EmptyState(
                icon: Icons.history_edu_outlined,
                title: 'No learning records yet',
                subtitle: 'Complete any guide on the Learn tab or log a custom note.',
              ),
            )
          else
            ...records.map(
              (r) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: const CircleAvatar(
                      child: Icon(Icons.school_outlined),
                    ),
                    title: Text(
                      r.title,
                      style: const TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${r.category} • ${formatShortDate(r.completedAt)}'),
                        if (r.notes.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(r.notes),
                        ],
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => store.deleteLearningRecord(r.id),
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
