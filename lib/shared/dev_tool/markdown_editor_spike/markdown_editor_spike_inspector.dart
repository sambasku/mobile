import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart'
    show Color, IconData, MaterialPageRoute;
import 'package:sambasku_markdown/sambasku_markdown.dart';

import '../../../l10n/app_localizations.dart';
import '../../utils/image_sheet_drawer.dart';
import '../../widgets/keyboard_dismiss_exclusion.dart';
import '../../widgets/markdown/app_markdown_strings.dart';
import '../../widgets/markdown/app_markdown_view.dart';
import '../../widgets/markdown_editor/spike/markdown_spike_harness.dart';
import '../dev_tool_group.dart';
import '../dev_tool_inspector.dart';

/// DevTool: uji tiga engine editor markdown (hybrid / super_editor / appflowy).
class MarkdownEditorSpikeInspector extends DevToolGroup {
  MarkdownEditorSpikeInspector()
      : super(
          name: 'Markdown Editor Spike',
          description:
              'Uji Hybrid, Super Editor, AppFlowy (body_md + cover dual)',
          icon: FLucideIcons.pencilLine,
          color: const Color(0xFF0F766E),
          children: [
            _HybridSpikeInspector(),
            _SuperEditorSpikeInspector(),
            _AppFlowySpikeInspector(),
          ],
        );
}

Future<String?> _openSpikeEditor(
  BuildContext ctx, {
  required String title,
  required String initialMarkdown,
  required Future<String> Function(File file) uploadImage,
}) {
  final strings = appMarkdownStrings(AppLocalizations.of(ctx));
  return Navigator.of(ctx).push<String>(
    MaterialPageRoute(
      builder: (_) => MarkdownEditorPage(
        initialMarkdown: initialMarkdown,
        title: title,
        strings: strings,
        previewBuilder: (_, md) => AppMarkdownView(data: md),
        editorWrapper: (_, child) => KeyboardDismissExclusion(child: child),
        onPickAndUploadImage: (
          pickCtx, {
          required onUploadingChanged,
          required onUploaded,
          required onError,
        }) {
          showImageSheetDrawer(
            pickCtx,
            filePicker: false,
            mediaExplorerPicker: false,
            maxWidth: 2048,
            maxHeight: 2048,
            imageQuality: 92,
            onPicked: (file) async {
              onUploadingChanged(true);
              try {
                final url = await uploadImage(file);
                onUploaded(url);
              } catch (error) {
                onError(error);
              } finally {
                onUploadingChanged(false);
              }
            },
          );
        },
      ),
    ),
  );
}

class _HybridSpikeInspector extends DevToolInspector {
  @override
  String get name => 'Hybrid (Forui)';

  @override
  String get description => 'Editor sekarang + sheet tabel visual add row/col';

  @override
  IconData get icon => FLucideIcons.panelsTopLeft;

  @override
  Color get color => const Color(0xFF2563EB);

  @override
  Widget buildPage(BuildContext context) {
    return MarkdownSpikeHarness(
      engineLabel: 'Hybrid',
      openEditor: (ctx, {required initialMarkdown, required uploadImage}) =>
          _openSpikeEditor(
            ctx,
            title: 'Hybrid editor',
            initialMarkdown: initialMarkdown,
            uploadImage: uploadImage,
          ),
    );
  }
}

class _SuperEditorSpikeInspector extends DevToolInspector {
  @override
  String get name => 'Super Editor';

  @override
  String get description =>
      'Belum digabung (pasang super_editor). Sementara Hybrid.';

  @override
  IconData get icon => FLucideIcons.sparkles;

  @override
  Color get color => const Color(0xFF7C3AED);

  @override
  Widget buildPage(BuildContext context) {
    return MarkdownSpikeHarness(
      engineLabel: 'Super Editor (fallback Hybrid)',
      openEditor: (ctx, {required initialMarkdown, required uploadImage}) =>
          _openSpikeEditor(
            ctx,
            title: 'Super Editor fallback',
            initialMarkdown: initialMarkdown,
            uploadImage: uploadImage,
          ),
    );
  }
}

class _AppFlowySpikeInspector extends DevToolInspector {
  @override
  String get name => 'AppFlowy';

  @override
  String get description =>
      'Belum digabung (pasang appflowy_editor). Sementara Hybrid.';

  @override
  IconData get icon => FLucideIcons.layoutGrid;

  @override
  Color get color => const Color(0xFFEA580C);

  @override
  Widget buildPage(BuildContext context) {
    return MarkdownSpikeHarness(
      engineLabel: 'AppFlowy (fallback Hybrid)',
      openEditor: (ctx, {required initialMarkdown, required uploadImage}) =>
          _openSpikeEditor(
            ctx,
            title: 'AppFlowy fallback',
            initialMarkdown: initialMarkdown,
            uploadImage: uploadImage,
          ),
    );
  }
}
