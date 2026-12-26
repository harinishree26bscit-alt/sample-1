import 'package:flutter/material.dart';
import '../models/models.dart';

class SeedData {
  static const List<GovService> services = [
    GovService(
      id: 'srv_id_renewal',
      title: 'Digital Identity Update',
      department: 'National Identity Authority',
      category: 'Identity',
      summary:
          'Update your residential address, mobile number, or photograph on your primary citizen identity record seamlessly.',
      benefits: 'Verified digital ID valid across banking, telecom, and public portals.',
      processingTime: '5–10 working days',
      fee: 'Free online / ₹50 center fee',
      officialPortal: 'https://myaadhaar.uidai.gov.in',
      eligibilityPoints: [
        'Must be a resident citizen with an active identity number',
        'Valid proof of address or identity document uploaded',
        'Registered mobile number active for OTP verification',
      ],
      requiredDocs: [
        'National ID Card',
        'Address Proof',
        'Passport Photo',
      ],
      steps: [
        GuidanceStep(
          title: 'Prepare Supporting Proof',
          description: 'Ensure your Address Proof and National ID Card are clearly scanned and stored in Vaulta.',
          tip: 'PDF or sharp JPG under 2 MB reduces rejection risk.',
          estimatedTime: '5 mins',
        ),
        GuidanceStep(
          title: 'Verify Applicant Profile',
          description: 'Cross-check spelling of full name, date of birth, and pin code before submitting.',
          tip: 'Even minor mismatches delay approval.',
          estimatedTime: '3 mins',
        ),
        GuidanceStep(
          title: 'Submit Request & Save Receipt',
          description: 'Submit the update request and record the tracking reference number in Progress Tracker.',
          tip: 'Keep the acknowledgement slip until verification completes.',
          estimatedTime: '4 mins',
        ),
      ],
      accent: Color(0xFF2563EB),
      icon: Icons.badge_outlined,
    ),
    GovService(
      id: 'sch_merit_scholarship',
      title: 'National Merit Scholarship',
      department: 'Ministry of Education',
      category: 'Education',
      isScheme: true,
      summary:
          'Financial grant supporting college and higher secondary students from low and middle income families.',
      benefits: 'Up to ₹50,000 per academic year directly to the student bank account.',
      processingTime: '3–6 weeks',
      fee: 'Free',
      officialPortal: 'https://scholarships.gov.in',
      minAge: 16,
      maxAge: 30,
      maxIncome: 600000,
      allowedOccupations: ['Student'],
      eligibilityPoints: [
        'Age between 16 and 30 years',
        'Currently enrolled as a Student',
        'Annual family income below ₹6,00,000',
        'Minimum 60% marks in last qualifying exam',
      ],
      requiredDocs: [
        'National ID Card',
        'Income Certificate',
        'Academic Marksheet',
        'Bank Passbook',
      ],
      steps: [
        GuidanceStep(
          title: 'Check Income & Academic Criteria',
          description: 'Confirm your annual family income is within ₹6 lakh and latest marksheet meets cutoff.',
          tip: 'Income certificates usually remain valid for 1 year.',
          estimatedTime: '5 mins',
        ),
        GuidanceStep(
          title: 'Attach Verified Vault Docs',
          description: 'Upload your Marksheet, Income Certificate, and Bank Passbook matching applicant name.',
          tip: 'Ensure bank account is active and seeded with your ID.',
          estimatedTime: '10 mins',
        ),
        GuidanceStep(
          title: 'Institute Verification',
          description: 'After submission, notify your college nodal officer to approve the digital record.',
          tip: 'Follow up after 5 working days if still Under Review.',
          estimatedTime: '2 mins',
        ),
      ],
      accent: Color(0xFF7C3AED),
      icon: Icons.school_outlined,
    ),
    GovService(
      id: 'sch_health_shield',
      title: 'Family Health Shield Scheme',
      department: 'Public Health Mission',
      category: 'Health',
      isScheme: true,
      summary:
          'Cashless secondary and tertiary hospitalization coverage for eligible households across empanelled hospitals.',
      benefits: 'Up to ₹5,00,000 annual cashless health cover per family.',
      processingTime: '7–14 working days',
      fee: 'Free',
      officialPortal: 'https://pmjay.gov.in',
      maxIncome: 500000,
      eligibilityPoints: [
        'Annual household income below ₹5,00,000',
        'Valid family identity and address verification',
        'No existing government employee medical reimbursement',
      ],
      requiredDocs: [
        'National ID Card',
        'Income Certificate',
        'Address Proof',
        'Health Insurance Card',
      ],
      steps: [
        GuidanceStep(
          title: 'Confirm Family Eligibility',
          description: 'Run the Eligibility Checker with your updated household size and annual income.',
          tip: 'Keep all family member details handy.',
          estimatedTime: '4 mins',
        ),
        GuidanceStep(
          title: 'Upload Proof & Enroll',
          description: 'Submit applicant and address proofs to generate your digital health beneficiary card.',
          tip: 'Store the generated health card inside Vaulta Medical folder.',
          estimatedTime: '8 mins',
        ),
        GuidanceStep(
          title: 'Download e-Card',
          description: 'Once approved, download and lock your e-card for quick hospital access.',
          tip: 'Enable PIN lock in Document Security.',
          estimatedTime: '3 mins',
        ),
      ],
      accent: Color(0xFFDC2626),
      icon: Icons.health_and_safety_outlined,
    ),
    GovService(
      id: 'sch_housing_assist',
      title: 'First-Home Housing Subsidy',
      department: 'Urban Housing Department',
      category: 'Housing',
      isScheme: true,
      summary:
          'Interest subsidy scheme making first home ownership more affordable for salaried, self-employed, and EWS families.',
      benefits: 'Interest subsidy up to 6.5% on eligible home loan amounts.',
      processingTime: '4–8 weeks',
      fee: 'Free application',
      officialPortal: 'https://pmaymis.gov.in',
      minAge: 21,
      maxAge: 65,
      maxIncome: 1200000,
      allowedOccupations: ['Salaried', 'Self-Employed', 'Farmer'],
      eligibilityPoints: [
        'Applicant age between 21 and 65 years',
        'Annual household income up to ₹12,00,000',
        'Must not already own a permanent house in any city',
      ],
      requiredDocs: [
        'National ID Card',
        'PAN Card',
        'Income Certificate',
        'Bank Passbook',
        'Address Proof',
      ],
      steps: [
        GuidanceStep(
          title: 'Assess Household Income Slab',
          description: 'Check eligibility slab (EWS, LIG, or MIG) using your combined household income.',
          tip: 'Use latest ITR or certified income slip.',
          estimatedTime: '5 mins',
        ),
        GuidanceStep(
          title: 'Compile Financial & Property Docs',
          description: 'Ensure PAN, Bank Passbook, and Income Certificate are ready in your Vault.',
          tip: 'Keep property agreement drafts in the Property folder.',
          estimatedTime: '12 mins',
        ),
        GuidanceStep(
          title: 'Submit & Track Subsidy Approval',
          description: 'Track progress across verification stages inside Vaulta Progress Tracker.',
          tip: 'Subsidy credits typically follow bank loan disbursement.',
          estimatedTime: '5 mins',
        ),
      ],
      accent: Color(0xFFD97706),
      icon: Icons.home_work_outlined,
    ),
    GovService(
      id: 'srv_income_cert',
      title: 'Income Certificate Application',
      department: 'State Revenue Department',
      category: 'Finance',
      summary:
          'Official revenue certificate verifying annual family income for scholarships, housing, and welfare subsidies.',
      benefits: 'Recognized statewide for education, health, and fee-waiver schemes.',
      processingTime: '7–15 working days',
      fee: '₹25 nominal fee',
      officialPortal: 'https://services.india.gov.in',
      eligibilityPoints: [
        'Resident of the issuing state/district',
        'Supporting salary slip, ITR, or self-declaration available',
      ],
      requiredDocs: [
        'National ID Card',
        'Address Proof',
        'Passport Photo',
        'Bank Passbook',
      ],
      steps: [
        GuidanceStep(
          title: 'Verify Address & Resident Details',
          description: 'Make sure your current district and ward match your Address Proof.',
          tip: 'Wrong taluk selection is a common cause of return.',
          estimatedTime: '4 mins',
        ),
        GuidanceStep(
          title: 'Declare Family Income',
          description: 'Enter combined annual income from all earning household members.',
          tip: 'Attach supporting bank statement if self-employed.',
          estimatedTime: '6 mins',
        ),
        GuidanceStep(
          title: 'Save Approved Certificate',
          description: 'Store the signed PDF in Vaulta Financial category with its expiry date.',
          tip: 'Set a reminder 30 days before expiry.',
          estimatedTime: '3 mins',
        ),
      ],
      accent: Color(0xFF059669),
      icon: Icons.receipt_long_outlined,
    ),
    GovService(
      id: 'sch_youth_skill',
      title: 'Youth Skill & Career Grant',
      department: 'Skill Development Council',
      category: 'Employment',
      isScheme: true,
      summary:
          'Free industry-aligned certification courses plus placement assistance for students and early-career job seekers.',
      benefits: 'Free training, nationally recognized certificate & stipend up to ₹8,000.',
      processingTime: '10–15 working days',
      fee: 'Free',
      officialPortal: 'https://www.skillindiadigital.gov.in',
      minAge: 18,
      maxAge: 35,
      allowedOccupations: ['Student', 'Job Seeker', 'Self-Employed'],
      eligibilityPoints: [
        'Age between 18 and 35 years',
        'Open to Students, Job Seekers, and Self-Employed youth',
        'Minimum high school completion certificate',
      ],
      requiredDocs: [
        'National ID Card',
        'Academic Marksheet',
        'Passport Photo',
      ],
      steps: [
        GuidanceStep(
          title: 'Pick Your Skill Track',
          description: 'Select technology, healthcare, green energy, or retail certification paths.',
          tip: 'Complete related Learning Topics inside Vaulta first.',
          estimatedTime: '5 mins',
        ),
        GuidanceStep(
          title: 'Attach Education Proof',
          description: 'Verify your latest Academic Marksheet and ID inside Required Documents.',
          tip: 'Ensure name matches across certificates.',
          estimatedTime: '4 mins',
        ),
        GuidanceStep(
          title: 'Confirm Batch Allocation',
          description: 'Watch Notifications for training center schedule and mentor WhatsApp updates.',
          tip: 'Join the Mentor WhatsApp Group for peer guidance.',
          estimatedTime: '2 mins',
        ),
      ],
      accent: Color(0xFF0F766E),
      icon: Icons.work_outline,
    ),
    GovService(
      id: 'srv_passport_guide',
      title: 'Passport Fresh / Renewal',
      department: 'Passport Seva Portal',
      category: 'Identity',
      summary:
          'Prepare documents, verify eligibility, and track your fresh passport or renewal application workflow.',
      benefits: 'International travel identity document with 10-year adult validity.',
      processingTime: '14–30 working days',
      fee: '₹1,500 standard',
      officialPortal: 'https://www.passportindia.gov.in',
      minAge: 18,
      eligibilityPoints: [
        'Adult citizen (18+ for standard 10-year booklet)',
        'Consistent name and DOB across identity and address proofs',
        'Clear police verification address details',
      ],
      requiredDocs: [
        'National ID Card',
        'PAN Card',
        'Address Proof',
        'Academic Marksheet',
      ],
      steps: [
        GuidanceStep(
          title: 'Audit Document Consistency',
          description: 'Verify your name, parent names, and DOB match identically across ID, PAN, and Marksheet.',
          tip: 'Keep originals ready for the appointment day.',
          estimatedTime: '6 mins',
        ),
        GuidanceStep(
          title: 'Book Center Slot',
          description: 'Submit the form and pick an available morning slot at your nearest Passport Seva Kendra.',
          tip: 'Arrive 20 minutes early with Vaulta checklist ticked.',
          estimatedTime: '5 mins',
        ),
        GuidanceStep(
          title: 'Track Police Verification',
          description: 'Update status inside Progress Tracker after biometric & verification visits.',
          tip: 'Keep Address Proof handy when verification officer calls.',
          estimatedTime: '3 mins',
        ),
      ],
      accent: Color(0xFF0284C7),
      icon: Icons.flight_takeoff_outlined,
    ),
    GovService(
      id: 'sch_micro_enterprise',
      title: 'Micro Enterprise Starter Loan',
      department: 'Small Business Support Board',
      category: 'Finance',
      isScheme: true,
      summary:
          'Collateral-free working capital support for budding entrepreneurs, artisans, and local small businesses.',
      benefits: 'Low-interest starter loans up to ₹10,00,000 without property collateral.',
      processingTime: '2–4 weeks',
      fee: 'Zero processing fee',
      officialPortal: 'https://www.mudra.org.in',
      minAge: 18,
      maxAge: 65,
      allowedOccupations: ['Self-Employed', 'Business Owner', 'Farmer'],
      eligibilityPoints: [
        'Age between 18 and 65 years',
        'Non-corporate micro or small business plan',
        'Self-Employed, Business Owner, or Farmer applicant',
      ],
      requiredDocs: [
        'National ID Card',
        'PAN Card',
        'Bank Passbook',
        'Address Proof',
      ],
      steps: [
        GuidanceStep(
          title: 'Outline Business Plan',
          description: 'Prepare a 1-page summary covering product, monthly costs, and projected revenue.',
          tip: 'Review the Tax & Finance topic guide before applying.',
          estimatedTime: '15 mins',
        ),
        GuidanceStep(
          title: 'Prepare KYC & Banking Proofs',
          description: 'Verify National ID, PAN Card, and last 6 months Bank Passbook records.',
          tip: 'Clean transaction history speeds bank underwriting.',
          estimatedTime: '8 mins',
        ),
        GuidanceStep(
          title: 'Track Lender Review',
          description: 'Monitor approval progress and respond promptly to verification alerts.',
          tip: 'Ask mentors in the WhatsApp group for pitch feedback.',
          estimatedTime: '4 mins',
        ),
      ],
      accent: Color(0xFF15803D),
      icon: Icons.storefront_outlined,
    ),
  ];

