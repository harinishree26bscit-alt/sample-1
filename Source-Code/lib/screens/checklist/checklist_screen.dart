import 'package:flutter/material.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  String _filter = 'All';

  Color _priorityColor(String p) {
    switch (p) {
      case 'High':
        return AppTheme.dangerRed;
      case 'Low':
        return AppTheme.successGreen;
      default:
        return AppTheme.amberWarn;
    }
  }

  Future<void> _showAddDialog() async {
    final titleCtrl = TextEditingController();
    String category = 'Documents';
    String priority = 'Medium';

    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setStateDialog) => AlertDialog(
          title: const Text('Add Checklist Task'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: titleCtrl,
                autofocus: true,
                decoration: const InputDecoration(
                  labelText: 'Task title',
                  hintText: 'e.g., Scan PAN Card back side',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: const ['Documents', 'Applications', 'Security', 'Compliance', 'Learning', 'General']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setStateDialog(() => category = v ?? category),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: priority,
                decoration: const InputDecoration(labelText: 'Priority'),
                items: const ['High', 'Medium', 'Low']
                    .map((c) => DropdownMenuItem(value: c, child: Text(c)))
                    .toList(),
                onChanged: (v) => setStateDialog(() => priority = v ?? priority),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(ctx, titleCtrl.text.trim().isNotEmpty),
              child: const Text('Add Task'),
            ),
          ],
        ),
      ),
    );
    if (ok == true && mounted) {
      await VaultaScope.of(context).addChecklistItem(
        title: titleCtrl.text,
        category: category,
        priority: priority,
      );
    }
    titleCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final all = store.checklist;
    final doneCount = all.where((e) => e.isDone).length;
    final ratio = all.isEmpty ? 0.0 : doneCount / all.length;

    final filtered = all.where((e) {
      if (_filter == 'Pending') return !e.isDone;
      if (_filter == 'Done') return e.isDone;
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Personal Checklist'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add),
        label: const Text('Add Task'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 90),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Completion Progress',
                        style: TextStyle(fontWeight: FontWeight.w700),
                      ),
                      Text(
                        '$doneCount / ${all.length} done',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 10,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            children: ['All', 'Pending', 'Done']
                .map(
                  (f) => ChoiceChip(
                    label: Text(f),
                    selected: _filter == f,
                    onSelected: (_) => setState(() => _filter = f),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 12),
          if (filtered.isEmpty)
            const Padding(
              padding: EdgeInsets.only(top: 40),
              child: EmptyState(
                icon: Icons.task_alt_outlined,
                title: 'No tasks here',
                subtitle: 'Add a personal task or attach missing documents from any service.',
              ),
            )
          else
            ...filtered.map(
              (item) => Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  child: ListTile(
                    leading: Checkbox(
                      value: item.isDone,
                      onChanged: (_) => store.toggleChecklistItem(item.id),
                    ),
                    title: Text(
                      item.title,
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        decoration:
                            item.isDone ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: Padding(
                      padding: const EdgeInsets.only(top: 4),
                      child: Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: [
                          StatusPill(
                            label: item.priority,
                            color: _priorityColor(item.priority),
                          ),
                          StatusPill(
                            label: item.category,
                            color: AppTheme.primaryNavy,
                          ),
                        ],
                      ),
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete_outline),
                      onPressed: () => store.deleteChecklistItem(item.id),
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
