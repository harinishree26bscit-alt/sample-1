import 'dart:convert';
import 'package:crypto/crypto.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/seed_data.dart';
import '../models/models.dart';

class VaultaStore extends ChangeNotifier {
  static const _kThemeMode = 'vaulta_theme_mode';
  static const _kUsers = 'vaulta_users';
  static const _kCurrentUserId = 'vaulta_current_user_id';
  static const _kDocs = 'vaulta_documents';
  static const _kApps = 'vaulta_applications';
  static const _kChecklist = 'vaulta_checklist';
  static const _kNotifications = 'vaulta_notifications';
  static const _kLearningRecords = 'vaulta_learning_records';
  static const _kTickets = 'vaulta_support_tickets';
  static const _kBookmarks = 'vaulta_bookmarks';
  static const _kRecentSearches = 'vaulta_recent_searches';
  static const _kCompletedSteps = 'vaulta_completed_steps';
  static const _kPinHash = 'vaulta_pin_hash';
  static const _kMaskNumbers = 'vaulta_mask_numbers';
  static const _kLockSensitive = 'vaulta_lock_sensitive';
  static const _kWhatsappUrl = 'vaulta_whatsapp_url';

  static String hashSecret(String raw) {
    return sha256.convert(utf8.encode('vaulta_salt_v1:$raw')).toString();
  }

  SharedPreferences? _prefs;
  bool _initialized = false;
  bool get initialized => _initialized;

  ThemeMode _themeMode = ThemeMode.light;
  ThemeMode get themeMode => _themeMode;

  List<UserAccount> _users = [];
  List<UserAccount> get users => List.unmodifiable(_users);

  String? _currentUserId;
  UserAccount? get currentUser {
    if (_currentUserId == null) return null;
    try {
      return _users.firstWhere((u) => u.id == _currentUserId);
    } catch (_) {
      return null;
    }
  }

  bool get isLoggedIn => currentUser != null;

  List<VaultDocument> _documents = [];
  List<VaultDocument> get documents => List.unmodifiable(_documents);

  List<ApplicationRecord> _applications = [];
  List<ApplicationRecord> get applications => List.unmodifiable(_applications);

  List<ChecklistItem> _checklist = [];
  List<ChecklistItem> get checklist => List.unmodifiable(_checklist);

  List<AppNotification> _notifications = [];
  List<AppNotification> get notifications => List.unmodifiable(_notifications);

  List<LearningRecord> _learningRecords = [];
  List<LearningRecord> get learningRecords => List.unmodifiable(_learningRecords);

  List<SupportTicket> _tickets = [];
  List<SupportTicket> get tickets => List.unmodifiable(_tickets);

  Set<String> _bookmarks = {};
  Set<String> get bookmarks => Set.unmodifiable(_bookmarks);

  List<String> _recentSearches = [];
  List<String> get recentSearches => List.unmodifiable(_recentSearches);

  Set<String> _completedGuidanceSteps = {};
  Set<String> get completedGuidanceSteps =>
      Set.unmodifiable(_completedGuidanceSteps);

  String? _pinHash;
  bool get hasPin => _pinHash != null && _pinHash!.isNotEmpty;

  bool _vaultUnlocked = false;
  bool get vaultUnlocked => !hasPin || _vaultUnlocked;

  bool _maskDocNumbers = true;
  bool get maskDocNumbers => _maskDocNumbers;

  bool _lockSensitiveDocs = true;
  bool get lockSensitiveDocs => _lockSensitiveDocs;

  String _whatsappInviteUrl =
      'https://chat.whatsapp.com/ReplaceWithMentorInviteLink';
  String get whatsappInviteUrl => _whatsappInviteUrl;

  int get unreadNotificationCount =>
      _notifications.where((n) => !n.isRead).length;

  int get pendingChecklistCount => _checklist.where((c) => !c.isDone).length;

  int get expiringSoonCount =>
      _documents.where((d) => d.expiresSoon || d.isExpired).length;

  int get activeApplicationCount => _applications
      .where((a) => a.status != ApplicationStatus.approved)
      .length;

  List<GovService> get services => SeedData.services;
  List<LearningTopic> get learningTopics => SeedData.learningTopics;
  List<FaqItem> get faqs => SeedData.faqs;

