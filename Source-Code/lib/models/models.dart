import 'package:flutter/material.dart';

enum DocumentCategory {
  identity('Identity', Icons.badge_outlined, Color(0xFF2563EB)),
  education('Education', Icons.school_outlined, Color(0xFF7C3AED)),
  financial('Financial', Icons.account_balance_outlined, Color(0xFF059669)),
  property('Property', Icons.home_work_outlined, Color(0xFFD97706)),
  medical('Medical', Icons.medical_information_outlined, Color(0xFFDC2626)),
  employment('Employment', Icons.work_outline, Color(0xFF0F766E)),
  certificates('Certificates', Icons.verified_outlined, Color(0xFF0284C7)),
  other('Other', Icons.folder_outlined, Color(0xFF64748B));

  const DocumentCategory(this.label, this.icon, this.color);
  final String label;
  final IconData icon;
  final Color color;

  static DocumentCategory fromName(String? value) {
    return DocumentCategory.values.firstWhere(
      (e) => e.name == value,
      orElse: () => DocumentCategory.other,
    );
  }
}

enum ApplicationStatus {
  draft('Draft', Color(0xFF64748B)),
  submitted('Submitted', Color(0xFF2563EB)),
  underReview('Under Review', Color(0xFFD97706)),
  verification('Doc Verification', Color(0xFF7C3AED)),
  approved('Approved', Color(0xFF059669));

  const ApplicationStatus(this.label, this.color);
  final String label;
  final Color color;

  int get stepIndex => ApplicationStatus.values.indexOf(this);

  ApplicationStatus? get next {
    final idx = stepIndex + 1;
    if (idx < ApplicationStatus.values.length) {
      return ApplicationStatus.values[idx];
    }
    return null;
  }

  static ApplicationStatus fromName(String? value) {
    return ApplicationStatus.values.firstWhere(
      (e) => e.name == value,
      orElse: () => ApplicationStatus.submitted,
    );
  }
}

class UserAccount {
  final String id;
  final String name;
  final String email;
  final String passwordHash;
  final String role; // 'user' | 'admin'
  final String phone;
  final String state;
  final String city;
  final String dob;
  final String occupation;
  final int age;
  final int annualIncome; // INR
  final String socialCategory; // General, OBC, SC, ST, EWS
  final int householdSize;
  final DateTime createdAt;

  const UserAccount({
    required this.id,
    required this.name,
    required this.email,
    required this.passwordHash,
    this.role = 'user',
    this.phone = '',
    this.state = 'Karnataka',
    this.city = 'Bengaluru',
    this.dob = '2000-01-15',
    this.occupation = 'Student',
    this.age = 24,
    this.annualIncome = 240000,
    this.socialCategory = 'General',
    this.householdSize = 4,
    required this.createdAt,
  });

  bool get isAdmin => role == 'admin';

