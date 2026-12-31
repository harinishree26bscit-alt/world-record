import 'package:material_ui/material_ui.dart';

import '../models/document_category.dart';
import '../theme/vault_colors.dart';

/// Compact semantic pill showing a document's readiness status.
class StatusBadge extends StatelessWidget {
  const StatusBadge({
    super.key,
    required this.status,
    this.compact = false,
  });

  final DocumentStatus status;
  final bool compact;

  Color _color(BuildContext context) {
    final vc = context.vaultColors;
    return switch (status) {
      DocumentStatus.verified => vc.verified,
      DocumentStatus.ready => vc.ready,
      DocumentStatus.drafting => vc.drafting,
      DocumentStatus.missing => vc.missing,
    };
  }

  @override
  Widget build(BuildContext context) {
    final tone = _color(context);
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 8 : 10,
        vertical: compact ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: tone.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: tone.withValues(alpha: 0.28)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(status.icon, size: compact ? 12 : 14, color: tone),
          const SizedBox(width: 4),
          Text(
            status.label,
            style: TextStyle(
              color: tone,
              fontSize: compact ? 11 : 12,
              fontWeight: FontWeight.w700,
              letterSpacing: 0.1,
            ),
          ),
        ],
      ),
    );
  }
}