  Future<void> init({bool seedIfEmpty = true}) async {
    _prefs = await SharedPreferences.getInstance();

    final themeStr = _prefs!.getString(_kThemeMode);
    if (themeStr == 'dark') {
      _themeMode = ThemeMode.dark;
    } else if (themeStr == 'system') {
      _themeMode = ThemeMode.system;
    } else {
      _themeMode = ThemeMode.light;
    }

    _users = _decodeList(
      _prefs!.getString(_kUsers),
      UserAccount.fromJson,
    );
    if (_users.isEmpty && seedIfEmpty) {
      _users = [
        UserAccount(
          id: 'usr_demo_citizen',
          name: 'Aarav Sharma',
          email: 'aarav@vaulta.local',
          passwordHash: hashSecret('vaulta123'),
          role: 'user',
          phone: '+91 98765 43210',
          state: 'Karnataka',
          city: 'Bengaluru',
          dob: '2002-05-14',
          occupation: 'Student',
          age: 24,
          annualIncome: 320000,
          socialCategory: 'General',
          householdSize: 4,
          createdAt: DateTime.now().subtract(const Duration(days: 60)),
        ),
        UserAccount(
          id: 'usr_demo_admin',
          name: 'Vaulta Admin',
          email: 'admin@vaulta.local',
          passwordHash: hashSecret('admin123'),
          role: 'admin',
          phone: '+91 90000 11111',
          state: 'Delhi',
          city: 'New Delhi',
          dob: '1992-08-20',
          occupation: 'Salaried',
          age: 34,
          annualIncome: 950000,
          socialCategory: 'General',
          householdSize: 3,
          createdAt: DateTime.now().subtract(const Duration(days: 120)),
        ),
      ];
    }

    _currentUserId = _prefs!.getString(_kCurrentUserId);

    _documents = _decodeList(_prefs!.getString(_kDocs), VaultDocument.fromJson);
    if (_documents.isEmpty && seedIfEmpty) {
      _documents = SeedData.demoDocuments();
    }

    _applications =
        _decodeList(_prefs!.getString(_kApps), ApplicationRecord.fromJson);
    if (_applications.isEmpty && seedIfEmpty) {
      _applications = SeedData.demoApplications();
    }

    _checklist =
        _decodeList(_prefs!.getString(_kChecklist), ChecklistItem.fromJson);
    if (_checklist.isEmpty && seedIfEmpty) {
      _checklist = SeedData.demoChecklist();
    }

    _notifications = _decodeList(
      _prefs!.getString(_kNotifications),
      AppNotification.fromJson,
    );
    if (_notifications.isEmpty && seedIfEmpty) {
      _notifications = SeedData.demoNotifications();
    }

    _learningRecords = _decodeList(
      _prefs!.getString(_kLearningRecords),
      LearningRecord.fromJson,
    );
    if (_learningRecords.isEmpty && seedIfEmpty) {
      _learningRecords = SeedData.demoLearningRecords();
    }

    _tickets =
        _decodeList(_prefs!.getString(_kTickets), SupportTicket.fromJson);
    if (_tickets.isEmpty && seedIfEmpty) {
      _tickets = SeedData.demoTickets();
    }

    _bookmarks = (_prefs!.getStringList(_kBookmarks) ?? []).toSet();
    _recentSearches = _prefs!.getStringList(_kRecentSearches) ??
        ['Scholarship', 'National ID', 'Income Certificate'];
    _completedGuidanceSteps =
        (_prefs!.getStringList(_kCompletedSteps) ?? []).toSet();

    _pinHash = _prefs!.getString(_kPinHash);
    _maskDocNumbers = _prefs!.getBool(_kMaskNumbers) ?? true;
    _lockSensitiveDocs = _prefs!.getBool(_kLockSensitive) ?? true;
    _whatsappInviteUrl =
        _prefs!.getString(_kWhatsappUrl) ?? _whatsappInviteUrl;

    _initialized = true;
    await _persistAll();
    notifyListeners();
  }