  static const List<LearningTopic> learningTopics = [
    LearningTopic(
      id: 'top_digital_id',
      title: 'Mastering Digital Identity Safety',
      category: 'Digital Identity',
      duration: '6 min read',
      level: 'Beginner',
      summary:
          'Learn how to store, mask, and share government ID numbers safely without exposing sensitive personal details.',
      keyPoints: [
        'Always share masked ID copies when the full number is not required.',
        'Enable Vaulta PIN lock for Identity and Financial folders.',
        'Add a purpose watermark and date when emailing scanned IDs.',
        'Verify official portal URLs (.gov.in / .nic.in) before entering OTPs.',
      ],
      color: Color(0xFF2563EB),
      icon: Icons.shield_outlined,
    ),
    LearningTopic(
      id: 'top_scholarship_prep',
      title: 'Scholarship Readiness Blueprint',
      category: 'Education',
      duration: '8 min read',
      level: 'Beginner',
      summary:
          'Avoid last-minute rejection by organizing income certificates, marksheets, and bank passbooks before deadlines open.',
      keyPoints: [
        'Renew Income Certificates before the academic cycle starts.',
        'Ensure your bank account is active and matches your legal name.',
        'Use the Required Documents checker to spot gaps instantly.',
        'Submit at least 7 days ahead of portal cutoffs to handle edits.',
      ],
      color: Color(0xFF7C3AED),
      icon: Icons.school_outlined,
    ),
    LearningTopic(
      id: 'top_health_rights',
      title: 'Understanding Public Health Schemes',
      category: 'Healthcare',
      duration: '7 min read',
      level: 'Intermediate',
      summary:
          'How cashless coverage works, what pre-authorization requires, and keeping medical records accessible for emergencies.',
      keyPoints: [
        'Keep digital health cards and prescriptions in your Medical category.',
        'Verify empanelled hospitals before planned procedures.',
        'Carry ID proof for every adult family member during admission.',
        'Track discharge summaries to simplify future follow-ups.',
      ],
      color: Color(0xFFDC2626),
      icon: Icons.medical_services_outlined,
    ),
    LearningTopic(
      id: 'top_income_finance',
      title: 'Income Proofs, PAN & Tax Basics',
      category: 'Tax & Finance',
      duration: '10 min read',
      level: 'Intermediate',
      summary:
          'Decode common financial documents required for subsidies, loans, scholarships, and compliance filings.',
      keyPoints: [
        'PAN Card is mandatory for most loans, tax returns, and high-value transactions.',
        'Maintain consistent name format across PAN, Bank Passbook, and ID.',
        'Archive annual income certificates and ITR acknowledgements by year.',
        'Use expiry reminders to avoid stale financial documentation.',
      ],
      color: Color(0xFF059669),
      icon: Icons.account_balance_wallet_outlined,
    ),
    LearningTopic(
      id: 'top_housing_docs',
      title: 'First-Time Housing Subsidy Guide',
      category: 'Property & Housing',
      duration: '9 min read',
      level: 'Intermediate',
      summary:
          'Step-by-step documentation playbook for first-time buyers evaluating interest subsidies and property verification.',
      keyPoints: [
        'Confirm household income slab before applying for housing grants.',
        'Keep notarized agreements and address proofs backed up securely.',
        'Cross-verify property title and tax receipts before finalizing.',
        'Track loan sanction alongside subsidy status updates.',
      ],
      color: Color(0xFFD97706),
      icon: Icons.home_outlined,
    ),
    LearningTopic(
      id: 'top_startup_grants',
      title: 'Career Grants & Micro-Business Basics',
      category: 'Career & Startup',
      duration: '7 min read',
      level: 'Beginner',
      summary:
          'Discover how youth skill programs and collateral-free starter loans accelerate your career or small business.',
      keyPoints: [
        'Complete accredited skill modules to qualify for placement stipends.',
        'Draft a crisp 1-page budget before requesting starter capital.',
        'Keep certificates verified inside Vaulta for rapid applications.',
        'Use the Mentor WhatsApp Group to review applications with peers.',
      ],
      color: Color(0xFF0F766E),
      icon: Icons.rocket_launch_outlined,
    ),
  ];

