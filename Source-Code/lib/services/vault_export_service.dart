import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../core/app_constants.dart';
import '../core/service_catalog.dart';
import '../models/activity_record.dart';
import '../models/document_item.dart';
import '../models/journal_note.dart';
import '../models/topic_guide.dart';
import '../models/user_profile.dart';
import '../utils/date_formatters.dart';

/// Generates clean plain-text and print-ready HTML summaries for offline export & printing.
abstract final class VaultExportService {
  static String buildVaultSummary({
    required List<DocumentItem> documents,
    required List<JournalNote> notes,
    required double readiness,
  }) {
    final buffer = StringBuffer();
    buffer.writeln('${AppConstants.appName} — Document Readiness Summary');
    buffer.writeln('Generated: ${DateFormatters.shortDate(DateTime.now())}');
    buffer.writeln('Overall Readiness: ${(readiness * 100).round()}%');
    buffer.writeln('Documents Tracked: ${documents.length}');
    buffer.writeln('Journal Entries: ${notes.length}');
    buffer.writeln('');
    buffer.writeln('=== DOCUMENTS ===');
    for (final doc in documents) {
      final expiry = doc.expiryDate != null
          ? ' | ${DateFormatters.expiryLabel(doc.expiryDate!)}'
          : '';
      buffer.writeln(
        '- [${doc.status.label}] ${doc.title} (${doc.category.label})$expiry'
        ' — Stored in: ${doc.storageLocation}',
      );
    }
    if (notes.isNotEmpty) {
      buffer.writeln('');
      buffer.writeln('=== JOURNAL & KEY LEARNINGS ===');
      for (final note in notes) {
        final mark = note.isCompleted ? '[Done]' : '[${note.tag.label}]';
        buffer.writeln('- $mark ${note.title}: ${note.body}');
      }
    }
    return buffer.toString().trimRight();
  }

  static String buildPrintableText({
    required UserProfile? profile,
    required List<DocumentItem> documents,
    required List<JournalNote> notes,
    required List<ActivityRecord> activities,
    required List<TopicGuide> guides,
    required double Function(TopicGuide) guideProgress,
    required int Function(String) checklistDoneCount,
    required double readiness,
    bool includeRecords = true,
    bool includeProgress = true,
    bool includeNotes = true,
    bool includeActivities = true,
  }) {
    final b = StringBuffer();
    b.writeln('================================================');
    b.writeln('  ${AppConstants.appName} — PRINTABLE SUMMARY REPORT');
    b.writeln('================================================');
    b.writeln('Generated : ${DateFormatters.shortDate(DateTime.now())}');
    if (profile != null) {
      b.writeln('Profile   : ${profile.fullName} (${profile.email})');
    }
    b.writeln('Readiness : ${(readiness * 100).round()}%');
    b.writeln('');

    if (includeRecords) {
      b.writeln('--- SAVED RECORDS (${documents.length}) ---');
      for (final doc in documents) {
        final expiry = doc.expiryDate != null
            ? ' | ${DateFormatters.expiryLabel(doc.expiryDate!)}'
            : '';
        b.writeln(
          '• [${doc.status.label}] ${doc.title} (${doc.category.label} · ${doc.folder})$expiry',
        );
        b.writeln('  Location: ${doc.storageLocation} | Updated: ${DateFormatters.shortDate(doc.updatedAt)}');
      }
      b.writeln('');
    }

    if (includeProgress) {
      b.writeln('--- LEARNING & CHECKLIST PROGRESS ---');
      for (final g in guides) {
        final pct = (guideProgress(g) * 100).round();
        b.writeln('• Guide: ${g.title} — $pct% complete');
      }
      for (final s in ServiceCatalog.services) {
        final done = checklistDoneCount(s.id);
        final total = s.requiredDocuments.length;
        b.writeln('• Checklist: ${s.title} — $done/$total checked');
      }
      b.writeln('');
    }

    if (includeNotes) {
      b.writeln('--- LEARNING RECORDS & NOTES (${notes.length}) ---');
      for (final n in notes) {
        final badge = n.isCompleted ? 'Completed' : n.tag.label;
        final pin = n.isPinned ? ' [Important]' : '';
        b.writeln('• [$badge]$pin ${n.title}');
        b.writeln('  ${n.body}');
        if (n.sourceReference.isNotEmpty) {
          b.writeln('  Ref: ${n.sourceReference}');
        }
      }
      b.writeln('');
    }

    if (includeActivities) {
      b.writeln('--- RECENT ACTIVITIES (${activities.length}) ---');
      for (final a in activities.take(25)) {
        b.writeln(
          '• [${a.type.label}] ${a.title} — ${DateFormatters.shortDate(a.timestamp)}',
        );
        b.writeln('  ${a.subtitle}');
      }
    }

    return b.toString().trimRight();
  }