  List<T> _decodeList<T>(
    String? raw,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    if (raw == null || raw.isEmpty) return [];
    try {
      final list = jsonDecode(raw) as List<dynamic>;
      return list
          .whereType<Map<String, dynamic>>()
          .map(fromJson)
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> _persistAll() async {
    final p = _prefs;
    if (p == null) return;
    await p.setString(
      _kThemeMode,
      _themeMode == ThemeMode.dark ? 'dark' : 'light',
    );
    await p.setString(
      _kUsers,
      jsonEncode(_users.map((e) => e.toJson()).toList()),
    );
    if (_currentUserId != null) {
      await p.setString(_kCurrentUserId, _currentUserId!);
    } else {
      await p.remove(_kCurrentUserId);
    }
    await p.setString(
      _kDocs,
      jsonEncode(_documents.map((e) => e.toJson()).toList()),
    );
    await p.setString(
      _kApps,
      jsonEncode(_applications.map((e) => e.toJson()).toList()),
    );
    await p.setString(
      _kChecklist,
      jsonEncode(_checklist.map((e) => e.toJson()).toList()),
    );
    await p.setString(
      _kNotifications,
      jsonEncode(_notifications.map((e) => e.toJson()).toList()),
    );
    await p.setString(
      _kLearningRecords,
      jsonEncode(_learningRecords.map((e) => e.toJson()).toList()),
    );
    await p.setString(
      _kTickets,
      jsonEncode(_tickets.map((e) => e.toJson()).toList()),
    );
    await p.setStringList(_kBookmarks, _bookmarks.toList());
    await p.setStringList(_kRecentSearches, _recentSearches);
    await p.setStringList(_kCompletedSteps, _completedGuidanceSteps.toList());
    if (_pinHash != null && _pinHash!.isNotEmpty) {
      await p.setString(_kPinHash, _pinHash!);
    } else {
      await p.remove(_kPinHash);
    }
    await p.setBool(_kMaskNumbers, _maskDocNumbers);
    await p.setBool(_kLockSensitive, _lockSensitiveDocs);
    await p.setString(_kWhatsappUrl, _whatsappInviteUrl);
  }

  // Theme
  Future<void> toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
    await _persistAll();
  }

  // Auth (#1)
  Future<String?> register({
    required String name,
    required String email,
    required String password,
    String phone = '',
    String role = 'user',
  }) async {
    final normalized = email.trim().toLowerCase();
    if (_users.any((u) => u.email.toLowerCase() == normalized)) {
      return 'An account with this email already exists.';
    }
    final user = UserAccount(
      id: 'usr_${DateTime.now().millisecondsSinceEpoch}',
      name: name.trim(),
      email: normalized,
      passwordHash: hashSecret(password),
      role: role,
      phone: phone.trim(),
      createdAt: DateTime.now(),
    );
    _users = [..._users, user];
    _currentUserId = user.id;
    _vaultUnlocked = false;
    _addNotificationInternal(
      title: 'Account Created',
      body: 'Welcome ${user.name}! Your offline Vaulta profile is ready.',
      type: 'system',
    );
    notifyListeners();
    await _persistAll();
    return null;
  }

  Future<String?> login({
    required String email,
    required String password,
  }) async {
    final normalized = email.trim().toLowerCase();
    final idx = _users.indexWhere((u) => u.email.toLowerCase() == normalized);
    if (idx == -1) return 'No account found with this email.';
    if (_users[idx].passwordHash != hashSecret(password)) {
      return 'Incorrect password. Please try again.';
    }
    _currentUserId = _users[idx].id;
    _vaultUnlocked = false;
    notifyListeners();
    await _persistAll();
    return null;
  }

  Future<void> logout() async {
    _currentUserId = null;
    _vaultUnlocked = false;
    notifyListeners();
    await _persistAll();
  }

  // Profile (#21)
  Future<void> updateProfile({
    String? name,
    String? phone,
    String? state,
    String? city,
    String? dob,
    String? occupation,
    int? age,
    int? annualIncome,
    String? socialCategory,
    int? householdSize,
  }) async {
    final cur = currentUser;
    if (cur == null) return;
    final updated = cur.copyWith(
      name: name,
      phone: phone,
      state: state,
      city: city,
      dob: dob,
      occupation: occupation,
      age: age,
      annualIncome: annualIncome,
      socialCategory: socialCategory,
      householdSize: householdSize,
    );
    _users = _users.map((u) => u.id == cur.id ? updated : u).toList();
    notifyListeners();
    await _persistAll();
  }

  // Documents (#4, #5, #10, #11)
  bool hasDocumentByTitle(String requiredName) {
    final target = requiredName.trim().toLowerCase();
    return _documents.any(
      (d) =>
          d.title.toLowerCase().contains(target) ||
          target.contains(d.title.toLowerCase()) ||
          d.tags.any((t) => target.contains(t.toLowerCase())),
    );
  }

  Future<void> addDocument(VaultDocument doc) async {
    _documents = [doc, ..._documents];
    _addNotificationInternal(
      title: 'Document Added to Vault',
      body: '${doc.title} (${doc.category.label}) saved securely.',
      type: 'document',
    );
    notifyListeners();
    await _persistAll();
  }

  Future<void> toggleDocumentLock(String docId) async {
    _documents = _documents
        .map((d) => d.id == docId ? d.copyWith(isLocked: !d.isLocked) : d)
        .toList();
    notifyListeners();
    await _persistAll();
  }

  Future<void> deleteDocument(String docId) async {
    _documents = _documents.where((d) => d.id != docId).toList();
    notifyListeners();
    await _persistAll();
  }

  // Document Security (#22)
  Future<void> setPin(String pin) async {
    _pinHash = hashSecret(pin);
    _vaultUnlocked = true;
    notifyListeners();
    await _persistAll();
  }

  bool verifyPin(String pin) {
    if (!hasPin) return true;
    final ok = _pinHash == hashSecret(pin);
    if (ok) {
      _vaultUnlocked = true;
      notifyListeners();
    }
    return ok;
  }

  void lockVaultNow() {
    _vaultUnlocked = false;
    notifyListeners();
  }

  Future<void> removePin() async {
    _pinHash = null;
    _vaultUnlocked = true;
    notifyListeners();
    await _persistAll();
  }

  Future<void> setMaskDocNumbers(bool value) async {
    _maskDocNumbers = value;
    notifyListeners();
    await _persistAll();
  }

  Future<void> setLockSensitiveDocs(bool value) async {
    _lockSensitiveDocs = value;
    notifyListeners();
    await _persistAll();
  }

  // Bookmarks & Search (#3, #9, #16)
  Future<void> toggleBookmark(String serviceId) async {
    if (_bookmarks.contains(serviceId)) {
      _bookmarks = {..._bookmarks}..remove(serviceId);
    } else {
      _bookmarks = {..._bookmarks, serviceId};
    }
    notifyListeners();
    await _persistAll();
  }

  Future<void> addRecentSearch(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) return;
    _recentSearches = [
      trimmed,
      ..._recentSearches.where((q) => q.toLowerCase() != trimmed.toLowerCase()),
    ].take(8).toList();
    notifyListeners();
    await _persistAll();
  }