  static const List<FaqItem> faqs = [
    FaqItem(
      category: 'Account',
      question: 'Does Vaulta work completely offline?',
      answer:
          'Yes. All your documents, profile data, checklists, learning records, applications, and support tickets are stored locally on your device for instant offline access.',
    ),
    FaqItem(
      category: 'Account',
      question: 'How do I test the Admin Dashboard?',
      answer:
          'Sign out from Profile and use the "Demo Admin" quick-fill option on the Login screen (admin@vaulta.local / admin123) to explore analytics, broadcast alerts, and manage tickets.',
    ),
    FaqItem(
      category: 'Documents',
      question: 'How do I upload a document into my Vault?',
      answer:
          'Open the Vault tab and tap Upload. You can pick a real file from your device or quickly save a metadata entry. Choose a category, add an expiry date, and toggle Lock if sensitive.',
    ),
    FaqItem(
      category: 'Documents',
      question: 'What happens when a document is expiring soon?',
      answer:
          'Vaulta automatically flags documents expiring within 60 days with an amber badge and shows a reminder on your Home Dashboard and Notifications center.',
    ),
    FaqItem(
      category: 'Security',
      question: 'How does Document Security PIN lock work?',
      answer:
          'Go to Profile → Document Security to set a 4-digit PIN. Vaulta stores only a SHA-256 hash of your PIN (never plain text) and locks protected documents from unauthorized viewing.',
    ),
    FaqItem(
      category: 'Security',
      question: 'Are my document numbers hidden by default?',
      answer:
          'Yes. When "Mask document numbers" is enabled in Document Security, only the last 4 digits are displayed in Vault lists and previews until you tap reveal.',
    ),
    FaqItem(
      category: 'Services & Eligibility',
      question: 'How accurate is the Eligibility Checker?',
      answer:
          'The Eligibility Checker matches your age, income, occupation, and category against offline scheme rules so you can quickly shortlist relevant programs before visiting official portals.',
    ),
    FaqItem(
      category: 'Applications',
      question: 'Can I track my submitted applications?',
      answer:
          'Yes. Every submission in the Application Process wizard generates a unique reference ID (e.g., VLT-2026-1042) visible inside Progress Tracker with step-by-step status milestones.',
    ),
    FaqItem(
      category: 'Support',
      question: 'How do I join the Mentor WhatsApp Group?',
      answer:
          'Open Profile → Mentor WhatsApp Group (or tap the banner on Home) to review community rules, copy the invite link, or launch WhatsApp directly.',
    ),
  ];

