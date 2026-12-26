import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:vaulta/models/models.dart';
import 'package:vaulta/state/vaulta_store.dart';

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test('Bookmarks, recent searches, and guidance steps persist in store',
      () async {
    final store = VaultaStore();
    await store.init();

    await store.toggleBookmark('sch_merit_scholarship');
    expect(store.bookmarks.contains('sch_merit_scholarship'), isTrue);
    await store.toggleBookmark('sch_merit_scholarship');
    expect(store.bookmarks.contains('sch_merit_scholarship'), isFalse);

    await store.addRecentSearch('Passport');
    expect(store.recentSearches.first, 'Passport');
    await store.clearRecentSearches();
    expect(store.recentSearches, isEmpty);

    await store.toggleGuidanceStep('srv_id_renewal', 0);
    expect(store.isStepCompleted('srv_id_renewal', 0), isTrue);
    await store.toggleGuidanceStep('srv_id_renewal', 0);
    expect(store.isStepCompleted('srv_id_renewal', 0), isFalse);
  });

  test('Application submission emits notification and advances status',
      () async {
    final store = VaultaStore();
    await store.init();
    final service = store.services.first;
    final appsBefore = store.applications.length;
    final notifBefore = store.notifications.length;

    final created = await store.submitApplication(
      service: service,
      applicantName: 'Aarav Sharma',
      applicantEmail: 'aarav@vaulta.local',
      applicantPhone: '+91 98765 43210',
      state: 'Karnataka',
      attachedDocs: const ['National ID Card'],
    );

    expect(store.applications.length, appsBefore + 1);
    expect(created.referenceNumber, startsWith('VLT-2026-'));
    expect(store.notifications.length, notifBefore + 1);

    await store.updateApplicationStatus(
      applicationId: created.id,
      newStatus: ApplicationStatus.approved,
    );
    final updated =
        store.applications.firstWhere((a) => a.id == created.id);
    expect(updated.status, ApplicationStatus.approved);
  });

  test('Learning records, support tickets, admin broadcast, and reset work',
      () async {
    final store = VaultaStore();
    await store.init();

    await store.addCustomLearningRecord(
      title: 'Civic Portal Workshop',
      category: 'Education',
      notes: 'Learned scholarship deadlines',
    );
    expect(
      store.learningRecords.any((r) => r.title == 'Civic Portal Workshop'),
      isTrue,
    );

    await store.submitSupportTicket(
      subject: 'Unable to open PDF',
      category: 'Documents',
      message: 'Preview card shows metadata only',
    );
    final ticket = store.tickets.first;
    await store.resolveSupportTicket(
      ticketId: ticket.id,
      status: 'Resolved',
      adminReply: 'PDF metadata preview is expected offline.',
    );
    expect(store.tickets.first.status, 'Resolved');

    await store.broadcastAnnouncement(
      title: 'Scholarship Window Open',
      body: 'Submit forms before month end.',
    );
    expect(store.notifications.first.type, 'admin');

    await store.markAllNotificationsRead();
    expect(store.unreadNotificationCount, 0);

    await store.updateWhatsappInviteUrl('https://chat.whatsapp.com/TestGroup');
    expect(store.whatsappInviteUrl, 'https://chat.whatsapp.com/TestGroup');

    await store.resetDemoData();
    expect(store.documents, isNotEmpty);
    expect(store.applications, isNotEmpty);
  });
}
