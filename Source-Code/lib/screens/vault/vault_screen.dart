import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'categories_screen.dart';
import 'document_preview_screen.dart';
import 'document_upload_screen.dart';

class VaultScreen extends StatefulWidget {
  final DocumentCategory? initialCategory;

  const VaultScreen({super.key, this.initialCategory});

  @override
  State<VaultScreen> createState() => _VaultScreenState();
}

class _VaultScreenState extends State<VaultScreen> {
  DocumentCategory? _selectedCategory;
  String _search = '';

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
  }

  Future<void> _openDocument(VaultDocument doc) async {
    final store = VaultaScope.of(context);
    if (doc.isLocked && store.lockSensitiveDocs && store.hasPin) {
      final ok = await showPinVerifyDialog(context, store);
      if (!ok || !mounted) return;
    }
    if (!mounted) return;
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => DocumentPreviewScreen(document: doc),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final q = _search.trim().toLowerCase();

    final docs = store.documents.where((d) {
      if (_selectedCategory != null && d.category != _selectedCategory) {
        return false;
      }
      if (q.isNotEmpty) {
        return d.title.toLowerCase().contains(q) ||
            d.category.label.toLowerCase().contains(q) ||
            d.issuer.toLowerCase().contains(q) ||
            d.tags.any((t) => t.toLowerCase().contains(q));
      }
      return true;
    }).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Document Vault'),
        actions: [
          IconButton(
            tooltip: 'Categories',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const CategoriesScreen()),
            ),
            icon: const Icon(Icons.grid_view_outlined),
          ),
          if (store.hasPin)
            IconButton(
              tooltip: store.vaultUnlocked ? 'Lock Vault' : 'Unlock Vault',
              onPressed: () async {
                if (store.vaultUnlocked) {
                  store.lockVaultNow();
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vault locked')),
                  );
                } else {
                  await showPinVerifyDialog(context, store);
                }
              },
              icon: Icon(
                store.vaultUnlocked
                    ? Icons.lock_open_outlined
                    : Icons.lock_outline,
              ),
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DocumentUploadScreen()),
        ),
        icon: const Icon(Icons.upload_file_outlined),
        label: const Text('Upload'),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 90),
        children: [
          TextField(
            onChanged: (v) => setState(() => _search = v),
            decoration: const InputDecoration(
              hintText: 'Filter stored documents...',
              prefixIcon: Icon(Icons.search),
            ),
          ),
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: ChoiceChip(
                    label: Text('All (${store.documents.length})'),
                    selected: _selectedCategory == null,
                    onSelected: (_) =>
                        setState(() => _selectedCategory = null),
                  ),
                ),
                ...DocumentCategory.values.map((cat) {
                  final count =
                      store.documents.where((d) => d.category == cat).length;
                  if (count == 0 && _selectedCategory != cat) {
                    return const SizedBox.shrink();
                  }
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text('${cat.label} ($count)'),
                      selected: _selectedCategory == cat,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    ),
                  );
                }),
              ],
            ),
          ),
          const SizedBox(height: 14),
          if (docs.isEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 40),
              child: EmptyState(
                icon: Icons.folder_off_outlined,
                title: 'No documents found',
                subtitle: 'Upload your first document to keep it safe offline.',
                actionLabel: 'Upload Document',
                onAction: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => const DocumentUploadScreen(),
                  ),
                ),
              ),
            )
          else
            ...docs.map((doc) {
              final numberDisplay = store.maskDocNumbers
                  ? doc.maskedNumber()
                  : doc.docNumber;
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Card(
                  clipBehavior: Clip.antiAlias,
                  child: InkWell(
                    onTap: () => _openDocument(doc),
                    child: Padding(
                      padding: const EdgeInsets.all(14),
                      child: Row(
                        children: [
                          Container(
                            width: 48,
                            height: 48,
                            decoration: BoxDecoration(
                              color: doc.category.color.withValues(alpha: 0.12),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Icon(
                              doc.category.icon,
                              color: doc.category.color,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Expanded(
                                      child: Text(
                                        doc.title,
                                        style: const TextStyle(
                                          fontWeight: FontWeight.w700,
                                          fontSize: 15,
                                        ),
                                      ),
                                    ),
                                    if (doc.isLocked)
                                      const Icon(
                                        Icons.lock_outline,
                                        size: 16,
                                        color: AppTheme.primaryNavy,
                                      ),
                                  ],
                                ),
                                const SizedBox(height: 3),
                                Text(
                                  '${doc.category.label} • $numberDisplay',
                                  style: Theme.of(context)
                                      .textTheme
                                      .bodySmall
                                      ?.copyWith(fontWeight: FontWeight.w500),
                                ),
                                const SizedBox(height: 6),
                                Wrap(
                                  spacing: 6,
                                  runSpacing: 4,
                                  children: [
                                    StatusPill(
                                      label: doc.fileExtension.toUpperCase(),
                                      color: doc.category.color,
                                    ),
                                    StatusPill(
                                      label: doc.formattedSize(),
                                      color: Colors.blueGrey,
                                    ),
                                    if (doc.isExpired)
                                      const StatusPill(
                                        label: 'Expired',
                                        color: AppTheme.dangerRed,
                                        icon: Icons.error_outline,
                                      )
                                    else if (doc.expiresSoon)
                                      const StatusPill(
                                        label: 'Expiring soon',
                                        color: AppTheme.amberWarn,
                                        icon: Icons.schedule,
                                      ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const Icon(Icons.chevron_right),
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