  static List<VaultDocument> demoDocuments() {
    final now = DateTime.now();
    return [
      VaultDocument(
        id: 'doc_national_id',
        title: 'National ID Card',
        category: DocumentCategory.identity,
        docNumber: '482910473625',
        issuer: 'National Identity Authority',
        fileName: 'national_id_card.pdf',
        fileExtension: 'pdf',
        fileSizeBytes: 245760,
        uploadedAt: now.subtract(const Duration(days: 42)),
        isLocked: true,
        isVerified: true,
        tags: ['id', 'kyc', 'primary'],
        notes: 'Primary citizen identity proof used across all services.',
      ),
      VaultDocument(
        id: 'doc_pan_card',
        title: 'PAN Card',
        category: DocumentCategory.financial,
        docNumber: 'ABCDE1234F',
        issuer: 'Income Tax Department',
        fileName: 'pan_card_verified.pdf',
        fileExtension: 'pdf',
        fileSizeBytes: 184320,
        uploadedAt: now.subtract(const Duration(days: 28)),
        isLocked: true,
        isVerified: true,
        tags: ['tax', 'finance', 'kyc'],
        notes: 'Required for banking, scholarships, and housing subsidies.',
      ),
      VaultDocument(
        id: 'doc_income_cert',
        title: 'Income Certificate',
        category: DocumentCategory.certificates,
        docNumber: 'INC-2026-88412',
        issuer: 'State Revenue Office',
        fileName: 'income_certificate_2026.pdf',
        fileExtension: 'pdf',
        fileSizeBytes: 312400,
        uploadedAt: now.subtract(const Duration(days: 19)),
        expiryDate: now.add(const Duration(days: 38)),
        isLocked: false,
        isVerified: true,
        tags: ['income', 'scholarship'],
        notes: 'Renew before expiry to stay eligible for annual grants.',
      ),
      VaultDocument(
        id: 'doc_marksheet',
        title: 'Academic Marksheet',
        category: DocumentCategory.education,
        docNumber: 'EDU-9910421',
        issuer: 'University Examination Board',
        fileName: 'degree_marksheet_sem6.pdf',
        fileExtension: 'pdf',
        fileSizeBytes: 428000,
        uploadedAt: now.subtract(const Duration(days: 11)),
        isLocked: false,
        isVerified: true,
        tags: ['education', 'merit'],
        notes: 'Latest semester marksheet with 8.6 CGPA.',
      ),
      VaultDocument(
        id: 'doc_address_proof',
        title: 'Address Proof',
        category: DocumentCategory.property,
        docNumber: 'ADR-552019',
        issuer: 'Municipal Utility Board',
        fileName: 'address_utility_bill.pdf',
        fileExtension: 'pdf',
        fileSizeBytes: 158900,
        uploadedAt: now.subtract(const Duration(days: 7)),
        isLocked: false,
        isVerified: true,
        tags: ['address', 'residence'],
        notes: 'Recent verified utility bill matching current home address.',
      ),
    ];
  }