  UserAccount copyWith({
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
    String? passwordHash,
  }) {
    return UserAccount(
      id: id,
      name: name ?? this.name,
      email: email,
      passwordHash: passwordHash ?? this.passwordHash,
      role: role,
      phone: phone ?? this.phone,
      state: state ?? this.state,
      city: city ?? this.city,
      dob: dob ?? this.dob,
      occupation: occupation ?? this.occupation,
      age: age ?? this.age,
      annualIncome: annualIncome ?? this.annualIncome,
      socialCategory: socialCategory ?? this.socialCategory,
      householdSize: householdSize ?? this.householdSize,
      createdAt: createdAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'passwordHash': passwordHash,
        'role': role,
        'phone': phone,
        'state': state,
        'city': city,
        'dob': dob,
        'occupation': occupation,
        'age': age,
        'annualIncome': annualIncome,
        'socialCategory': socialCategory,
        'householdSize': householdSize,
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserAccount.fromJson(Map<String, dynamic> json) => UserAccount(
        id: json['id'] as String,
        name: json['name'] as String? ?? 'Citizen',
        email: json['email'] as String,
        passwordHash: json['passwordHash'] as String? ?? '',
        role: json['role'] as String? ?? 'user',
        phone: json['phone'] as String? ?? '',
        state: json['state'] as String? ?? 'Karnataka',
        city: json['city'] as String? ?? 'Bengaluru',
        dob: json['dob'] as String? ?? '2000-01-15',
        occupation: json['occupation'] as String? ?? 'Student',
        age: (json['age'] as num?)?.toInt() ?? 24,
        annualIncome: (json['annualIncome'] as num?)?.toInt() ?? 240000,
        socialCategory: json['socialCategory'] as String? ?? 'General',
        householdSize: (json['householdSize'] as num?)?.toInt() ?? 4,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

class VaultDocument {
  final String id;
  final String title;
  final DocumentCategory category;
  final String docNumber;
  final String issuer;
  final String fileName;
  final String fileExtension;
  final int fileSizeBytes;
  final DateTime uploadedAt;
  final DateTime? expiryDate;
  final bool isLocked;
  final bool isVerified;
  final List<String> tags;
  final String notes;
  final String? previewBase64; // Small image preview if available

  const VaultDocument({
    required this.id,
    required this.title,
    required this.category,
    required this.docNumber,
    required this.issuer,
    required this.fileName,
    required this.fileExtension,
    required this.fileSizeBytes,
    required this.uploadedAt,
    this.expiryDate,
    this.isLocked = false,
    this.isVerified = true,
    this.tags = const [],
    this.notes = '',
    this.previewBase64,
  });

  bool get isExpired =>
      expiryDate != null && expiryDate!.isBefore(DateTime.now());

  bool get expiresSoon {
    if (expiryDate == null || isExpired) return false;
    return expiryDate!.difference(DateTime.now()).inDays <= 60;
  }

  String maskedNumber() {
    if (docNumber.length <= 4) return docNumber;
    final tail = docNumber.substring(docNumber.length - 4);
    return '•••• •••• $tail';
  }

  String formattedSize() {
    if (fileSizeBytes < 1024) return '$fileSizeBytes B';
    if (fileSizeBytes < 1024 * 1024) {
      return '${(fileSizeBytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(fileSizeBytes / (1024 * 1024)).toStringAsFixed(2)} MB';
  }

  VaultDocument copyWith({
    String? title,
    DocumentCategory? category,
    String? docNumber,
    String? issuer,
    DateTime? expiryDate,
    bool? isLocked,
    bool? isVerified,
    List<String>? tags,
    String? notes,
  }) {
    return VaultDocument(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      docNumber: docNumber ?? this.docNumber,
      issuer: issuer ?? this.issuer,
      fileName: fileName,
      fileExtension: fileExtension,
      fileSizeBytes: fileSizeBytes,
      uploadedAt: uploadedAt,
      expiryDate: expiryDate ?? this.expiryDate,
      isLocked: isLocked ?? this.isLocked,
      isVerified: isVerified ?? this.isVerified,
      tags: tags ?? this.tags,
      notes: notes ?? this.notes,
      previewBase64: previewBase64,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category.name,
        'docNumber': docNumber,
        'issuer': issuer,
        'fileName': fileName,
        'fileExtension': fileExtension,
        'fileSizeBytes': fileSizeBytes,
        'uploadedAt': uploadedAt.toIso8601String(),
        'expiryDate': expiryDate?.toIso8601String(),
        'isLocked': isLocked,
        'isVerified': isVerified,
        'tags': tags,
        'notes': notes,
        'previewBase64': previewBase64,
      };

  factory VaultDocument.fromJson(Map<String, dynamic> json) => VaultDocument(
        id: json['id'] as String,
        title: json['title'] as String,
        category: DocumentCategory.fromName(json['category'] as String?),
        docNumber: json['docNumber'] as String? ?? '',
        issuer: json['issuer'] as String? ?? 'Issuing Authority',
        fileName: json['fileName'] as String? ?? 'document.pdf',
        fileExtension: json['fileExtension'] as String? ?? 'pdf',
        fileSizeBytes: (json['fileSizeBytes'] as num?)?.toInt() ?? 0,
        uploadedAt: DateTime.tryParse(json['uploadedAt'] as String? ?? '') ??
            DateTime.now(),
        expiryDate: json['expiryDate'] != null
            ? DateTime.tryParse(json['expiryDate'] as String)
            : null,
        isLocked: json['isLocked'] as bool? ?? false,
        isVerified: json['isVerified'] as bool? ?? true,
        tags: (json['tags'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        notes: json['notes'] as String? ?? '',
        previewBase64: json['previewBase64'] as String?,
      );
}

class GuidanceStep {
  final String title;
  final String description;
  final String tip;
  final String estimatedTime;

  const GuidanceStep({
    required this.title,
    required this.description,
    required this.tip,
    required this.estimatedTime,
  });
}

class GovService {
  final String id;
  final String title;
  final String department;
  final String category; // Identity, Education, Health, Housing, Employment, Finance
  final String summary;
  final String benefits;
  final String processingTime;
  final String fee;
  final String officialPortal;
  final int minAge;
  final int maxAge;
  final int maxIncome;
  final List<String> allowedOccupations; // empty means all
  final List<String> eligibilityPoints;
  final List<String> requiredDocs;
  final List<GuidanceStep> steps;
  final bool isScheme;
  final Color accent;
  final IconData icon;

  const GovService({
    required this.id,
    required this.title,
    required this.department,
    required this.category,
    required this.summary,
    required this.benefits,
    required this.processingTime,
    required this.fee,
    required this.officialPortal,
    this.minAge = 0,
    this.maxAge = 120,
    this.maxIncome = 100000000,
    this.allowedOccupations = const [],
    required this.eligibilityPoints,
    required this.requiredDocs,
    required this.steps,
    this.isScheme = false,
    required this.accent,
    required this.icon,
  });
}

class ApplicationRecord {
  final String id;
  final String referenceNumber;
  final String serviceId;
  final String serviceTitle;
  final String applicantName;
  final String applicantEmail;
  final String applicantPhone;
  final String state;
  final List<String> attachedDocs;
  final ApplicationStatus status;
  final DateTime submittedAt;
  final DateTime updatedAt;
  final String remarks;

  const ApplicationRecord({
    required this.id,
    required this.referenceNumber,
    required this.serviceId,
    required this.serviceTitle,
    required this.applicantName,
    required this.applicantEmail,
    required this.applicantPhone,
    required this.state,
    required this.attachedDocs,
    required this.status,
    required this.submittedAt,
    required this.updatedAt,
    this.remarks = 'Application received and queued for initial verification.',
  });

  ApplicationRecord copyWith({
    ApplicationStatus? status,
    DateTime? updatedAt,
    String? remarks,
  }) {
    return ApplicationRecord(
      id: id,
      referenceNumber: referenceNumber,
      serviceId: serviceId,
      serviceTitle: serviceTitle,
      applicantName: applicantName,
      applicantEmail: applicantEmail,
      applicantPhone: applicantPhone,
      state: state,
      attachedDocs: attachedDocs,
      status: status ?? this.status,
      submittedAt: submittedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      remarks: remarks ?? this.remarks,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'referenceNumber': referenceNumber,
        'serviceId': serviceId,
        'serviceTitle': serviceTitle,
        'applicantName': applicantName,
        'applicantEmail': applicantEmail,
        'applicantPhone': applicantPhone,
        'state': state,
        'attachedDocs': attachedDocs,
        'status': status.name,
        'submittedAt': submittedAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'remarks': remarks,
      };

  factory ApplicationRecord.fromJson(Map<String, dynamic> json) =>
      ApplicationRecord(
        id: json['id'] as String,
        referenceNumber: json['referenceNumber'] as String,
        serviceId: json['serviceId'] as String,
        serviceTitle: json['serviceTitle'] as String,
        applicantName: json['applicantName'] as String? ?? 'Applicant',
        applicantEmail: json['applicantEmail'] as String? ?? '',
        applicantPhone: json['applicantPhone'] as String? ?? '',
        state: json['state'] as String? ?? '',
        attachedDocs: (json['attachedDocs'] as List<dynamic>?)
                ?.map((e) => e.toString())
                .toList() ??
            const [],
        status: ApplicationStatus.fromName(json['status'] as String?),
        submittedAt: DateTime.tryParse(json['submittedAt'] as String? ?? '') ??
            DateTime.now(),
        updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ??
            DateTime.now(),
        remarks: json['remarks'] as String? ?? '',
      );
}

class ChecklistItem {
  final String id;
  final String title;
  final String category;
  final String priority; // High, Medium, Low
  final bool isDone;
  final DateTime? dueDate;
  final String? linkedServiceId;

  const ChecklistItem({
    required this.id,
    required this.title,
    this.category = 'General',
    this.priority = 'Medium',
    this.isDone = false,
    this.dueDate,
    this.linkedServiceId,
  });

  ChecklistItem copyWith({
    String? title,
    String? category,
    String? priority,
    bool? isDone,
    DateTime? dueDate,
  }) {
    return ChecklistItem(
      id: id,
      title: title ?? this.title,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      isDone: isDone ?? this.isDone,
      dueDate: dueDate ?? this.dueDate,
      linkedServiceId: linkedServiceId,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'category': category,
        'priority': priority,
        'isDone': isDone,
        'dueDate': dueDate?.toIso8601String(),
        'linkedServiceId': linkedServiceId,
      };

  factory ChecklistItem.fromJson(Map<String, dynamic> json) => ChecklistItem(
        id: json['id'] as String,
        title: json['title'] as String,
        category: json['category'] as String? ?? 'General',
        priority: json['priority'] as String? ?? 'Medium',
        isDone: json['isDone'] as bool? ?? false,
        dueDate: json['dueDate'] != null
            ? DateTime.tryParse(json['dueDate'] as String)
            : null,
        linkedServiceId: json['linkedServiceId'] as String?,
      );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final String type; // application, document, checklist, system, admin
  final DateTime createdAt;
  final bool isRead;

  const AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.type,
    required this.createdAt,
    this.isRead = false,
  });

  AppNotification copyWith({bool? isRead}) => AppNotification(
        id: id,
        title: title,
        body: body,
        type: type,
        createdAt: createdAt,
        isRead: isRead ?? this.isRead,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'body': body,
        'type': type,
        'createdAt': createdAt.toIso8601String(),
        'isRead': isRead,
      };

  factory AppNotification.fromJson(Map<String, dynamic> json) =>
      AppNotification(
        id: json['id'] as String,
        title: json['title'] as String,
        body: json['body'] as String,
        type: json['type'] as String? ?? 'system',
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
        isRead: json['isRead'] as bool? ?? false,
      );
}

class LearningTopic {
  final String id;
  final String title;
  final String category;
  final String duration;
  final String level;
  final String summary;
  final List<String> keyPoints;
  final Color color;
  final IconData icon;

  const LearningTopic({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    required this.level,
    required this.summary,
    required this.keyPoints,
    required this.color,
    required this.icon,
  });
}

class LearningRecord {
  final String id;
  final String topicId;
  final String title;
  final String category;
  final DateTime completedAt;
  final String notes;
  final bool isCustom;

  const LearningRecord({
    required this.id,
    required this.topicId,
    required this.title,
    required this.category,
    required this.completedAt,
    this.notes = '',
    this.isCustom = false,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'topicId': topicId,
        'title': title,
        'category': category,
        'completedAt': completedAt.toIso8601String(),
        'notes': notes,
        'isCustom': isCustom,
      };

  factory LearningRecord.fromJson(Map<String, dynamic> json) => LearningRecord(
        id: json['id'] as String,
        topicId: json['topicId'] as String? ?? '',
        title: json['title'] as String,
        category: json['category'] as String? ?? 'General',
        completedAt: DateTime.tryParse(json['completedAt'] as String? ?? '') ??
            DateTime.now(),
        notes: json['notes'] as String? ?? '',
        isCustom: json['isCustom'] as bool? ?? false,
      );
}

class FaqItem {
  final String category;
  final String question;
  final String answer;

  const FaqItem({
    required this.category,
    required this.question,
    required this.answer,
  });
}

class SupportTicket {
  final String id;
  final String subject;
  final String category;
  final String message;
  final String status; // Open, In Progress, Resolved
  final String submittedBy;
  final String? adminReply;
  final DateTime createdAt;

  const SupportTicket({
    required this.id,
    required this.subject,
    required this.category,
    required this.message,
    this.status = 'Open',
    required this.submittedBy,
    this.adminReply,
    required this.createdAt,
  });

  SupportTicket copyWith({String? status, String? adminReply}) => SupportTicket(
        id: id,
        subject: subject,
        category: category,
        message: message,
        status: status ?? this.status,
        submittedBy: submittedBy,
        adminReply: adminReply ?? this.adminReply,
        createdAt: createdAt,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'subject': subject,
        'category': category,
        'message': message,
        'status': status,
        'submittedBy': submittedBy,
        'adminReply': adminReply,
        'createdAt': createdAt.toIso8601String(),
      };

  factory SupportTicket.fromJson(Map<String, dynamic> json) => SupportTicket(
        id: json['id'] as String,
        subject: json['subject'] as String,
        category: json['category'] as String? ?? 'General',
        message: json['message'] as String,
        status: json['status'] as String? ?? 'Open',
        submittedBy: json['submittedBy'] as String? ?? 'Citizen',
        adminReply: json['adminReply'] as String?,
        createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}
