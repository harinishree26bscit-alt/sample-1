import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaulta/app.dart';
import 'package:vaulta/models/models.dart';
import 'package:vaulta/state/vaulta_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Vaulta renders AuthScreen when logged out', (tester) async {
    final store = VaultaStore();
    await store.init();

    await tester.pumpWidget(VaultaApp(store: store));
    await tester.pumpAndSettle();

    expect(find.text('Vaulta'), findsOneWidget);
    expect(find.text('Sign In to Vaulta'), findsOneWidget);
    expect(find.text('Demo Citizen'), findsOneWidget);
    expect(find.text('Demo Admin'), findsOneWidget);
  });

  testWidgets('Demo citizen login navigates to MainShell dashboard',
      (tester) async {
    final store = VaultaStore();
    await store.init();

    await tester.pumpWidget(VaultaApp(store: store));
    await tester.pumpAndSettle();

    final err = await store.login(
      email: 'aarav@vaulta.local',
      password: 'vaulta123',
    );
    expect(err, isNull);
    await tester.pumpAndSettle();

    expect(find.text('Stored Documents'), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
  });

  test('Store supports registration, eligibility check, PIN, and checklist',
      () async {
    final store = VaultaStore();
    await store.init();

    // Register
    final regErr = await store.register(
      name: 'Priya Nair',
      email: 'priya@vaulta.local',
      password: 'password123',
    );
    expect(regErr, isNull);
    expect(store.currentUser?.name, 'Priya Nair');

    // PIN security
    await store.setPin('4321');
    expect(store.hasPin, isTrue);
    expect(store.verifyPin('0000'), isFalse);
    expect(store.verifyPin('4321'), isTrue);

    // Eligibility check
    final scholarship = store.services.firstWhere(
      (s) => s.id == 'sch_merit_scholarship',
    );
    final res = store.evaluateEligibility(
      service: scholarship,
      age: 20,
      annualIncome: 300000,
      occupation: 'Student',
    );
    expect(res.status, EligibilityStatus.eligible);

    // Document add
    final before = store.documents.length;
    await store.addDocument(
      VaultDocument(
        id: 'doc_test',
        title: 'Bank Passbook',
        category: DocumentCategory.financial,
        docNumber: 'SB123456',
        issuer: 'State Bank',
        fileName: 'passbook.pdf',
        fileExtension: 'pdf',
        fileSizeBytes: 12000,
        uploadedAt: DateTime.now(),
      ),
    );
    expect(store.documents.length, before + 1);
    expect(store.hasDocumentByTitle('Bank Passbook'), isTrue);

    // Checklist add + toggle
    final chkBefore = store.checklist.length;
    await store.addChecklistItem(title: 'Verify passbook copy');
    expect(store.checklist.length, chkBefore + 1);
    final added = store.checklist.first;
    await store.toggleChecklistItem(added.id);
    expect(store.checklist.first.isDone, isTrue);
  });
}