  Future<void> clearRecentSearches() async {
    _recentSearches = [];
    notifyListeners();
    await _persistAll();
  }

  // Guidance (#8)
  String _stepKey(String serviceId, int index) => '${serviceId}_$index';

  bool isStepCompleted(String serviceId, int index) =>
      _completedGuidanceSteps.contains(_stepKey(serviceId, index));

  Future<void> toggleGuidanceStep(String serviceId, int index) async {
    final key = _stepKey(serviceId, index);
    if (_completedGuidanceSteps.contains(key)) {
      _completedGuidanceSteps = {..._completedGuidanceSteps}..remove(key);
    } else {
      _completedGuidanceSteps = {..._completedGuidanceSteps, key};
    }
    notifyListeners();
    await _persistAll();
  }

  // Eligibility check helper (#6)
  EligibilityResult evaluateEligibility({
    required GovService service,
    required int age,
    required int annualIncome,
    required String occupation,
  }) {
    final reasons = <String>[];
    var passed = 0;
    var total = 3;

    if (age >= service.minAge && age <= service.maxAge) {
      passed++;
      reasons.add('Age requirement met ($age yrs)');
    } else {
      reasons.add(
          'Age must be between ${service.minAge} and ${service.maxAge} yrs');
    }

    if (annualIncome <= service.maxIncome) {
      passed++;
      reasons.add('Income within limit');
    } else {
      reasons.add('Income exceeds ₹${_formatInr(service.maxIncome)} limit');
    }

    if (service.allowedOccupations.isEmpty ||
        service.allowedOccupations.contains(occupation)) {
      passed++;
      reasons.add('Occupation eligible ($occupation)');
    } else {
      reasons.add(
          'Requires: ${service.allowedOccupations.join(", ")}');
    }

    final status = passed == total
        ? EligibilityStatus.eligible
        : (passed >= 2
            ? EligibilityStatus.partial
            : EligibilityStatus.notEligible);

    return EligibilityResult(
      service: service,
      status: status,
      matchedCount: passed,
      totalCount: total,
      reasons: reasons,
    );
  }

