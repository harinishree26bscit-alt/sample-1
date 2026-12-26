import 'package:flutter/material.dart';
import '../../models/models.dart';
import '../../state/vaulta_store.dart';
import '../../theme/app_theme.dart';
import '../../widgets/common_widgets.dart';
import 'application_process_screen.dart';

class EligibilityCheckerScreen extends StatefulWidget {
  final GovService? focusService;

  const EligibilityCheckerScreen({super.key, this.focusService});

  @override
  State<EligibilityCheckerScreen> createState() =>
      _EligibilityCheckerScreenState();
}

class _EligibilityCheckerScreenState extends State<EligibilityCheckerScreen> {
  late int _age;
  late int _income;
  late String _occupation;
  bool _checked = true;

  static const _occupations = [
    'Student',
    'Salaried',
    'Self-Employed',
    'Job Seeker',
    'Farmer',
    'Business Owner',
  ];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final user = VaultaScope.of(context).currentUser;
    _age = user?.age ?? 24;
    _income = user?.annualIncome ?? 320000;
    _occupation = _occupations.contains(user?.occupation)
        ? user!.occupation
        : 'Student';
  }

  @override
  Widget build(BuildContext context) {
    final store = VaultaScope.of(context);
    final targets = widget.focusService != null
        ? [widget.focusService!]
        : store.services;

    final results = targets
        .map((s) => store.evaluateEligibility(
              service: s,
              age: _age,
              annualIncome: _income,
              occupation: _occupation,
            ))
        .toList()
      ..sort((a, b) => b.matchedCount.compareTo(a.matchedCount));

    return Scaffold(
      appBar: AppBar(title: const Text('Eligibility Checker')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Your Profile Parameters',
                    style: TextStyle(fontWeight: FontWeight.w700, fontSize: 16),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Age'),
                      Text(
                        '$_age years',
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  Slider(
                    value: _age.toDouble().clamp(14, 75),
                    min: 14,
                    max: 75,
                    divisions: 61,
                    onChanged: (v) => setState(() => _age = v.round()),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Annual Household Income'),
                      Text(
                        formatInr(_income),
                        style: const TextStyle(fontWeight: FontWeight.w700),
                      ),
                    ],
                  ),
                  Slider(
                    value: _income.toDouble().clamp(50000, 1500000),
                    min: 50000,
                    max: 1500000,
                    divisions: 29,
                    onChanged: (v) => setState(
                      () => _income = (v / 50000).round() * 50000,
                    ),
                  ),
                  const SizedBox(height: 8),
                  DropdownButtonFormField<String>(
                    initialValue: _occupation,
                    decoration: const InputDecoration(
                      labelText: 'Primary Occupation',
                      prefixIcon: Icon(Icons.work_outline),
                    ),
                    items: _occupations
                        .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                        .toList(),
                    onChanged: (v) =>
                        setState(() => _occupation = v ?? _occupation),
                  ),
                  const SizedBox(height: 14),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () {
                        setState(() => _checked = true);
                        store.updateProfile(
                          age: _age,
                          annualIncome: _income,
                          occupation: _occupation,
                        );
                      },
                      icon: const Icon(Icons.check_circle_outline),
                      label: const Text('Match & Save to Profile'),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_checked) ...[
            const SizedBox(height: 18),
            SectionHeader(
              title: widget.focusService != null
                  ? 'Eligibility Result'
                  : 'Matched Services (${results.where((r) => r.status == EligibilityStatus.eligible).length} Eligible)',
            ),
            const SizedBox(height: 10),
            ...results.map((r) {
              final color = r.status == EligibilityStatus.eligible
                  ? AppTheme.successGreen
                  : (r.status == EligibilityStatus.partial
                      ? AppTheme.amberWarn
                      : AppTheme.dangerRed);
              final label = r.status == EligibilityStatus.eligible
                  ? 'Eligible'
                  : (r.status == EligibilityStatus.partial
                      ? 'Partial Match'
                      : 'Not Eligible');

              return Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: Card(
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.service.title,
                                style: const TextStyle(
                                  fontWeight: FontWeight.w700,
                                  fontSize: 15,
                                ),
                              ),
                            ),
                            StatusPill(
                              label: '$label (${r.matchedCount}/${r.totalCount})',
                              color: color,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        ...r.reasons.map(
                          (reason) => Padding(
                            padding: const EdgeInsets.only(bottom: 4),
                            child: Row(
                              children: [
                                Icon(Icons.circle, size: 7, color: color),
                                const SizedBox(width: 8),
                                Expanded(
                                  child: Text(
                                    reason,
                                    style: Theme.of(context).textTheme.bodySmall,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        if (r.status != EligibilityStatus.notEligible) ...[
                          const SizedBox(height: 8),
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton.icon(
                              onPressed: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ApplicationProcessScreen(
                                    service: r.service,
                                  ),
                                ),
                              ),
                              icon: const Icon(Icons.arrow_forward, size: 16),
                              label: const Text('Apply Now'),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
