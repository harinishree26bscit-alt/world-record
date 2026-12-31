import 'package:material_ui/material_ui.dart';

/// Structured document storage categories in VAULTA.
enum DocumentCategory {
  personal(
    'personal',
    'Personal',
    'Personal records, photos & private files',
    Icons.person_outline_rounded,
    Color(0xFF0D9488),
  ),
  education(
    'education',
    'Educational',
    'Degrees, transcripts & certificates',
    Icons.school_outlined,
    Color(0xFF4F46E5),
  ),
  government(
    'government',
    'Government',
    'National IDs, civic records & official permits',
    Icons.account_balance_wallet_outlined,
    Color(0xFF0F766E),
  ),
  financial(
    'financial',
    'Financial',
    'Tax returns, bank & salary records',
    Icons.account_balance_outlined,
    Color(0xFFC79334),
  ),
  property(
    'property',
    'Property',
    'Deeds, leases & utility proofs',
    Icons.home_work_outlined,
    Color(0xFF0284C7),
  ),
  healthcare(
    'healthcare',
    'Healthcare',
    'Insurance, prescriptions & reports',
    Icons.health_and_safety_outlined,
    Color(0xFFE11D48),
  ),
  travel(
    'travel',
    'Travel',
    'Passports, visas & itineraries',
    Icons.flight_takeoff_outlined,
    Color(0xFF7C3AED),
  ),
  legal(
    'legal',
    'Legal',
    'Contracts, warranties & affidavits',
    Icons.gavel_outlined,
    Color(0xFF475569),
  ),
  business(
    'business',
    'Business',
    'Registrations, licenses & invoices',
    Icons.business_center_outlined,
    Color(0xFF059669),
  ),
  other(
    'other',
    'Other',
    'Miscellaneous & archived records',
    Icons.category_outlined,
    Color(0xFF64748B),
  );

  const DocumentCategory(
    this.id,
    this.label,
    this.description,
    this.icon,
    this.accentColor,
  );

  final String id;
  final String label;
  final String description;
  final IconData icon;
  final Color accentColor;

  /// Parses stored category IDs with backward compatibility for legacy values.
  static DocumentCategory fromId(String id) {
    final normalized = id.trim().toLowerCase();
    if (normalized == 'identity' || normalized == 'govt') {
      return DocumentCategory.government;
    }
    if (normalized == 'educational') {
      return DocumentCategory.education;
    }
    return DocumentCategory.values.firstWhere(
      (c) => c.id == normalized,
      orElse: () => DocumentCategory.other,
    );
  }
}

/// Readiness status for each stored or tracked document.
enum DocumentStatus {
  missing('missing', 'Missing', Icons.error_outline_rounded, 0.0),
  drafting('drafting', 'In Progress', Icons.pending_outlined, 0.4),
  ready('ready', 'Ready', Icons.task_alt_outlined, 0.8),
  verified('verified', 'Verified', Icons.verified_rounded, 1.0);

  const DocumentStatus(this.id, this.label, this.icon, this.weight);

  final String id;
  final String label;
  final IconData icon;
  final double weight;

  static DocumentStatus fromId(String id) {
    return DocumentStatus.values.firstWhere(
      (s) => s.id == id,
      orElse: () => DocumentStatus.missing,
    );
  }

  DocumentStatus get next {
    final idx = DocumentStatus.values.indexOf(this);
    return DocumentStatus.values[(idx + 1) % DocumentStatus.values.length];
  }
}