  String _formatInr(int value) {
    final str = value.toString();
    if (str.length <= 3) return str;
    return '${str.substring(0, str.length - 3)},${str.substring(str.length - 3)}';
  }

  // Applications (#12, #13, #23)
  Future<ApplicationRecord> submitApplication({
    required GovService service,
    required String applicantName,
    required String applicantEmail,
    required String applicantPhone,
    required String state,
    required List<String> attachedDocs,
  }) async {
    final seq = 1100 + _applications.length * 7;
    final ref = 'VLT-2026-$seq';
    final now = DateTime.now();
    final record = ApplicationRecord(
      id: 'app_${now.millisecondsSinceEpoch}',
      referenceNumber: ref,
      serviceId: service.id,
      serviceTitle: service.title,
      applicantName: applicantName,
      applicantEmail: applicantEmail,
      applicantPhone: applicantPhone,
      state: state,
      attachedDocs: attachedDocs,
      status: ApplicationStatus.submitted,
      submittedAt: now,
      updatedAt: now,
      remarks: 'Application submitted with ${attachedDocs.length} attached document(s).',
    );
    _applications = [record, ..._applications];
    _addNotificationInternal(
      title: 'Application Submitted',
      body: '${service.title} ($ref) is now in your Progress Tracker.',
      type: 'application',
    );
    notifyListeners();
    await _persistAll();
    return record;
  }

  Future<void> updateApplicationStatus({
    required String applicationId,
    required ApplicationStatus newStatus,
    String? remarks,
  }) async {
    String? title;
    String? ref;
    _applications = _applications.map((a) {
      if (a.id == applicationId) {
        title = a.serviceTitle;
        ref = a.referenceNumber;
        return a.copyWith(
          status: newStatus,
          updatedAt: DateTime.now(),
          remarks: remarks ?? 'Status updated to ${newStatus.label}.',
        );
      }
      return a;
    }).toList();
    if (title != null) {
      _addNotificationInternal(
        title: 'Status Updated: ${newStatus.label}',
        body: '$title ($ref) moved to ${newStatus.label}.',
        type: 'application',
      );
    }
    notifyListeners();
    await _persistAll();
  }

  // Checklist (#14)
  Future<void> addChecklistItem({
    required String title,
    String category = 'General',
    String priority = 'Medium',
    DateTime? dueDate,
    String? linkedServiceId,
  }) async {
    final item = ChecklistItem(
      id: 'chk_${DateTime.now().millisecondsSinceEpoch}',
      title: title.trim(),
      category: category,
      priority: priority,
      dueDate: dueDate,
      linkedServiceId: linkedServiceId,
    );
    _checklist = [item, ..._checklist];
    notifyListeners();
    await _persistAll();
  }

  Future<void> toggleChecklistItem(String id) async {
    _checklist = _checklist
        .map((c) => c.id == id ? c.copyWith(isDone: !c.isDone) : c)
        .toList();
    notifyListeners();
    await _persistAll();
  }

  Future<void> deleteChecklistItem(String id) async {
    _checklist = _checklist.where((c) => c.id != id).toList();
    notifyListeners();
    await _persistAll();
  }

  // Notifications (#15)
  void _addNotificationInternal({
    required String title,
    required String body,
    required String type,
  }) {
    _notifications = [
      AppNotification(
        id: 'ntf_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        body: body,
        type: type,
        createdAt: DateTime.now(),
      ),
      ..._notifications,
    ];
  }

  Future<void> broadcastAnnouncement({
    required String title,
    required String body,
  }) async {
    _addNotificationInternal(title: title, body: body, type: 'admin');
    notifyListeners();
    await _persistAll();
  }

  Future<void> markNotificationRead(String id) async {
    _notifications = _notifications
        .map((n) => n.id == id ? n.copyWith(isRead: true) : n)
        .toList();
    notifyListeners();
    await _persistAll();
  }

