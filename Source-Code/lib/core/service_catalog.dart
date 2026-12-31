import '../models/document_category.dart';
import '../models/service_info.dart';

/// Curated offline service information catalog covering eligibility, docs, and processes.
abstract final class ServiceCatalog {
  static const List<ServiceInfo> services = [
    ServiceInfo(
      id: 'srv-passport',
      title: 'Passport Issuance & Renewal',
      summary:
          'Official guidance for first-time passport applications, renewals, and address updates.',
      category: DocumentCategory.travel,
      guideId: 'guide-passport-travel',
      applicationChannel: 'Online Portal + Biometric Center',
      estimatedTimeline: '2–4 weeks standard',
      feeNote: 'Varies by booklet size and standard vs. expedited slot',
      eligibilityPoints: [
        'Citizens holding valid proof of identity, age, and current residential address.',
        'Renewal eligible when expiring within 12 months, damaged, or low on blank pages.',
        'Legal name and date of birth must match consistently across supporting records.',
      ],
      requiredDocuments: [
        'International Passport',
        'National Identity Card',
        'Utility Bill (Address Proof)',
        'Birth Certificate',
      ],
      applicationSteps: [
        ApplicationStep(
          stepNumber: 1,
          title: 'Verify existing records',
          detail: 'Confirm spelling of name, parent details, and address across all primary IDs.',
        ),
        ApplicationStep(
          stepNumber: 2,
          title: 'Submit online application',
          detail: 'Complete the official portal form, review entries carefully, and book a slot.',
        ),
        ApplicationStep(
          stepNumber: 3,
          title: 'Pay fee & save receipt',
          detail: 'Download the payment acknowledgment PDF and store a backup in VAULTA.',
        ),
        ApplicationStep(
          stepNumber: 4,
          title: 'Attend verification appointment',
          detail: 'Carry originals plus self-attested copies for document and biometric checks.',
        ),
        ApplicationStep(
          stepNumber: 5,
          title: 'Track dispatch & update Vault',
          detail: 'Save your new passport number and expiry date inside VAULTA upon delivery.',
        ),
      ],
    ),
    ServiceInfo(
      id: 'srv-kyc',
      title: 'Identity & Banking KYC Update',
      summary:
          'Streamline Know-Your-Customer verification for bank accounts, telecom, and digital portals.',
      category: DocumentCategory.government,
      guideId: 'guide-identity-kyc',
      applicationChannel: 'Online e-KYC / Branch Desk',
      estimatedTimeline: 'Same day to 3 business days',
      feeNote: 'Usually free through official portals and bank apps',
      eligibilityPoints: [
        'Account holder with an active government-issued photo identity card.',
        'Registered mobile number active to receive one-time verification codes (OTP).',
        'Recent residential address proof issued within the last 90 days.',
      ],
      requiredDocuments: [
        'National Identity Card',
        'Tax Identification Card (PAN / TIN)',
        'Utility Bill (Address Proof)',
      ],
      applicationSteps: [
        ApplicationStep(
          stepNumber: 1,
          title: 'Prepare clear scans',
          detail: 'Scan front and back clearly at 300 DPI with all corners visible and no glare.',
        ),
        ApplicationStep(
          stepNumber: 2,
          title: 'Cross-check initials & DOB',
          detail: 'Resolve mismatched initials or outdated addresses before submitting KYC.',
        ),
        ApplicationStep(
          stepNumber: 3,
          title: 'Complete e-KYC or upload PDFs',
          detail: 'Use official portals only and watermark shared copies with purpose and date.',
        ),
        ApplicationStep(
          stepNumber: 4,
          title: 'Confirm completion notice',
          detail: 'Save the verification confirmation message or PDF inside your Journal.',
        ),
      ],
    ),
    ServiceInfo(
      id: 'srv-scholarship',
      title: 'Higher Education & Scholarship Filing',
      summary:
          'Everything required to prepare verified academic dossiers for admissions or grants.',
      category: DocumentCategory.education,
      guideId: 'guide-education-scholarship',
      applicationChannel: 'Institution / Grant Portal',
      estimatedTimeline: '1–3 weeks preparation',
      feeNote: 'Institution-dependent application or transcript issuance fee',
      eligibilityPoints: [
        'Applicant enrolled in or graduated from a recognized board or university.',
        'Official mark sheets or sealed consolidated transcripts available for upload.',
        'Applicant bank account matches the legal name listed on the grant form.',
      ],
      requiredDocuments: [
        'University Degree Certificate',
        'Consolidated Academic Transcripts',
        'National Identity Card',
        '6-Month Bank Statement',
      ],
      applicationSteps: [
        ApplicationStep(
          stepNumber: 1,
          title: 'Gather certified transcripts',
          detail: 'Request signed and stamped copies from the university examinations cell.',
        ),
        ApplicationStep(
          stepNumber: 2,
          title: 'Prepare upload-ready PDFs',
          detail: 'Create compressed color PDFs (<1–2 MB) matching portal naming rules.',
        ),
        ApplicationStep(
          stepNumber: 3,
          title: 'Review eligibility criteria',
          detail: 'Confirm income ceilings, minimum grades, and deadline cutoffs early.',
        ),
        ApplicationStep(
          stepNumber: 4,
          title: 'Submit & archive receipt',
          detail: 'Save the submitted PDF packet and acknowledgment ID in your Education folder.',
        ),
      ],
    ),
    ServiceInfo(
      id: 'srv-tax',
      title: 'Income Tax Filing & Compliance',
      summary:
          'Clear overview of documents and steps to file annual returns without last-minute stress.',
      category: DocumentCategory.financial,
      guideId: 'guide-financial-tax',
      applicationChannel: 'Official e-Filing Portal',
      estimatedTimeline: '30–60 min once records are ready',
      feeNote: 'Free self-filing on official tax portals',
      eligibilityPoints: [
        'Active Tax ID (PAN / TIN) linked to your primary bank account for refunds.',
        'Annual salary, freelance, or bank interest summaries reconciled for the tax year.',
        'Valid deduction proofs (insurance, education, investments) retained for records.',
      ],
      requiredDocuments: [
        'Tax Identification Card (PAN / TIN)',
        '6-Month Bank Statement',
        'National Identity Card',
      ],
      applicationSteps: [
        ApplicationStep(
          stepNumber: 1,
          title: 'Collect income statements',
          detail: 'Download bank statements, employer forms, and interest certificates.',
        ),
        ApplicationStep(
          stepNumber: 2,
          title: 'Reconcile deductions',
          detail: 'Verify eligible health insurance, tuition, and retirement contribution receipts.',
        ),
        ApplicationStep(
          stepNumber: 3,
          title: 'File & e-verify return',
          detail: 'Double-check refund bank details and complete OTP or net-banking verification.',
        ),
        ApplicationStep(
          stepNumber: 4,
          title: 'Archive acknowledgment',
          detail: 'Store the filed return PDF in VAULTA under Tax & Finance for 6+ years.',
        ),
      ],
    ),
    ServiceInfo(
      id: 'srv-health-claim',
      title: 'Health Insurance Policy & Claim Prep',
      summary:
          'Ensure policy cards, nominee info, and hospital records are ready before emergencies.',
      category: DocumentCategory.healthcare,
      guideId: 'guide-healthcare-insurance',
      applicationChannel: 'Hospital Cashless Desk / Insurer App',
      estimatedTimeline: '24–72 hrs pre-authorization',
      feeNote: 'Depends on policy co-pay and deductible terms',
      eligibilityPoints: [
        'Active policy within its paid validity period and outside waiting-period exclusions.',
        'Accurate nominee details matching legal identity documentation.',
        'Network hospital selected for cashless approval or itemized bills kept for claims.',
      ],
      requiredDocuments: [
        'Health Insurance Policy Card',
        'Immunization & Medical Summary',
        'National Identity Card',
      ],
      applicationSteps: [
        ApplicationStep(
          stepNumber: 1,
          title: 'Keep e-card handy offline',
          detail: 'Save the policy number, TPA contact, and insurer card inside VAULTA.',
        ),
        ApplicationStep(
          stepNumber: 2,
          title: 'Notify insurer promptly',
          detail: 'Submit pre-authorization for planned care or alert within 24 hrs for emergencies.',
        ),
        ApplicationStep(
          stepNumber: 3,
          title: 'Collect discharge summaries',
          detail: 'Retain signed prescriptions, lab reports, and stamped final invoices.',
        ),
        ApplicationStep(
          stepNumber: 4,
          title: 'Track reimbursement status',
          detail: 'Record claim ID and follow-up dates inside your Learning Journal.',
        ),
      ],
    ),
  ];
}
