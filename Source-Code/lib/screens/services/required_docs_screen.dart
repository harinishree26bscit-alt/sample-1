import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import '../vault/document_upload_screen.dart';

class RequiredDocsScreen extends StatelessWidget {
  final GovService service;

  const RequiredDocsScreen({super.key, required this.service});

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final docs = service.requiredDocs;
    final readyCount = docs.where(store.hasDocumentByTitle).length;
    final ratio = docs.isEmpty ? 1.0 : readyCount / docs.length;

    return Scaffold(
      appBar: AppBar(title: const Text('Required Documents')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    service.title,
                    style: const TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 16,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '$readyCount of ${docs.length} required document(s) ready in your Vault',
                  ),
                  const SizedBox(height: 10),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: LinearProgressIndicator(
                      value: ratio,
                      minHeight: 10,
                      color: ratio == 1.0
                          ? AppTheme.successGreen
                          : AppTheme.primaryBlue,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          ...docs.map((docName) {
            final ready = store.hasDocumentByTitle(docName);
            return Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Card(
                child: ListTile(
                  leading: Icon(
                    ready ? Icons.check_circle : Icons.error_outline,
                    color: ready ? AppTheme.successGreen : AppTheme.amberWarn,
                  ),
                  title: Text(
                    docName,
                    style: const TextStyle(fontWeight: FontWeight.w700),
                  ),
                  subtitle: Text(
                    ready
                        ? 'Available in your Vault'
                        : 'Missing — upload or add to checklist',
                  ),
                  trailing: ready
                      ? const StatusPill(
                          label: 'Ready',
                          color: AppTheme.successGreen,
                        )
                      : Wrap(
                          spacing: 4,
                          children: [
                            IconButton(
                              tooltip: 'Add to checklist',
                              icon: const Icon(Icons.playlist_add),
                              onPressed: () {
                                store.addChecklistItem(
                                  title: 'Upload $docName for ${service.title}',
                                  category: 'Documents',
                                  priority: 'High',
                                  linkedServiceId: service.id,
                                );
                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text('Added "$docName" to Checklist'),
                                  ),
                                );
                              },
                            ),
                            FilledButton.tonal(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => DocumentUploadScreen(
                                    prefillTitle: docName,
                                  ),
                                ),
                              ),
                              child: const Text('Upload'),
                            ),
                          ],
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
