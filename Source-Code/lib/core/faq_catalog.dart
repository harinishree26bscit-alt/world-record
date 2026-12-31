import '../models/faq_item.dart';

/// Curated plain-English FAQ entries with helpful references to VAULTA tools.
abstract final class FaqCatalog {
  static const List<FaqItem> items = [
    FaqItem(
      id: 'faq-offline',
      topic: 'Privacy & Security',
      question: 'Are my uploaded documents sent to any cloud server?',
      answer:
          'No. VAULTA is 100% offline-first. Your document records, uploaded files, notes, and checklist progress stay locally inside the app storage on your device.',
      referenceLabel: 'Settings · Offline Privacy Shield',
      referenceNote: 'Review storage details or export a plain-text summary anytime.',
      referenceTarget: FaqReferenceTarget.settings,
    ),
    FaqItem(
      id: 'faq-password',
      topic: 'Privacy & Security',
      question: 'How does VAULTA protect my account password?',
      answer:
          'VAULTA never saves your plaintext password. It generates a unique random salt and stores only a 1,000-round salted SHA-256 hash on-device. If you forget your password, use Forgot Password on the Login screen to set a new hash.',
      referenceLabel: 'Settings · Account Security',
      referenceNote: 'Sign out safely without deleting your saved local documents.',
      referenceTarget: FaqReferenceTarget.settings,
    ),
    FaqItem(
      id: 'faq-upload',
      topic: 'Storage',
      question: 'Which file types can I upload to my Document Vault?',
      answer:
          'You can attach PDF, PNG, JPG, JPEG, WEBP, DOC, DOCX, TXT, CSV, and MD files. Images open with pinch-to-zoom preview, text files render inline, and any file can be renamed, downloaded, or removed.',
      referenceLabel: 'Open Document Vault',
      referenceNote: 'Tap the upload icon or "Add Document" to attach files and pick a folder.',
      referenceTarget: FaqReferenceTarget.vault,
    ),
    FaqItem(
      id: 'faq-organize',
      topic: 'Storage',
      question: 'What is the difference between a Category and a Folder?',
      answer:
          'Categories (Personal, Educational, Government, Financial, Other, etc.) group documents by type. Folders (like KYC Pack, Travel & Visa, or Visa 2027) let you bundle documents together for a specific goal or trip.',
      referenceLabel: 'Document Vault · Folders',
      referenceNote: 'Use "Move to Folder" on any document details page to reorganize quickly.',
      referenceTarget: FaqReferenceTarget.vault,
    ),
    FaqItem(
      id: 'faq-eligibility',
      topic: 'Eligibility',
      question: 'How can I check if I am eligible before applying for a service?',
      answer:
          'Open the Eligibility Checker or Service Information page. VAULTA cross-checks your stored Ready/Verified documents against each service’s requirements and lets you confirm qualifying rules one by one.',
      referenceLabel: 'Open Eligibility Checker',
      referenceNote: 'Aim for 100% readiness before booking appointments or paying fees.',
      referenceTarget: FaqReferenceTarget.eligibility,
    ),
    FaqItem(
      id: 'faq-checklist',
      topic: 'Documents',
      question: 'How do I know which documents are still missing for a service?',
      answer:
          'Open the Document Checklist and select a service. Tap "Sync Ready Docs from Vault" to automatically check off documents you already have ready, then tap "Add" beside any missing item to upload it.',
      referenceLabel: 'Open Document Checklist',
      referenceNote: 'You can also copy the checklist as plain text to share or print.',
      referenceTarget: FaqReferenceTarget.checklist,
    ),
    FaqItem(
      id: 'faq-kyc-address',
      topic: 'Documents',
      question: 'Why was my address proof rejected during KYC or passport renewal?',
      answer:
          'Most portals require utility bills or bank statements issued within the last 90 days. Make sure the full address, your name, and the bill date are clearly visible with no cropped corners or glare.',
      referenceLabel: 'Guide · Identity & KYC Starter Pack',
      referenceNote: 'Includes scan quality tips and a self-attestation watermark habit.',
      referenceTarget: FaqReferenceTarget.guides,
      guideId: 'guide-identity-kyc',
    ),
    FaqItem(
      id: 'faq-passport-window',
      topic: 'Process',
      question: 'When should I renew my passport before international travel?',
      answer:
          'Plan to renew 6–9 months before the expiry date. Many countries refuse entry if your passport has less than 6 months of validity remaining. VAULTA highlights records due within 90 days on your Home Dashboard.',
      referenceLabel: 'Guide · Passport Renewal & Travel',
      referenceNote: 'Check validity, biometric appointment prep, and required proofs.',
      referenceTarget: FaqReferenceTarget.guides,
      guideId: 'guide-passport-travel',
    ),
    FaqItem(
      id: 'faq-process-steps',
      topic: 'Process',
      question: 'Where can I see fees, timelines, and exact application steps?',
      answer:
          'Visit the Service Information page to view timelines, channels (online portal vs. in-person desk), fee notes, and numbered steps. Tap "Walkthrough" on any service for a focused one-step-at-a-time guide.',
      referenceLabel: 'Open Service Information',
      referenceNote: 'Covers Passport, KYC, Scholarships, Tax Filing, and Health Insurance.',
      referenceTarget: FaqReferenceTarget.serviceInfo,
    ),
    FaqItem(
      id: 'faq-backup',
      topic: 'Storage',
      question: 'How do I export a summary of my documents and progress?',
      answer:
          'Use "Export Readiness Summary" in Settings or the Copy button in the Learning Journal to create a clean plain-text snapshot of all documents, statuses, expiry dates, and notes. For individual records, tap Export on the details page.',
      referenceLabel: 'Settings · Export Summary',
      referenceNote: 'Save exports offline to a trusted backup drive or printable sheet.',
      referenceTarget: FaqReferenceTarget.settings,
    ),
  ];

  static List<String> get topics {
    final seen = <String>{};
    return [
      for (final item in items)
        if (seen.add(item.topic)) item.topic,
    ];
  }
}
