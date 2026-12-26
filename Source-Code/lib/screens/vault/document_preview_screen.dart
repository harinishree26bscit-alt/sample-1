import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class DocumentPreviewScreen extends StatefulWidget {
  final VaultDocument document;

  const DocumentPreviewScreen({super.key, required this.document});

  @override
  State<DocumentPreviewScreen> createState() => _DocumentPreviewScreenState();
}

class _DocumentPreviewScreenState extends State<DocumentPreviewScreen> {
  bool _revealNumber = false;

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final doc = store.documents.firstWhere(
      (d) => d.id == widget.document.id,
      orElse: () => widget.document,
    );
    final showMasked = store.maskDocNumbers && !_revealNumber;

    return Scaffold(
      appBar: AppBar(
        title: Text(doc.title),
        actions: [
          IconButton(
            tooltip: doc.isLocked ? 'Unlock document' : 'Lock document',
            onPressed: () => store.toggleDocumentLock(doc.id),
            icon: Icon(doc.isLocked ? Icons.lock : Icons.lock_open),
          ),
          IconButton(
            tooltip: 'Delete document',
            onPressed: () async {
              final confirm = await showDialog<bool>(
                context: context,
                builder: (ctx) => AlertDialog(
                  title: const Text('Delete document?'),
                  content: Text(
                    'Remove "${doc.title}" from your local Vault?',
                  ),
                  actions: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx, false),
                      child: const Text('Cancel'),
                    ),
                    FilledButton(
                      style: FilledButton.styleFrom(
                        backgroundColor: AppTheme.dangerRed,
                      ),
                      onPressed: () => Navigator.pop(ctx, true),
                      child: const Text('Delete'),
                    ),
                  ],
                ),
              );
              if (confirm == true && context.mounted) {
                await store.deleteDocument(doc.id);
                if (context.mounted) Navigator.pop(context);
              }
            },
            icon: const Icon(Icons.delete_outline),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Visual preview area
          Card(
            clipBehavior: Clip.antiAlias,
            child: Container(
              height: 220,
              color: doc.category.color.withValues(alpha: 0.08),
              child: doc.previewBase64 != null
                  ? Image.memory(
                      base64Decode(doc.previewBase64!),
                      fit: BoxFit.contain,
                    )
                  : Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            padding: const EdgeInsets.all(18),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(18),
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.06),
                                  blurRadius: 12,
                                ),
                              ],
                            ),
                            child: Icon(
                              doc.category.icon,
                              size: 48,
                              color: doc.category.color,
                            ),
                          ),
                          const SizedBox(height: 12),
                          Text(
                            doc.fileName,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${doc.fileExtension.toUpperCase()} • ${doc.formattedSize()} • Offline Preview',
                            style: Theme.of(context).textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
            ),
          ),
          const SizedBox(height: 16),
          // Status badges
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusPill(
                label: doc.category.label,
                color: doc.category.color,
                icon: doc.category.icon,
              ),
              StatusPill(
                label: doc.isVerified ? 'Verified Record' : 'Unverified',
                color: doc.isVerified
                    ? AppTheme.successGreen
                    : AppTheme.amberWarn,
                icon: doc.isVerified
                    ? Icons.verified_outlined
                    : Icons.pending_outlined,
              ),
              StatusPill(
                label: doc.isLocked ? 'PIN Protected' : 'Standard Access',
                color: doc.isLocked ? AppTheme.primaryNavy : Colors.blueGrey,
                icon: doc.isLocked ? Icons.lock_outline : Icons.lock_open,
              ),
            ],
          ),
          const SizedBox(height: 16),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.numbers),
                  title: const Text('Document Number'),
                  subtitle: Text(
                    showMasked ? doc.maskedNumber() : doc.docNumber,
                    style: const TextStyle(
                      fontWeight: FontWeight.w700,
                      letterSpacing: 0.5,
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      if (store.maskDocNumbers)
                        IconButton(
                          icon: Icon(
                            _revealNumber
                                ? Icons.visibility_off_outlined
                                : Icons.visibility_outlined,
                          ),
                          onPressed: () =>
                              setState(() => _revealNumber = !_revealNumber),
                        ),
                      IconButton(
                        icon: const Icon(Icons.copy_outlined),
                        onPressed: () {
                          Clipboard.setData(
                            ClipboardData(text: doc.docNumber),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Document number copied'),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.account_balance_outlined),
                  title: const Text('Issuing Authority'),
                  subtitle: Text(doc.issuer),
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.upload_outlined),
                  title: const Text('Uploaded On'),
                  subtitle: Text(formatShortDate(doc.uploadedAt)),
                ),
                if (doc.expiryDate != null) ...[
                  const Divider(),
                  ListTile(
                    leading: Icon(
                      Icons.event_outlined,
                      color: doc.isExpired
                          ? AppTheme.dangerRed
                          : doc.expiresSoon
                              ? AppTheme.amberWarn
                              : null,
                    ),
                    title: const Text('Expiry Date'),
                    subtitle: Text(
                      '${formatShortDate(doc.expiryDate!)}${doc.isExpired ? ' (Expired)' : doc.expiresSoon ? ' (Expiring soon)' : ''}',
                    ),
                  ),
                ],
                if (doc.notes.isNotEmpty) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.notes_outlined),
                    title: const Text('Notes'),
                    subtitle: Text(doc.notes),
                  ),
                ],
              ],
            ),
          ),
          if (doc.tags.isNotEmpty) ...[
            const SizedBox(height: 16),
            const SectionHeader(title: 'Tags'),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children: doc.tags.map((t) => Chip(label: Text('#$t'))).toList(),
            ),
          ],
        ],
      ),
    );
  }
}
