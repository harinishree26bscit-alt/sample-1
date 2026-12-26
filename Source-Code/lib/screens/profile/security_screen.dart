import 'package:flutter/material.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';

class SecurityScreen extends StatelessWidget {
  const SecurityScreen({super.key});

  Future<void> _setPinDialog(BuildContext context, VaultaStore store) async {
    final pinCtrl = TextEditingController();
    final confirmCtrl = TextEditingController();
    String? err;

    await showDialog<void>(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setState) => AlertDialog(
          title: Text(store.hasPin ? 'Change Vault PIN' : 'Set 4-Digit PIN'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: pinCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                decoration: const InputDecoration(
                  labelText: 'New 4-digit PIN',
                  prefixIcon: Icon(Icons.pin_outlined),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: confirmCtrl,
                keyboardType: TextInputType.number,
                obscureText: true,
                maxLength: 4,
                decoration: InputDecoration(
                  labelText: 'Confirm PIN',
                  errorText: err,
                  prefixIcon: const Icon(Icons.lock_outline),
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () async {
                final p1 = pinCtrl.text.trim();
                final p2 = confirmCtrl.text.trim();
                if (p1.length != 4 || int.tryParse(p1) == null) {
                  setState(() => err = 'Enter exactly 4 digits');
                  return;
                }
                if (p1 != p2) {
                  setState(() => err = 'PINs do not match');
                  return;
                }
                await store.setPin(p1);
                if (ctx.mounted) Navigator.pop(ctx);
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Vault PIN saved (SHA-256 hashed)')),
                  );
                }
              },
              child: const Text('Save PIN'),
            ),
          ],
        ),
      ),
    );
    pinCtrl.dispose();
    confirmCtrl.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final lockedCount = store.documents.where((d) => d.isLocked).length;

    return Scaffold(
      appBar: AppBar(title: const Text('Document Security')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.all(18),
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: store.hasPin
                    ? [AppTheme.successGreen, AppTheme.accentTeal]
                    : [AppTheme.primaryNavy, AppTheme.primaryBlue],
              ),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              children: [
                const Icon(Icons.security_rounded, color: Colors.white, size: 38),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        store.hasPin
                            ? 'Protection Active'
                            : 'Enable PIN Protection',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w800,
                          fontSize: 17,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        '$lockedCount of ${store.documents.length} document(s) marked sensitive • SHA-256 hashing',
                        style: TextStyle(
                          color: Colors.white.withValues(alpha: 0.9),
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Access Controls'),
          const SizedBox(height: 8),
          Card(
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.pin_outlined),
                  title: Text(store.hasPin ? 'Change Vault PIN' : 'Set Vault PIN'),
                  subtitle: Text(
                    store.hasPin
                        ? '4-digit PIN is active and hashed locally'
                        : 'Protect locked documents with a 4-digit PIN',
                  ),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _setPinDialog(context, store),
                ),
                if (store.hasPin) ...[
                  const Divider(),
                  ListTile(
                    leading: const Icon(Icons.lock_reset_outlined),
                    title: const Text('Remove Vault PIN'),
                    subtitle: const Text('Allow opening locked documents without PIN'),
                    onTap: () async {
                      await store.removePin();
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('Vault PIN removed')),
                        );
                      }
                    },
                  ),
                ],
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.visibility_off_outlined),
                  title: const Text('Mask document numbers'),
                  subtitle: const Text('Show only the last 4 digits in Vault lists'),
                  value: store.maskDocNumbers,
                  onChanged: store.setMaskDocNumbers,
                ),
                const Divider(),
                SwitchListTile(
                  secondary: const Icon(Icons.shield_outlined),
                  title: const Text('Enforce lock on sensitive docs'),
                  subtitle: const Text('Prompt for PIN before previewing locked items'),
                  value: store.lockSensitiveDocs,
                  onChanged: store.setLockSensitiveDocs,
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const SectionHeader(title: 'Security Summary'),
          const SizedBox(height: 8),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                children: const [
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.check_circle_outline, color: AppTheme.successGreen),
                    title: Text('Offline-first storage'),
                    subtitle: Text('No documents are uploaded to external servers.'),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.check_circle_outline, color: AppTheme.successGreen),
                    title: Text('SHA-256 salted password & PIN hashing'),
                    subtitle: Text('Plaintext passcodes are never persisted.'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
