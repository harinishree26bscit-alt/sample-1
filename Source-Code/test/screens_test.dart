import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaulta/screens/checklist/checklist_screen.dart';
import 'package:vaulta/screens/services/eligibility_checker_screen.dart';
import 'package:vaulta/screens/services/services_screen.dart';
import 'package:vaulta/screens/support/faq_screen.dart';
import 'package:vaulta/screens/vault/vault_screen.dart';
import 'package:vaulta/state/vaulta_store.dart';
import 'package:vaulta/theme/app_theme.dart';

Widget _wrapWithStore(VaultaStore store, Widget child) {
  return VaultaScope(
    store: store,
    child: MaterialApp(
      theme: AppTheme.light(),
      home: child,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ServicesScreen renders catalog and filter chips', (tester) async {
    final store = VaultaStore();
    await store.init();
    await store.login(email: 'aarav@vaulta.local', password: 'vaulta123');

    await tester.pumpWidget(_wrapWithStore(store, const ServicesScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Government Services'), findsOneWidget);
    expect(find.text('Schemes Only'), findsOneWidget);
    expect(find.text('Bookmarked'), findsOneWidget);
  });

  testWidgets('VaultScreen renders stored documents and categories action',
      (tester) async {
    final store = VaultaStore();
    await store.init();
    await store.login(email: 'aarav@vaulta.local', password: 'vaulta123');

    await tester.pumpWidget(_wrapWithStore(store, const VaultScreen()));
    await tester.pumpAndSettle();

    expect(find.text('Document Vault'), findsOneWidget);
    expect(find.text('National ID Card'), findsOneWidget);
    expect(find.text('Upload'), findsOneWidget);
  });

  testWidgets('EligibilityCheckerScreen displays matched services',
      (tester) async {
    final store = VaultaStore();
    await store.init();
    await store.login(email: 'aarav@vaulta.local', password: 'vaulta123');

    await tester.pumpWidget(
      _wrapWithStore(store, const EligibilityCheckerScreen()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Eligibility Checker'), findsOneWidget);
    expect(find.text('Your Profile Parameters'), findsOneWidget);
  });

  testWidgets('ChecklistScreen and FaqScreen render cleanly', (tester) async {
    final store = VaultaStore();
    await store.init();

    await tester.pumpWidget(_wrapWithStore(store, const ChecklistScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Personal Checklist'), findsOneWidget);
    expect(find.text('Completion Progress'), findsOneWidget);

    await tester.pumpWidget(_wrapWithStore(store, const FaqScreen()));
    await tester.pumpAndSettle();
    expect(find.text('Frequently Asked Questions'), findsOneWidget);
  });
}