  Future<void> markAllNotificationsRead() async {
    _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
    notifyListeners();
    await _persistAll();
  }

  Future<void> clearNotifications() async {
    _notifications = [];
    notifyListeners();
    await _persistAll();
  }

  // Learning Records (#17, #18)
  bool isTopicCompleted(String topicId) =>
      _learningRecords.any((r) => r.topicId == topicId);

  Future<void> markTopicCompleted(LearningTopic topic, {String notes = ''}) async {
    if (isTopicCompleted(topic.id)) return;
    final rec = LearningRecord(
      id: 'lr_${DateTime.now().millisecondsSinceEpoch}',
      topicId: topic.id,
      title: topic.title,
      category: topic.category,
      completedAt: DateTime.now(),
      notes: notes,
    );
    _learningRecords = [rec, ..._learningRecords];
    _addNotificationInternal(
      title: 'Guide Completed',
      body: 'Logged "${topic.title}" in your Learning Records.',
      type: 'system',
    );
    notifyListeners();
    await _persistAll();
  }

  Future<void> addCustomLearningRecord({
    required String title,
    required String category,
    String notes = '',
  }) async {
    final rec = LearningRecord(
      id: 'lr_${DateTime.now().millisecondsSinceEpoch}',
      topicId: 'custom',
      title: title.trim(),
      category: category,
      completedAt: DateTime.now(),
      notes: notes.trim(),
      isCustom: true,
    );
    _learningRecords = [rec, ..._learningRecords];
    notifyListeners();
    await _persistAll();
  }

  Future<void> deleteLearningRecord(String id) async {
    _learningRecords = _learningRecords.where((r) => r.id != id).toList();
    notifyListeners();
    await _persistAll();
  }

  // Support Tickets (#20, #23)
  Future<void> submitSupportTicket({
    required String subject,
    required String category,
    required String message,
  }) async {
    final ticket = SupportTicket(
      id: 'tkt_${DateTime.now().millisecondsSinceEpoch.toString().substring(7)}',
      subject: subject.trim(),
      category: category,
      message: message.trim(),
      submittedBy: currentUser?.name ?? 'Citizen',
      createdAt: DateTime.now(),
    );
    _tickets = [ticket, ..._tickets];
    _addNotificationInternal(
      title: 'Support Ticket Submitted',
      body: 'We logged "$subject" (#${ticket.id}).',
      type: 'system',
    );
    notifyListeners();
    await _persistAll();
  }

  Future<void> resolveSupportTicket({
    required String ticketId,
    required String status,
    String? adminReply,
  }) async {
    _tickets = _tickets
        .map((t) => t.id == ticketId
            ? t.copyWith(status: status, adminReply: adminReply)
            : t)
        .toList();
    notifyListeners();
    await _persistAll();
  }

  // Mentor WhatsApp Group (#24)
  Future<void> updateWhatsappInviteUrl(String url) async {
    _whatsappInviteUrl = url.trim();
    notifyListeners();
    await _persistAll();
  }

  // Reset demo data
  Future<void> resetDemoData() async {
    _documents = SeedData.demoDocuments();
    _applications = SeedData.demoApplications();
    _checklist = SeedData.demoChecklist();
    _notifications = SeedData.demoNotifications();
    _learningRecords = SeedData.demoLearningRecords();
    _tickets = SeedData.demoTickets();
    _bookmarks = {};
    _completedGuidanceSteps = {};
    notifyListeners();
    await _persistAll();
  }
}

enum EligibilityStatus { eligible, partial, notEligible }

class EligibilityResult {
  final GovService service;
  final EligibilityStatus status;
  final int matchedCount;
  final int totalCount;
  final List<String> reasons;

  const EligibilityResult({
    required this.service,
    required this.status,
    required this.matchedCount,
    required this.totalCount,
    required this.reasons,
  });
}

class VaultaScope extends InheritedNotifier<VaultaStore> {
  const VaultaScope({
    super.key,
    required VaultaStore store,
    required super.child,
  }) : super(notifier: store);

  static VaultaStore of(BuildContext context) {
    final scope = context.dependOnInheritedWidgetOfExactType<VaultaScope>();
    assert(scope != null, 'VaultaScope not found in widget tree');
    return scope!.notifier!;
  }
}
