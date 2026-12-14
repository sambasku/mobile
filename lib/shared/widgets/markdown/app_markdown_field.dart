import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart' show MaterialPageRoute;
import 'package:sambasku_markdown/sambasku_markdown.dart';

import '../../../l10n/app_localizations.dart';
import '../../utils/image_sheet_drawer.dart';
import '../keyboard_dismiss_exclusion.dart';
import 'app_markdown_strings.dart';
import 'app_markdown_uploader.dart';
import 'app_markdown_view.dart';

/// Buka halaman [MarkdownEditorPage] dengan konfigurasi standar SambasKu
/// (l10n ARB, preview sesuai [formattingEnabled], [KeyboardDismissExclusion],
/// dan upload gambar sesuai [imagePurpose] / [imageUploadPath]).
///
/// [formattingEnabled] false → [MarkdownPlainTextPreview] (preserve Enter);
/// true → [AppMarkdownView] (Markdown GFM).
Future<String?> openAppMarkdownEditor(
  BuildContext context, {
  required WidgetRef ref,
  required String initialMarkdown,
  ValueChanged<String>? onChanged,
  String? title,
  String? hintText,
  String? imagePurpose,
  String? imageUploadPath,
  Future<String> Function(File file)? customUpload,
  bool formattingEnabled = true,
}) {
  final l10n = AppLocalizations.of(context);
  final strings = appMarkdownStrings(l10n);

  // Tanpa format: jangan pasang uploader gambar (tombol ikut hilang).
  MarkdownPickAndUploadImage? pickAndUpload;
  if (formattingEnabled && customUpload != null) {
    pickAndUpload = (
      ctx, {
      required onUploadingChanged,
      required onUploaded,
      required onError,
    }) {
      showImageSheetDrawer(
        ctx,
        filePicker: false,
        mediaExplorerPicker: false,
        maxWidth: 2048,
        maxHeight: 2048,
        imageQuality: 92,
        onPicked: (file) async {
          onUploadingChanged(true);
          try {
            final url = await customUpload(file);
            onUploaded(url);
          } catch (error) {
            onError(error);
          } finally {
            onUploadingChanged(false);
          }
        },
      );
    };
  } else if (formattingEnabled && imagePurpose != null) {
    final uploader = ref.read(appMarkdownImageUploaderProvider(l10n));
    pickAndUpload = uploader.buildPickAndUpload(
      purpose: imagePurpose,
      uploadPath: imageUploadPath,
    );
  }

  return Navigator.of(context).push<String>(
    MaterialPageRoute<String>(
      builder: (_) => MarkdownEditorPage(
        initialMarkdown: initialMarkdown,
        onChanged: onChanged,
        title: title ?? strings.editorTitle,
        hintText: hintText,
        strings: strings,
        formattingEnabled: formattingEnabled,
        onPickAndUploadImage: pickAndUpload,
        previewBuilder: formattingEnabled
            ? (_, md) => AppMarkdownView(data: md)
            : (_, md) => MarkdownPlainTextPreview(data: md),
        editorWrapper: (_, child) => KeyboardDismissExclusion(child: child),
      ),
    ),
  );
}

/// Trigger form Markdown siap pakai untuk semua form SambasKu (Ensiklopedia +
/// 7 modul Eksplorasi).
class AppMarkdownField extends ConsumerWidget {
  const AppMarkdownField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.placeholder,
    this.description,
    this.errorText,
    this.editorTitle,
    this.editorHint,
    this.imagePurpose,
    this.imageUploadPath,
    this.enabled = true,
    this.formattingEnabled = true,
  });

  final String label;
  final String value;
  final ValueChanged<String> onChanged;
  final String? placeholder;
  final String? description;
  final String? errorText;
  final String? editorTitle;
  final String? editorHint;
  final String? imagePurpose;
  final String? imageUploadPath;
  final bool enabled;

  /// False = layar editor sama, tanpa tombol format/gambar (teks polos).
  final bool formattingEnabled;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final strings = appMarkdownStrings(l10n);
    return MarkdownFieldTile(
      label: label,
      value: value,
      placeholder: placeholder,
      description: description,
      errorText: errorText,
      enabled: enabled,
      strings: strings,
      onPress: () async {
        final initialValue = value;
        var liveChanged = false;
        final next = await openAppMarkdownEditor(
          context,
          ref: ref,
          initialMarkdown: initialValue,
          title: editorTitle ?? label,
          hintText: editorHint ?? placeholder,
          imagePurpose: imagePurpose,
          imageUploadPath: imageUploadPath,
          formattingEnabled: formattingEnabled,
          onChanged: (draftText) {
            if (!context.mounted) return;
            liveChanged = true;
            onChanged(draftText);
          },
        );
        if (!context.mounted) return;
        if (next != null) {
          onChanged(next);
        } else if (liveChanged) {
          onChanged(initialValue);
        }
      },
    );
  }
}
