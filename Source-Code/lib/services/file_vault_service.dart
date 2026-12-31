import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../models/attached_file.dart';
import '../models/document_item.dart';
import '../utils/date_formatters.dart';

/// Picks, stores, previews, and downloads user files in VAULTA's private offline vault.
abstract final class FileVaultService {
  static const List<String> supportedExtensions = [
    'pdf',
    'png',
    'jpg',
    'jpeg',
    'webp',
    'doc',
    'docx',
    'txt',
    'csv',
    'md',
  ];

  static Future<AttachedFile?> pickAndStoreFile() async {
    final picked = await FilePicker.pickFile(
      dialogTitle: 'Select document to upload to VAULTA',
      type: FileType.custom,
      allowedExtensions: supportedExtensions,
    );
    if (picked == null) return null;

    final fileName = picked.name;
    final ext = _extractExtension(fileName);
    final id = 'file-${DateTime.now().microsecondsSinceEpoch}';

    if (kIsWeb) {
      return AttachedFile(
        id: id,
        fileName: fileName,
        localPath: picked.path ?? '',
        extension: ext,
        sizeBytes: (await picked.length()) ?? 0,
        uploadedAt: DateTime.now(),
      );
    }

    final srcPath = picked.path;
    if (srcPath == null || srcPath.isEmpty) {
      return AttachedFile(
        id: id,
        fileName: fileName,
        localPath: '',
        extension: ext,
        sizeBytes: (await picked.length()) ?? 0,
        uploadedAt: DateTime.now(),
      );
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final vaultDir = Directory('${docsDir.path}${Platform.pathSeparator}vaulta_files');
    if (!await vaultDir.exists()) {
      await vaultDir.create(recursive: true);
    }

    final sanitizedName = _sanitizeFileName(fileName);
    final targetPath =
        '${vaultDir.path}${Platform.pathSeparator}${id}_$sanitizedName';
    final copied = await File(srcPath).copy(targetPath);
    final size = await copied.length();

    return AttachedFile(
      id: id,
      fileName: fileName,
      localPath: copied.path,
      extension: ext,
      sizeBytes: size,
      uploadedAt: DateTime.now(),
    );
  }

  /// Reads up to 20 KB of plain-text preview content for text-based attachments.
  static Future<String?> readTextPreview(AttachedFile file) async {
    if (kIsWeb || !file.isText || file.localPath.isEmpty) return null;
    try {
      final f = File(file.localPath);
      if (!await f.exists()) return null;
      final content = await f.readAsString();
      if (content.length > 20000) {
        return '${content.substring(0, 20000)}\n\n... (preview truncated)';
      }
      return content;
    } catch (_) {
      return null;
    }
  }

  /// Copies an attached file to the Downloads folder (or app downloads fallback).
  static Future<String?> downloadAttachedFile(AttachedFile file) async {
    if (kIsWeb || file.localPath.isEmpty) return null;
    final src = File(file.localPath);
    if (!await src.exists()) return null;

    final targetDir = await _resolveDownloadDirectory();
    final safeName = _sanitizeFileName(file.fileName);
    final targetPath = '${targetDir.path}${Platform.pathSeparator}$safeName';
    final copied = await src.copy(targetPath);
    return copied.path;
  }

  /// Exports a document's structured record summary to a local .txt file for offline download.
  static Future<String> downloadDocumentRecord(DocumentItem doc) async {
    final content = formatDocumentRecordText(doc);
    if (kIsWeb) {
      return content;
    }
    final targetDir = await _resolveDownloadDirectory();
    final safeTitle = _sanitizeFileName(doc.title.replaceAll(' ', '_'));
    final targetPath =
        '${targetDir.path}${Platform.pathSeparator}VAULTA_$safeTitle.txt';
    final file = File(targetPath);
    await file.writeAsString(content);
    return file.path;
  }

  static String formatDocumentRecordText(DocumentItem doc) {
    final b = StringBuffer()
      ..writeln('VAULTA — Document Record')
      ..writeln('Title: ${doc.title}')
      ..writeln('Category: ${doc.category.label}')
      ..writeln('Folder: ${doc.folder}')
      ..writeln('Status: ${doc.status.label}')
      ..writeln('Issuing Authority: ${doc.issuingAuthority.isEmpty ? 'Not set' : doc.issuingAuthority}')
      ..writeln('Reference Number: ${doc.referenceNumber.isEmpty ? 'Not recorded' : doc.referenceNumber}')
      ..writeln('Storage Location: ${doc.storageLocation.isEmpty ? 'Not specified' : doc.storageLocation}')
      ..writeln(
        'Expiry / Renewal: ${doc.expiryDate != null ? DateFormatters.shortDate(doc.expiryDate!) : 'No expiry'}',
      )
      ..writeln('Last Updated: ${DateFormatters.shortDate(doc.updatedAt)}');

    if (doc.requirements.isNotEmpty) {
      b.writeln('\nVerification Checklist:');
      for (final r in doc.requirements) {
        b.writeln('- $r');
      }
    }
    if (doc.attachedFiles.isNotEmpty) {
      b.writeln('\nAttached Files:');
      for (final f in doc.attachedFiles) {
        b.writeln('- ${f.fileName} (${f.formattedSize})');
      }
    }
    if (doc.notes.isNotEmpty) {
      b.writeln('\nNotes:\n${doc.notes}');
    }
    return b.toString().trimRight();
  }

  static Future<Directory> _resolveDownloadDirectory() async {
    Directory? dir;
    try {
      dir = await getDownloadsDirectory();
    } catch (_) {
      dir = null;
    }
    dir ??= Directory(
      '${(await getApplicationDocumentsDirectory()).path}${Platform.pathSeparator}VAULTA_Downloads',
    );
    if (!await dir.exists()) {
      await dir.create(recursive: true);
    }
    return dir;
  }

  static Future<void> deleteStoredFile(AttachedFile file) async {
    if (kIsWeb || file.localPath.isEmpty) return;
    try {
      final f = File(file.localPath);
      if (await f.exists()) {
        await f.delete();
      }
    } catch (_) {
      // Ignore cleanup errors for missing/external paths.
    }
  }

  static String _sanitizeFileName(String name) =>
      name.replaceAll(RegExp(r'[^\w.\-]'), '_');

  static String _extractExtension(String name) {
    final idx = name.lastIndexOf('.');
    if (idx == -1 || idx == name.length - 1) return 'file';
    return name.substring(idx + 1).toLowerCase();
  }
}