  static String buildPrintableHtml({
    required UserProfile? profile,
    required List<DocumentItem> documents,
    required List<JournalNote> notes,
    required List<ActivityRecord> activities,
    required List<TopicGuide> guides,
    required double Function(TopicGuide) guideProgress,
    required int Function(String) checklistDoneCount,
    required double readiness,
    bool includeRecords = true,
    bool includeProgress = true,
    bool includeNotes = true,
    bool includeActivities = true,
  }) {
    final esc = const HtmlEscape();
    final b = StringBuffer()
      ..writeln('<!DOCTYPE html>')
      ..writeln('<html lang="en"><head><meta charset="utf-8">')
      ..writeln('<title>VAULTA Printable Summary</title>')
      ..writeln('<style>')
      ..writeln('body{font-family:Segoe UI,Arial,sans-serif;color:#0F172A;margin:28px;line-height:1.45;}')
      ..writeln('header{border-bottom:3px solid #0D9488;padding-bottom:12px;margin-bottom:20px;display:flex;justify-content:space-between;align-items:flex-end;}')
      ..writeln('h1{margin:0;font-size:26px;letter-spacing:2px;color:#0E1B33;}')
      ..writeln('h2{margin:22px 0 8px;font-size:15px;text-transform:uppercase;letter-spacing:1px;color:#0D9488;border-bottom:1px solid #CBD5E1;padding-bottom:4px;}')
      ..writeln('table{width:100%;border-collapse:collapse;font-size:12.5px;}')
      ..writeln('th,td{border:1px solid #E2E8F0;padding:7px 9px;text-align:left;vertical-align:top;}')
      ..writeln('th{background:#F1F5F9;font-weight:700;}')
      ..writeln('.meta{font-size:12px;color:#475569;}')
      ..writeln('.badge{display:inline-block;padding:2px 7px;border-radius:99px;font-size:11px;font-weight:700;background:#E6FFFA;color:#0F766E;}')
      ..writeln('@media print{body{margin:12mm;} h2{page-break-after:avoid;} tr{page-break-inside:avoid;}}')
      ..writeln('</style></head><body>')
      ..writeln('<header><div><h1>VAULTA</h1><div class="meta">Printable Document, Activity &amp; Learning Summary</div></div>')
      ..writeln('<div class="meta" style="text-align:right">Generated: ${esc.convert(DateFormatters.shortDate(DateTime.now()))}<br>');

    if (profile != null) {
      b.writeln('${esc.convert(profile.fullName)} · ${esc.convert(profile.email)}<br>');
    }
    b.writeln('<strong>Readiness: ${(readiness * 100).round()}%</strong></div></header>');

    if (includeRecords) {
      b.writeln('<h2>Saved Records (${documents.length})</h2><table><thead><tr><th>Title</th><th>Category</th><th>Folder</th><th>Status</th><th>Location</th><th>Expiry</th></tr></thead><tbody>');
      for (final d in documents) {
        final expiry = d.expiryDate != null ? DateFormatters.shortDate(d.expiryDate!) : '—';
        b.writeln('<tr><td><strong>${esc.convert(d.title)}</strong></td><td>${esc.convert(d.category.label)}</td><td>${esc.convert(d.folder)}</td><td><span class="badge">${esc.convert(d.status.label)}</span></td><td>${esc.convert(d.storageLocation)}</td><td>${esc.convert(expiry)}</td></tr>');
      }
      b.writeln('</tbody></table>');
    }

    if (includeProgress) {
      b.writeln('<h2>Learning &amp; Service Progress</h2><table><thead><tr><th>Item</th><th>Type</th><th>Completion</th></tr></thead><tbody>');
      for (final g in guides) {
        final pct = (guideProgress(g) * 100).round();
        b.writeln('<tr><td>${esc.convert(g.title)}</td><td>Topic Guide</td><td><strong>$pct%</strong></td></tr>');
      }
      for (final s in ServiceCatalog.services) {
        final done = checklistDoneCount(s.id);
        final total = s.requiredDocuments.length;
        b.writeln('<tr><td>${esc.convert(s.title)}</td><td>Service Checklist</td><td><strong>$done / $total</strong></td></tr>');
      }
      b.writeln('</tbody></table>');
    }

    if (includeNotes) {
      b.writeln('<h2>Learning Records &amp; Notes (${notes.length})</h2><table><thead><tr><th>Title</th><th>Tag</th><th>Details</th><th>Reference</th></tr></thead><tbody>');
      for (final n in notes) {
        final tag = n.isCompleted ? 'Completed' : n.tag.label;
        b.writeln('<tr><td><strong>${esc.convert(n.title)}</strong>${n.isPinned ? ' ★' : ''}</td><td>${esc.convert(tag)}</td><td>${esc.convert(n.body)}</td><td>${esc.convert(n.sourceReference)}</td></tr>');
      }
      b.writeln('</tbody></table>');
    }

    if (includeActivities) {
      b.writeln('<h2>Recent Activity History (${activities.length})</h2><table><thead><tr><th>Date</th><th>Type</th><th>Activity</th><th>Details</th></tr></thead><tbody>');
      for (final a in activities.take(25)) {
        b.writeln('<tr><td>${esc.convert(DateFormatters.shortDate(a.timestamp))}</td><td>${esc.convert(a.type.label)}</td><td><strong>${esc.convert(a.title)}</strong></td><td>${esc.convert(a.subtitle)}</td></tr>');
      }
      b.writeln('</tbody></table>');
    }

    b.writeln('</body></html>');
    return b.toString();
  }

  /// Writes the printable summary file to Downloads (or app documents fallback).
  static Future<String?> savePrintableFile({
    required String content,
    required String extension,
  }) async {
    if (kIsWeb) return null;
    Directory? dir;
    try {
      dir = await getDownloadsDirectory();
    } catch (_) {
      dir = null;
    }
    dir ??= Directory(
      '${(await getApplicationDocumentsDirectory()).path}${Platform.pathSeparator}VAULTA_Reports',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    final now = DateTime.now();
    final stamp =
        '${now.year}-${now.month.toString().padLeft(2, '0')}-${now.day.toString().padLeft(2, '0')}';
    final path =
        '${dir.path}${Platform.pathSeparator}VAULTA_Summary_$stamp.$extension';
    final file = File(path);
    await file.writeAsString(content);
    return file.path;
  }
}
