import 'dart:convert';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../widgets/common_widgets.dart';

class DocumentUploadScreen extends StatefulWidget {
  final String? prefillTitle;
  final DocumentCategory? prefillCategory;

  const DocumentUploadScreen({
    super.key,
    this.prefillTitle,
    this.prefillCategory,
  });

  @override
  State<DocumentUploadScreen> createState() => _DocumentUploadScreenState();
}

class _DocumentUploadScreenState extends State<DocumentUploadScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleCtrl = TextEditingController();
  final _numberCtrl = TextEditingController();
  final _issuerCtrl = TextEditingController();
  final _tagsCtrl = TextEditingController();
  final _notesCtrl = TextEditingController();

  DocumentCategory _category = DocumentCategory.identity;
  DateTime? _expiryDate;
  bool _isLocked = false;
  bool _saving = false;

  String? _fileName;
  String _fileExt = 'pdf';
  int _fileSize = 148200;
  String? _previewBase64;

  @override
  void initState() {
    super.initState();
    if (widget.prefillTitle != null) {
      _titleCtrl.text = widget.prefillTitle!;
    }
    if (widget.prefillCategory != null) {
      _category = widget.prefillCategory!;
    }
  }

  @override
  void dispose() {
    _titleCtrl.dispose();
    _numberCtrl.dispose();
    _issuerCtrl.dispose();
    _tagsCtrl.dispose();
    _notesCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickFile() async {
    try {
      final picked = await FilePicker.pickFile(
        dialogTitle: 'Select document file',
      );
      if (picked == null) return;
      final ext = (picked.extension ?? 'pdf').toLowerCase();
      final len = await picked.length() ?? 0;
      String? b64;
      if (['png', 'jpg', 'jpeg', 'webp'].contains(ext) && len > 0 && len <= 450000) {
        final bytes = await picked.readAsBytes();
        b64 = base64Encode(bytes);
      }
      if (!mounted) return;
      setState(() {
        _fileName = picked.name;
        _fileExt = ext;
        _fileSize = len > 0 ? len : 1024;
        _previewBase64 = b64;
        if (_titleCtrl.text.trim().isEmpty) {
          _titleCtrl.text = picked.name.replaceAll(RegExp(r'\.[^.]+$'), '');
        }
      });
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not pick file: $e')),
      );
    }
  }

  Future<void> _pickExpiryDate() async {
    final now = DateTime.now();
    final chosen = await showDatePicker(
      context: context,
      initialDate: _expiryDate ?? now.add(const Duration(days: 365)),
      firstDate: now.subtract(const Duration(days: 365)),
      lastDate: now.add(const Duration(days: 365 * 20)),
    );
    if (chosen != null) {
      setState(() => _expiryDate = chosen);
    }
  }

  Future<void> _save() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _saving = true);
    final doc = VaultDocument(
      id: 'doc_${DateTime.now().millisecondsSinceEpoch}',
      title: _titleCtrl.text.trim(),
      category: _category,
      docNumber: _numberCtrl.text.trim().isEmpty
          ? 'VLT-${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}'
          : _numberCtrl.text.trim(),
      issuer: _issuerCtrl.text.trim().isEmpty
          ? 'Official Issuing Authority'
          : _issuerCtrl.text.trim(),
      fileName: _fileName ??
          '${_titleCtrl.text.trim().toLowerCase().replaceAll(' ', '_')}.$_fileExt',
      fileExtension: _fileExt,
      fileSizeBytes: _fileSize,
      uploadedAt: DateTime.now(),
      expiryDate: _expiryDate,
      isLocked: _isLocked,
      tags: _tagsCtrl.text
          .split(',')
          .map((e) => e.trim())
          .where((e) => e.isNotEmpty)
          .toList(),
      notes: _notesCtrl.text.trim(),
      previewBase64: _previewBase64,
    );
    await VaultaScope.of(context).addDocument(doc);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${doc.title} uploaded to Vault')),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Upload Document')),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            Card(
              clipBehavior: Clip.antiAlias,
              child: InkWell(
                onTap: _pickFile,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Theme.of(context)
                              .colorScheme
                              .primary
                              .withValues(alpha: 0.1),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(
                          _fileName != null
                              ? Icons.check_circle_outline
                              : Icons.cloud_upload_outlined,
                          size: 32,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        _fileName ?? 'Tap to select a file from device',
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _fileName != null
                            ? '${_fileExt.toUpperCase()} • ${(_fileSize / 1024).toStringAsFixed(1)} KB'
                            : 'Supports PDF, PNG, JPG — or fill metadata directly',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: _titleCtrl,
              decoration: const InputDecoration(
                labelText: 'Document Title *',
                prefixIcon: Icon(Icons.title),
                hintText: 'e.g., Bank Passbook',
              ),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? 'Enter a document title' : null,
            ),
            const SizedBox(height: 14),
            DropdownButtonFormField<DocumentCategory>(
              initialValue: _category,
              decoration: const InputDecoration(
                labelText: 'Category',
                prefixIcon: Icon(Icons.category_outlined),
              ),
              items: DocumentCategory.values
                  .map(
                    (c) => DropdownMenuItem(
                      value: c,
                      child: Row(
                        children: [
                          Icon(c.icon, color: c.color, size: 18),
                          const SizedBox(width: 8),
                          Text(c.label),
                        ],
                      ),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => _category = v ?? _category),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _numberCtrl,
              decoration: const InputDecoration(
                labelText: 'Document Number',
                prefixIcon: Icon(Icons.numbers),
                hintText: 'Auto-generated if left blank',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _issuerCtrl,
              decoration: const InputDecoration(
                labelText: 'Issuing Authority',
                prefixIcon: Icon(Icons.account_balance_outlined),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              child: ListTile(
                leading: const Icon(Icons.event_outlined),
                title: const Text('Expiry Date (optional)'),
                subtitle: Text(
                  _expiryDate == null
                      ? 'No expiry date set'
                      : formatShortDate(_expiryDate!),
                ),
                trailing: _expiryDate == null
                    ? const Icon(Icons.calendar_today_outlined)
                    : IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () => setState(() => _expiryDate = null),
                      ),
                onTap: _pickExpiryDate,
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _tagsCtrl,
              decoration: const InputDecoration(
                labelText: 'Tags (comma separated)',
                prefixIcon: Icon(Icons.label_outline),
                hintText: 'scholarship, banking, kyc',
              ),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _notesCtrl,
              maxLines: 3,
              decoration: const InputDecoration(
                labelText: 'Notes',
                prefixIcon: Icon(Icons.notes_outlined),
              ),
            ),
            const SizedBox(height: 10),
            Card(
              child: SwitchListTile(
                secondary: const Icon(Icons.lock_outline),
                title: const Text('Lock document with PIN'),
                subtitle: const Text(
                  'Requires Vaulta PIN before previewing this record.',
                ),
                value: _isLocked,
                onChanged: (v) => setState(() => _isLocked = v),
              ),
            ),
            const SizedBox(height: 20),
            FilledButton.icon(
              onPressed: _saving ? null : _save,
              icon: const Icon(Icons.save_outlined),
              label: Text(_saving ? 'Saving...' : 'Save to Document Vault'),
            ),
          ],
        ),
      ),
    );
  }
}
