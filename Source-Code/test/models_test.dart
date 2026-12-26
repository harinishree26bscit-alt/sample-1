import 'package:flutter_test/flutter_test.dart';
import 'package:vaulta/models/models.dart';

void main() {
  test('UserAccount JSON round-trip preserves profile fields', () {
    final original = UserAccount(
      id: 'u1',
      name: 'Riya Verma',
      email: 'riya@vaulta.local',
      passwordHash: 'hashed_pw',
      role: 'admin',
      phone: '+91 99999 00000',
      state: 'Tamil Nadu',
      city: 'Coimbatore',
      dob: '2001-03-10',
      occupation: 'Student',
      age: 25,
      annualIncome: 450000,
      socialCategory: 'OBC',
      householdSize: 5,
      createdAt: DateTime(2026, 12, 1),
    );

    final restored = UserAccount.fromJson(original.toJson());
    expect(restored.id, original.id);
    expect(restored.name, 'Riya Verma');
    expect(restored.isAdmin, isTrue);
    expect(restored.state, 'Tamil Nadu');
    expect(restored.annualIncome, 450000);
    expect(restored.householdSize, 5);
  });

  test('VaultDocument masking, size formatting, and expiry flags work', () {
    final expiring = VaultDocument(
      id: 'd1',
      title: 'Income Certificate',
      category: DocumentCategory.certificates,
      docNumber: 'INC-2026-9876',
      issuer: 'Revenue Office',
      fileName: 'income.pdf',
      fileExtension: 'pdf',
      fileSizeBytes: 2048,
      uploadedAt: DateTime.now(),
      expiryDate: DateTime.now().add(const Duration(days: 15)),
      tags: ['income', 'scholarship'],
    );

    expect(expiring.maskedNumber(), '•••• •••• 9876');
    expect(expiring.formattedSize(), '2.0 KB');
    expect(expiring.isExpired, isFalse);
    expect(expiring.expiresSoon, isTrue);

    final roundTrip = VaultDocument.fromJson(expiring.toJson());
    expect(roundTrip.category, DocumentCategory.certificates);
    expect(roundTrip.tags, ['income', 'scholarship']);
  });

  test('ApplicationStatus progression and serialization work', () {
    expect(ApplicationStatus.draft.next, ApplicationStatus.submitted);
    expect(ApplicationStatus.submitted.next, ApplicationStatus.underReview);
    expect(ApplicationStatus.underReview.next, ApplicationStatus.verification);
    expect(ApplicationStatus.verification.next, ApplicationStatus.approved);
    expect(ApplicationStatus.approved.next, isNull);

    final app = ApplicationRecord(
      id: 'a1',
      referenceNumber: 'VLT-2026-1234',
      serviceId: 'srv_id_renewal',
      serviceTitle: 'Digital Identity Update',
      applicantName: 'Riya Verma',
      applicantEmail: 'riya@vaulta.local',
      applicantPhone: '+91 99999 00000',
      state: 'Tamil Nadu',
      attachedDocs: const ['National ID Card'],
      status: ApplicationStatus.verification,
      submittedAt: DateTime(2026, 12, 10),
      updatedAt: DateTime(2026, 12, 12),
    );

    final restored = ApplicationRecord.fromJson(app.toJson());
    expect(restored.status, ApplicationStatus.verification);
    expect(restored.attachedDocs, ['National ID Card']);
  });

  test('ChecklistItem, LearningRecord, and SupportTicket JSON round-trips', () {
    final chk = ChecklistItem(
      id: 'c1',
      title: 'Scan ID',
      priority: 'High',
      isDone: true,
    );
    expect(ChecklistItem.fromJson(chk.toJson()).isDone, isTrue);

    final lr = LearningRecord(
      id: 'l1',
      topicId: 'top_digital_id',
      title: 'Digital Identity Safety',
      category: 'Digital Identity',
      completedAt: DateTime(2026, 12, 5),
      notes: 'Enabled PIN lock',
    );
    expect(LearningRecord.fromJson(lr.toJson()).notes, 'Enabled PIN lock');

    final tkt = SupportTicket(
      id: 't1',
      subject: 'Help with upload',
      category: 'Documents',
      message: 'File size question',
      status: 'Resolved',
      submittedBy: 'Riya Verma',
      adminReply: 'Max preview is 450 KB for images.',
      createdAt: DateTime(2026, 12, 8),
    );
    final tktCopy = SupportTicket.fromJson(tkt.toJson());
    expect(tktCopy.status, 'Resolved');
    expect(tktCopy.adminReply, 'Max preview is 450 KB for images.');
  });
}
