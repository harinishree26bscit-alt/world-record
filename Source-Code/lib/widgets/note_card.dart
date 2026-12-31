import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../models/journal_note.dart';
import '../theme/vault_colors.dart';
import '../utils/date_formatters.dart';

/// Card for displaying a learning note or completion log item.
class NoteCard extends StatelessWidget {
  const NoteCard({
    super.key,
    required this.note,
    required this.onTap,
    required this.onToggleComplete,
    required this.onTogglePin,
  });

  final JournalNote note;
  final VoidCallback onTap;
  final VoidCallback onToggleComplete;
  final VoidCallback onTogglePin;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final tagColor = note.tag.color;

    return Card(
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Padding(
          padding: const EdgeInsets.all(15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    onTap: onToggleComplete,
                    borderRadius: BorderRadius.circular(99),
                    child: Padding(
                      padding: const EdgeInsets.only(right: 10, top: 2),
                      child: Icon(
                        note.isCompleted
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        color: note.isCompleted
                            ? context.vaultColors.verified
                            : colors.onSurfaceVariant,
                        size: 22,
                      ),
                    ),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          note.title,
                          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                                fontWeight: FontWeight.w700,
                                decoration:
                                    note.isCompleted ? TextDecoration.lineThrough : null,
                                color: note.isCompleted
                                    ? colors.onSurfaceVariant
                                    : colors.onSurface,
                              ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          note.body,
                          maxLines: 3,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colors.onSurfaceVariant,
                                height: 1.38,
                              ),
                        ),
                        if (note.sourceReference.isNotEmpty) ...[
                          const SizedBox(height: 6),
                          Row(
                            children: [
                              Icon(
                                Icons.bookmark_outline_rounded,
                                size: 13.5,
                                color: colors.primary,
                              ),
                              const SizedBox(width: 4),
                              Expanded(
                                child: Text(
                                  note.sourceReference,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                                        color: colors.primary,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        tooltip: note.isPinned ? 'Unpin important note' : 'Pin as important',
                        onPressed: onTogglePin,
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          note.isPinned ? Icons.push_pin_rounded : Icons.push_pin_outlined,
                          size: 19,
                          color: note.isPinned
                              ? context.vaultColors.goldAccent
                              : colors.onSurfaceVariant,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Copy note',
                        onPressed: () {
                          final refLine = note.sourceReference.isNotEmpty
                              ? '\nRef: ${note.sourceReference}'
                              : '';
                          Clipboard.setData(
                            ClipboardData(text: '${note.title}\n${note.body}$refLine'),
                          );
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Note copied to clipboard.')),
                          );
                        },
                        visualDensity: VisualDensity.compact,
                        icon: Icon(
                          Icons.copy_rounded,
                          size: 16,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                    decoration: BoxDecoration(
                      color: tagColor.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(99),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(note.tag.icon, size: 12, color: tagColor),
                        const SizedBox(width: 4),
                        Text(
                          note.tag.label,
                          style: TextStyle(
                            color: tagColor,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (note.linkedCategory != null)
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: context.vaultColors.subtleSurface,
                        borderRadius: BorderRadius.circular(99),
                      ),
                      child: Text(
                        note.linkedCategory!.label,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                    ),
                  Text(
                    DateFormatters.relativeUpdated(note.updatedAt),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