  static List<ApplicationRecord> demoApplications() {
    final now = DateTime.now();
    return [
      ApplicationRecord(
        id: 'app_demo_1',
        referenceNumber: 'VLT-2026-1042',
        serviceId: 'sch_merit_scholarship',
        serviceTitle: 'National Merit Scholarship',
        applicantName: 'Aarav Sharma',
        applicantEmail: 'aarav@vaulta.local',
        applicantPhone: '+91 98765 43210',
        state: 'Karnataka',
        attachedDocs: ['National ID Card', 'Income Certificate', 'Academic Marksheet'],
        status: ApplicationStatus.underReview,
        submittedAt: now.subtract(const Duration(days: 6)),
        updatedAt: now.subtract(const Duration(days: 2)),
        remarks: 'Institute nodal verification completed. Awaiting final review.',
      ),
      ApplicationRecord(
        id: 'app_demo_2',
        referenceNumber: 'VLT-2026-1089',
        serviceId: 'srv_id_renewal',
        serviceTitle: 'Digital Identity Update',
        applicantName: 'Aarav Sharma',
        applicantEmail: 'aarav@vaulta.local',
        applicantPhone: '+91 98765 43210',
        state: 'Karnataka',
        attachedDocs: ['National ID Card', 'Address Proof'],
        status: ApplicationStatus.submitted,
        submittedAt: now.subtract(const Duration(days: 1)),
        updatedAt: now.subtract(const Duration(days: 1)),
        remarks: 'Queued for address proof cross-verification.',
      ),
    ];
  }

