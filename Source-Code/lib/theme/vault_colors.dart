import 'package:material_ui/material_ui.dart';

/// Semantic color tokens for VAULTA's modern document storage theme.
@immutable
class VaultColors extends ThemeExtension<VaultColors> {
  const VaultColors({
    required this.vaultNavy,
    required this.vaultSlate,
    required this.goldAccent,
    required this.verified,
    required this.ready,
    required this.drafting,
    required this.missing,
    required this.cardBorder,
    required this.subtleSurface,
  });

  final Color vaultNavy;
  final Color vaultSlate;
  final Color goldAccent;
  final Color verified;
  final Color ready;
  final Color drafting;
  final Color missing;
  final Color cardBorder;
  final Color subtleSurface;

  static const light = VaultColors(
    vaultNavy: Color(0xFF0E1B33),
    vaultSlate: Color(0xFF1D3052),
    goldAccent: Color(0xFFC79334),
    verified: Color(0xFF059669),
    ready: Color(0xFF0D9488),
    drafting: Color(0xFFD97706),
    missing: Color(0xFFDC2626),
    cardBorder: Color(0xFFE2E8F0),
    subtleSurface: Color(0xFFEDF2F8),
  );

  static const dark = VaultColors(
    vaultNavy: Color(0xFF0B1220),
    vaultSlate: Color(0xFF162447),
    goldAccent: Color(0xFFF5C46B),
    verified: Color(0xFF34D399),
    ready: Color(0xFF2DD4BF),
    drafting: Color(0xFFFBBF24),
    missing: Color(0xFFF87171),
    cardBorder: Color(0xFF23324D),
    subtleSurface: Color(0xFF17233B),
  );

  @override
  VaultColors copyWith({
    Color? vaultNavy,
    Color? vaultSlate,
    Color? goldAccent,
    Color? verified,
    Color? ready,
    Color? drafting,
    Color? missing,
    Color? cardBorder,
    Color? subtleSurface,
  }) {
    return VaultColors(
      vaultNavy: vaultNavy ?? this.vaultNavy,
      vaultSlate: vaultSlate ?? this.vaultSlate,
      goldAccent: goldAccent ?? this.goldAccent,
      verified: verified ?? this.verified,
      ready: ready ?? this.ready,
      drafting: drafting ?? this.drafting,
      missing: missing ?? this.missing,
      cardBorder: cardBorder ?? this.cardBorder,
      subtleSurface: subtleSurface ?? this.subtleSurface,
    );
  }

  @override
  VaultColors lerp(ThemeExtension<VaultColors>? other, double t) {
    if (other is! VaultColors) return this;
    return VaultColors(
      vaultNavy: Color.lerp(vaultNavy, other.vaultNavy, t)!,
      vaultSlate: Color.lerp(vaultSlate, other.vaultSlate, t)!,
      goldAccent: Color.lerp(goldAccent, other.goldAccent, t)!,
      verified: Color.lerp(verified, other.verified, t)!,
      ready: Color.lerp(ready, other.ready, t)!,
      drafting: Color.lerp(drafting, other.drafting, t)!,
      missing: Color.lerp(missing, other.missing, t)!,
      cardBorder: Color.lerp(cardBorder, other.cardBorder, t)!,
      subtleSurface: Color.lerp(subtleSurface, other.subtleSurface, t)!,
    );
  }
}

extension VaultThemeX on BuildContext {
  VaultColors get vaultColors =>
      Theme.of(this).extension<VaultColors>() ?? VaultColors.light;
}
