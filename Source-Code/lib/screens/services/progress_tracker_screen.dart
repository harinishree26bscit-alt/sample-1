import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../widgets/common_widgets.dart';

class ProgressTrackerScreen extends StatelessWidget {
  const ProgressTrackerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final apps = store.applications;

    return Scaffold(
      appBar: AppBar(title: const Text('Progress Tracker')),
      body: apps.isEmpty
          ? const EmptyState(
              icon: Icons.timeline_outlined,
              title: 'No applications yet',
              subtitle:
                  'Submit any service or scheme from the Services tab to track its milestones here.',
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: apps.length,
              separatorBuilder: (_, _) => const SizedBox(height: 14),
              itemBuilder: (context, idx) {
                final app = apps[idx];
                final stages = ApplicationStatus.values;
                final currentStep = app.status.stepIndex;

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    app.serviceTitle,
                                    style: const TextStyle(
                                      fontWeight: FontWeight.w800,
                                      fontSize: 15.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    'Ref: ${app.referenceNumber} • ${formatShortDate(app.submittedAt)}',
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            StatusPill(
                              label: app.status.label,
                              color: app.status.color,
                            ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        Row(
                          children: List.generate(stages.length, (i) {
                            final done = i <= currentStep;
                            return Expanded(
                              child: Row(
                                children: [
                                  Container(
                                    width: 22,
                                    height: 22,
                                    decoration: BoxDecoration(
                                      color: done
                                          ? app.status.color
                                          : Colors.grey.withValues(alpha: 0.25),
                                      shape: BoxShape.circle,
                                    ),
                                    child: done
                                        ? const Icon(Icons.check,
                                            size: 13, color: Colors.white)
                                        : null,
                                  ),
                                  if (i < stages.length - 1)
                                    Expanded(
                                      child: Container(
                                        height: 3,
                                        color: i < currentStep
                                            ? app.status.color
                                            : Colors.grey.withValues(alpha: 0.22),
                                      ),
                                    ),
                                ],
                              ),
                            );
                          }),
                        ),
                        const SizedBox(height: 8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: stages
                              .map(
                                (s) => Expanded(
                                  child: Text(
                                    s.label.split(' ').first,
                                    textAlign: TextAlign.center,
                                    style: const TextStyle(fontSize: 10),
                                  ),
                                ),
                              )
                              .toList(),
                        ),
                        const SizedBox(height: 12),
                        Text(
                          app.remarks,
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                        if (app.status.next != null) ...[
                          const SizedBox(height: 10),
                          Align(
                            alignment: Alignment.centerRight,
                            child: OutlinedButton.icon(
                              onPressed: () => store.updateApplicationStatus(
                                applicationId: app.id,
                                newStatus: app.status.next!,
                              ),
                              icon: const Icon(Icons.fast_forward, size: 16),
                              label: Text(
                                'Advance to ${app.status.next!.label}',
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