  static List<ChecklistItem> demoChecklist() {
    final now = DateTime.now();
    return [
      ChecklistItem(
        id: 'chk_1',
        title: 'Upload Bank Passbook for Scholarship',
        category: 'Documents',
        priority: 'High',
        dueDate: now.add(const Duration(days: 3)),
        linkedServiceId: 'sch_merit_scholarship',
      ),
      ChecklistItem(
        id: 'chk_2',
        title: 'Renew Income Certificate before expiry',
        category: 'Compliance',
        priority: 'High',
        dueDate: now.add(const Duration(days: 30)),
      ),
      ChecklistItem(
        id: 'chk_3',
        title: 'Enable 4-digit Vault PIN lock',
        category: 'Security',
        priority: 'Medium',
      ),
      ChecklistItem(
        id: 'chk_4',
        title: 'Complete Digital Identity Safety guide',
        category: 'Learning',
        priority: 'Low',
        isDone: true,
      ),
    ];
  }

  static List<AppNotification> demoNotifications() {
    final now = DateTime.now();
    return [
      AppNotification(
        id: 'ntf_1',
        title: 'Application Under Review',
        body: 'National Merit Scholarship (VLT-2026-1042) passed nodal check.',
        type: 'application',
        createdAt: now.subtract(const Duration(hours: 4)),
      ),
      AppNotification(
        id: 'ntf_2',
        title: 'Document Expiring Soon',
        body: 'Your Income Certificate expires in 38 days. Plan a renewal soon.',
        type: 'document',
        createdAt: now.subtract(const Duration(days: 1)),
      ),
      AppNotification(
        id: 'ntf_3',
        title: 'Welcome to Vaulta',
        body: 'Explore 25 integrated modules, offline vault storage, and guidance.',
        type: 'system',
        createdAt: now.subtract(const Duration(days: 3)),
        isRead: true,
      ),
    ];
  }

  static List<LearningRecord> demoLearningRecords() {
    return [
      LearningRecord(
        id: 'lr_1',
        topicId: 'top_digital_id',
        title: 'Mastering Digital Identity Safety',
        category: 'Digital Identity',
        completedAt: DateTime.now().subtract(const Duration(days: 2)),
        notes: 'Turned on masked ID numbers for everyday sharing.',
      ),
    ];
  }

  static List<SupportTicket> demoTickets() {
    return [
      SupportTicket(
        id: 'tkt_101',
        subject: 'Need help updating address proof',
        category: 'Documents',
        message: 'Which utility bill format is accepted for address updates?',
        status: 'Resolved',
        submittedBy: 'Aarav Sharma',
        adminReply: 'Recent electricity, water, or gas bills under 3 months old work cleanly.',
        createdAt: DateTime.now().subtract(const Duration(days: 4)),
      ),
    ];
  }
}
