import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import 'progress_tracker_screen.dart';

class ApplicationProcessScreen extends StatefulWidget {
  final GovService service;

  const ApplicationProcessScreen({super.key, required this.service});

  @override
  State<ApplicationProcessScreen> createState() =>
      _ApplicationProcessScreenState();
}

class _ApplicationProcessScreenState extends State<ApplicationProcessScreen> {
  int _currentStep = 0;
  bool _submitting = false;

  late TextEditingController _nameCtrl;
  late TextEditingController _emailCtrl;
  late TextEditingController _phoneCtrl;
  late TextEditingController _stateCtrl;
  final Set<String> _selectedDocs = {};
  bool _seeded = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_seeded) return;
    _seeded = true;
    final store = VaultaScope.of(context);
    final user = store.currentUser;
    _nameCtrl = TextEditingController(text: user?.name ?? '');
    _emailCtrl = TextEditingController(text: user?.email ?? '');
    _phoneCtrl = TextEditingController(text: user?.phone ?? '');
    _stateCtrl = TextEditingController(text: user?.state ?? 'Karnataka');
    for (final req in widget.service.requiredDocs) {
      if (store.hasDocumentByTitle(req)) {
        _selectedDocs.add(req);
      }
    }
  }

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _phoneCtrl.dispose();
    _stateCtrl.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() => _submitting = true);
    final store = VaultaScope.of(context);
    final rec = await store.submitApplication(
      service: widget.service,
      applicantName: _nameCtrl.text.trim(),
      applicantEmail: _emailCtrl.text.trim(),
      applicantPhone: _phoneCtrl.text.trim(),
      state: _stateCtrl.text.trim(),
      attachedDocs: _selectedDocs.toList(),
    );
    if (!mounted) return;
    setState(() => _submitting = false);
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        title: const Row(
          children: [
            Icon(Icons.check_circle, color: AppTheme.successGreen),
            SizedBox(width: 8),
            Text('Application Submitted'),
          ],
        ),
        content: Text(
          'Your reference ID is:\n\n${rec.referenceNumber}\n\nYou can follow live status updates inside Progress Tracker.',
        ),
        actions: [
          FilledButton(
            onPressed: () {
              Navigator.pop(ctx);
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => const ProgressTrackerScreen(),
                ),
              );
            },
            child: const Text('Track Progress'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Application Process')),
      body: Stepper(
        currentStep: _currentStep,
        onStepTapped: (i) => setState(() => _currentStep = i),
        onStepContinue: () {
          if (_currentStep < 2) {
            setState(() => _currentStep++);
          } else {
            _submit();
          }
        },
        onStepCancel: () {
          if (_currentStep > 0) setState(() => _currentStep--);
        },
        controlsBuilder: (context, details) {
          final isLast = _currentStep == 2;
          return Padding(
            padding: const EdgeInsets.only(top: 14),
            child: Row(
              children: [
                FilledButton(
                  onPressed: _submitting ? null : details.onStepContinue,
                  child: Text(
                    isLast
                        ? (_submitting ? 'Submitting...' : 'Submit Application')
                        : 'Continue',
                  ),
                ),
                const SizedBox(width: 10),
                if (_currentStep > 0)
                  TextButton(
                    onPressed: details.onStepCancel,
                    child: const Text('Back'),
                  ),
              ],
            ),
          );
        },
        steps: [
          Step(
            isActive: _currentStep >= 0,
            title: const Text('Applicant Details'),
            content: Column(
              children: [
                const SizedBox(height: 6),
                TextField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(labelText: 'Full Name'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(labelText: 'Email Address'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(labelText: 'Phone Number'),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _stateCtrl,
                  decoration: const InputDecoration(labelText: 'State / Region'),
                ),
              ],
            ),
          ),
          Step(
            isActive: _currentStep >= 1,
            title: const Text('Attach Vault Documents'),
            content: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: widget.service.requiredDocs.map((req) {
                final inVault = store.hasDocumentByTitle(req);
                return CheckboxListTile(
                  contentPadding: EdgeInsets.zero,
                  value: _selectedDocs.contains(req),
                  onChanged: (v) {
                    setState(() {
                      if (v == true) {
                        _selectedDocs.add(req);
                      } else {
                        _selectedDocs.remove(req);
                      }
                    });
                  },
                  title: Text(req),
                  subtitle: Text(
                    inVault ? 'Matched in your Vault' : 'Self-declared / upload later',
                  ),
                );
              }).toList(),
            ),
          ),
          Step(
            isActive: _currentStep >= 2,
            title: const Text('Review & Submit'),
            content: Card(
              child: Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.service.title,
                      style: const TextStyle(
                        fontWeight: FontWeight.w800,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text('Applicant: ${_nameCtrl.text}'),
                    Text('Email: ${_emailCtrl.text}'),
                    Text('State: ${_stateCtrl.text}'),
                    Text('Attached Docs: ${_selectedDocs.length}/${widget.service.requiredDocs.length}'),
                    const SizedBox(height: 6),
                    Text(
                      'Fee: ${widget.service.fee} • Processing: ${widget.service.processingTime}',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
