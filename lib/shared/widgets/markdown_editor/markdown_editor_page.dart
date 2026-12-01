import 'dart:io';

import 'package:material_ui/material_ui.dart'
    show
        InputBorder,
        InputDecoration,
        Material,
        MaterialType,
        showModalBottomSheet,
        TextAlignVertical,
        TextField,
        TextInputType;
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

import '../../../l10n/app_localizations.dart';
import '../../utils/image_sheet_drawer.dart';
import '../option_picker_sheet.dart';
import '../sambasku_markdown.dart';
import 'markdown_image_sheet.dart';
import 'markdown_inline_edit_bar.dart';
import 'markdown_link_sheet.dart';
import 'markdown_syntax.dart';
import 'markdown_table_sheet.dart';
import '../keyboard_dismiss_exclusion.dart';
import 'markdown_toolbar.dart';

/// Callback unggah gambar; kembalikan URL HTTPS publik.
typedef MarkdownImageUpload = Future<String> Function(File file);

/// Builder pratinjau Markdown (default: [SambaskuMarkdown]).
typedef MarkdownPreviewBuilder =
    Widget Function(BuildContext context, String md);

/// Halaman editor Markdown full-screen: toolbar format, sisip gambar, preview.
///
/// Isolasi fitur: tidak mengimpor encyclopedia. Upload lewat [uploadImage];
/// selesai → `Navigator.pop(context, markdown)`.
class MarkdownEditorPage extends StatefulWidget {
  const MarkdownEditorPage({
    super.key,
    this.initialMarkdown = '',
    this.uploadImage,
    this.previewBuilder,
    this.title,
  });

  final String initialMarkdown;
  final MarkdownImageUpload? uploadImage;
  final MarkdownPreviewBuilder? previewBuilder;
  final String? title;

  @override
  State<MarkdownEditorPage> createState() => _MarkdownEditorPageState();
}

class _MarkdownEditorPageState extends State<MarkdownEditorPage> {
  late final TextEditingController _controller;
  final FocusNode _focusNode = FocusNode();
  final UndoHistoryController _undoController = UndoHistoryController();

  /// Seleksi terakhir sebelum pointer turun di toolbar (hindari hilang saat tap).
  TextSelection? _preservedSelection;

  bool _previewing = false;
  bool _uploading = false;
  bool _allowPop = false;

  /// Target inline di caret: gambar > tautan > tabel.
  _InlineCaretTarget? _inlineTarget;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialMarkdown);
    _controller.addListener(_onControllerChanged);
    _undoController.addListener(_onUndoStateChanged);
    _syncInlineTarget();
  }

  void _onUndoStateChanged() {
    if (mounted) setState(() {});
  }

  void _onControllerChanged() {
    _syncInlineTarget();
  }

  void _syncInlineTarget() {
    final selection = _controller.selection;
    final offset = selection.isValid
        ? selection.baseOffset
        : _controller.text.length;
    final text = _controller.text;
    final o = offset.clamp(0, text.length);
    final image = MarkdownSyntax.findImageAround(text, o);
    final link = image == null ? MarkdownSyntax.findLinkAround(text, o) : null;
    final table = (image == null && link == null)
        ? MarkdownSyntax.findTableAround(text, o)
        : null;
    final next = image != null
        ? _InlineCaretTarget.image(image)
        : link != null
            ? _InlineCaretTarget.link(link)
            : table != null
                ? _InlineCaretTarget.table(
                    start: table.start,
                    end: table.end,
                    rows: table.rows,
                  )
                : null;
    if (_inlineTarget == next) return;
    if (!mounted) {
      _inlineTarget = next;
      return;
    }
    setState(() => _inlineTarget = next);
  }

  @override
  void dispose() {
    _controller.removeListener(_onControllerChanged);
    _undoController.removeListener(_onUndoStateChanged);
    _undoController.dispose();
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _hasUnsavedChanges => _controller.text != widget.initialMarkdown;

  void _done() {
    _allowPop = true;
    Navigator.of(context).pop(_controller.text);
  }

  void _discardAndExit() {
    _allowPop = true;
    Navigator.of(context).pop();
  }

  Future<_EditorExitAction?> _confirmExitSheet() {
    final l10n = AppLocalizations.of(context);
    return showModalBottomSheet<_EditorExitAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: MediaQuery.of(sheetContext).viewInsets,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FTileGroup(
              children: [
                FTile(
                  title: Text(l10n.mdEditorExitConfirmTitle),
                  subtitle: Text(l10n.mdEditorExitConfirmBody),
                ),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    onPress: () =>
                        Navigator.of(sheetContext).pop(_EditorExitAction.save),
                    child: Text(l10n.mdEditorExitSave),
                  ),
                ),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    variant: FButtonVariant.destructive,
                    onPress: () => Navigator.of(
                      sheetContext,
                    ).pop(_EditorExitAction.discard),
                    child: Text(l10n.mdEditorExitDiscard),
                  ),
                ),
                FTile(
                  title: const SizedBox.shrink(),
                  suffix: FButton(
                    onPress: () =>
                        Navigator.of(sheetContext).pop(_EditorExitAction.stay),
                    child: Text(l10n.commonCancel),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _onBack() async {
    if (_uploading) return;
    if (!_hasUnsavedChanges) {
      _discardAndExit();
      return;
    }
    final action = await _confirmExitSheet();
    if (!mounted) return;
    if (action == _EditorExitAction.save) {
      _done();
      return;
    }
    if (action == _EditorExitAction.discard) {
      _discardAndExit();
    }
  }

  Future<void> _openQuickPreview(Widget Function(BuildContext, String) builder) {
    final l10n = AppLocalizations.of(context);
    final md = _controller.text;
    return showModalBottomSheet<void>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final height = MediaQuery.sizeOf(sheetContext).height * 0.72;
        return SafeArea(
          top: false,
          child: SizedBox(
            height: height,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    l10n.mdEditorPreview,
                    style: context.theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: md.trim().isEmpty
                          ? Text(
                              l10n.mdEditorEmptyPreview,
                              style: context.theme.typography.body.sm.copyWith(
                                color: context.theme.colors.mutedForeground,
                              ),
                            )
                          : builder(sheetContext, md),
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _preserveSelection() {
    final selection = _controller.selection;
    if (selection.isValid) {
      _preservedSelection = selection;
    }
  }

  void _restoreSelectionIfNeeded() {
    final saved = _preservedSelection;
    if (saved == null || !saved.isValid) return;
    final textLen = _controller.text.length;
    final start = saved.start.clamp(0, textLen);
    final end = saved.end.clamp(0, textLen);
    _controller.selection = TextSelection(baseOffset: start, extentOffset: end);
  }

  void _ensureFocus() {
    if (!_focusNode.hasFocus) {
      _focusNode.requestFocus();
    }
  }

  /// Jalankan aksi format dengan seleksi yang diawetkan dari pointer-down.
  void _runFormat(VoidCallback action) {
    _restoreSelectionIfNeeded();
    _ensureFocus();
    action();
    _preservedSelection = _controller.selection;
  }

  void _onUndo() {
    _ensureFocus();
    _undoController.undo();
  }

  void _onRedo() {
    _ensureFocus();
    _undoController.redo();
  }

  void _onBold() {
    _runFormat(
      () => MarkdownSyntax.wrap(_controller, left: '**', right: '**'),
    );
  }

  void _onItalic() {
    _runFormat(
      () => MarkdownSyntax.wrap(_controller, left: '_', right: '_'),
    );
  }

  void _onStrike() {
    _runFormat(
      () => MarkdownSyntax.wrap(_controller, left: '~~', right: '~~'),
    );
  }

  Future<void> _onHeading() async {
    _preserveSelection();
    final l10n = AppLocalizations.of(context);
    final level = await showOptionPickerSheet<int>(
      context,
      title: l10n.mdEditorHeadingPick,
      icon: FLucideIcons.heading,
      items: [
        OptionPickerItem(value: 1, label: l10n.mdEditorHeading1),
        OptionPickerItem(value: 2, label: l10n.mdEditorHeading2),
        OptionPickerItem(value: 3, label: l10n.mdEditorHeading3),
      ],
    );
    if (level == null || !mounted) return;
    _runFormat(
      () => MarkdownSyntax.setHeadingLine(_controller, level: level),
    );
  }

  Future<void> _onList() async {
    _preserveSelection();
    final l10n = AppLocalizations.of(context);
    final ordered = await showOptionPickerSheet<bool>(
      context,
      title: l10n.mdEditorListPick,
      icon: FLucideIcons.list,
      items: [
        OptionPickerItem(value: false, label: l10n.mdEditorListBullet),
        OptionPickerItem(value: true, label: l10n.mdEditorListOrdered),
      ],
    );
    if (ordered == null || !mounted) return;
    _runFormat(
      () => MarkdownSyntax.setListLines(_controller, ordered: ordered),
    );
  }

  Future<void> _onTable() async {
    _preserveSelection();
    final offset = (_preservedSelection ?? _controller.selection).isValid
        ? (_preservedSelection ?? _controller.selection).baseOffset
        : _controller.text.length;
    final found = MarkdownSyntax.findNearestTable(_controller.text, offset);
    final rows = await showMarkdownTableSheet(
      context,
      initialRows: found?.rows,
    );
    if (rows == null || !mounted) return;
    _runFormat(
      () => MarkdownSyntax.applyTable(
        _controller,
        rows: rows,
        aroundOffset: offset,
        replaceStart: found?.start,
        replaceEnd: found?.end,
      ),
    );
  }

  void _onRemoveTable() {
    final target = _inlineTarget;
    if (target == null || target.kind != _InlineKind.table) return;
    _runFormat(
      () => MarkdownSyntax.removeSpan(
        _controller,
        start: target.start,
        end: target.end,
      ),
    );
  }

  void _onQuote() {
    _runFormat(() => MarkdownSyntax.setBlockquoteLines(_controller));
  }

  void _onCode() {
    _runFormat(() => MarkdownSyntax.wrapOrFenceCode(_controller));
  }

  void _onHr() {
    _runFormat(() => MarkdownSyntax.insertHorizontalRule(_controller));
  }

  Future<void> _onLink() async {
    _preserveSelection();
    final existing = _inlineTarget?.kind == _InlineKind.link
        ? _inlineTarget
        : null;
    final result = await showMarkdownLinkSheet(
      context,
      initialLabel: existing?.label ?? _selectedText(),
      initialUrl: existing?.url ?? '',
      editing: existing != null,
    );
    if (result == null || !mounted) return;
    if (result is MarkdownLinkSheetRemove && existing != null) {
      _runFormat(
        () => MarkdownSyntax.removeSpan(
          _controller,
          start: existing.start,
          end: existing.end,
        ),
      );
      return;
    }
    if (result is! MarkdownLinkSheetSave) return;
    final md = MarkdownSyntax.formatLink(
      label: result.label,
      url: result.url,
    );
    if (existing != null) {
      _runFormat(
        () => MarkdownSyntax.replaceSpan(
          _controller,
          start: existing.start,
          end: existing.end,
          replacement: md,
        ),
      );
      return;
    }
    _runFormat(() => MarkdownSyntax.insert(_controller, md));
  }

  String _selectedText() {
    final value = _controller.value;
    final selection = _preservedSelection ?? value.selection;
    if (!selection.isValid || selection.isCollapsed) return '';
    final text = value.text;
    final start = selection.start.clamp(0, text.length);
    final end = selection.end.clamp(0, text.length);
    return text.substring(start, end);
  }

  Future<void> _onImage() async {
    final existing = _inlineTarget?.kind == _InlineKind.image
        ? _inlineTarget
        : null;
    if (existing != null) {
      await _onEditImage(existing);
      return;
    }
    await _pickAndInsertImage();
  }

  Future<void> _onEditImage(_InlineCaretTarget existing) async {
    final result = await showMarkdownImageSheet(
      context,
      initialAlt: existing.alt ?? '',
      url: existing.url ?? '',
    );
    if (result == null || !mounted) return;
    if (result is MarkdownImageSheetRemove) {
      _runFormat(
        () => MarkdownSyntax.removeSpan(
          _controller,
          start: existing.start,
          end: existing.end,
        ),
      );
      return;
    }
    if (result is MarkdownImageSheetSaveAlt) {
      final md = MarkdownSyntax.formatImage(
        alt: result.alt,
        url: existing.url ?? '',
      );
      _runFormat(
        () => MarkdownSyntax.replaceSpan(
          _controller,
          start: existing.start,
          end: existing.end,
          replacement: md,
        ),
      );
      return;
    }
    if (result is MarkdownImageSheetReplace) {
      await _pickAndInsertImage(
        replaceStart: existing.start,
        replaceEnd: existing.end,
        keepAlt: existing.alt,
      );
    }
  }

  Future<void> _pickAndInsertImage({
    int? replaceStart,
    int? replaceEnd,
    String? keepAlt,
  }) async {
    final upload = widget.uploadImage;
    if (upload == null || _uploading) return;
    final l10n = AppLocalizations.of(context);
    _preserveSelection();

    showImageSheetDrawer(
      context,
      filePicker: false,
      mediaExplorerPicker: false,
      // Artikel butuh detail teks/ilustrasi lebih tajam dari default kontribusi.
      maxWidth: 2048,
      maxHeight: 2048,
      imageQuality: 92,
      onPicked: (file) async {
        if (!mounted) return;
        setState(() => _uploading = true);
        try {
          final url = await upload(file);
          if (!mounted) return;
          final alt = (keepAlt != null && keepAlt.trim().isNotEmpty)
              ? keepAlt
              : l10n.mdEditorImageAlt;
          final md = MarkdownSyntax.formatImage(alt: alt, url: url);
          if (replaceStart != null && replaceEnd != null) {
            _runFormat(
              () => MarkdownSyntax.replaceSpan(
                _controller,
                start: replaceStart,
                end: replaceEnd,
                replacement: md,
              ),
            );
          } else {
            _runFormat(
              () => MarkdownSyntax.insertImage(
                _controller,
                url: url,
                alt: alt,
              ),
            );
          }
        } catch (error) {
          if (!mounted) return;
          final raw = error.toString().trim();
          final message = raw.isNotEmpty
              ? raw.replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '')
              : l10n.mdEditorUploadFailed;
          showFToast(
            context: context,
            title: Text(message.isNotEmpty ? message : l10n.mdEditorUploadFailed),
            variant: FToastVariant.destructive,
          );
        } finally {
          if (mounted) setState(() => _uploading = false);
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final md = _controller.text;
    final previewBuilder =
        widget.previewBuilder ??
        (BuildContext ctx, String data) => SambaskuMarkdown(data: data);
    final undoValue = _undoController.value;

    return KeyboardDismissExclusion(
      child: PopScope(
        canPop: _allowPop,
        onPopInvokedWithResult: (didPop, _) {
          if (didPop) return;
          _onBack();
        },
        child: FScaffold(
        header: FHeader.nested(
        title: Text(widget.title ?? l10n.mdEditorTitle),
        prefixes: [
          FHeaderAction.back(onPress: _onBack),
        ],
        suffixes: [
          FHeaderAction(
            icon: Icon(
              _previewing ? FLucideIcons.pencil : FLucideIcons.eye,
            ),
            onPress: _uploading
                ? null
                : () => setState(() => _previewing = !_previewing),
          ),
        ],
      ),
        footer: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
          child: FButton(
            onPress: _uploading ? null : _done,
            prefix: _uploading ? const FCircularProgress() : null,
            child: Text(l10n.mdEditorDone),
          ),
        ),
      ),
        child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: _previewing
                ? SingleChildScrollView(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: md.trim().isEmpty
                        ? Text(
                            l10n.mdEditorEmptyPreview,
                            style: theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          )
                        : previewBuilder(context, md),
                  )
                // TextField Material butuh ancestor Material di pohon Forui.
                : Material(
                    type: MaterialType.transparency,
                    child: TextField(
                      controller: _controller,
                      focusNode: _focusNode,
                      undoController: _undoController,
                      maxLines: null,
                      expands: true,
                      textAlignVertical: TextAlignVertical.top,
                      keyboardType: TextInputType.multiline,
                      style: theme.typography.body.sm.copyWith(
                        color: theme.colors.foreground,
                        height: 1.45,
                      ),
                      cursorColor: theme.colors.primary,
                      decoration: InputDecoration(
                        isDense: true,
                        border: InputBorder.none,
                        hintText: l10n.mdEditorHint,
                        hintStyle: theme.typography.body.sm.copyWith(
                          color: theme.colors.mutedForeground,
                        ),
                      ),
                    ),
                  ),
          ),
          if (!_previewing && _inlineTarget != null)
            _buildInlineEditBar(l10n),
          MarkdownToolbar(
            previewing: _previewing,
            uploading: _uploading,
            canUndo: undoValue.canUndo,
            canRedo: undoValue.canRedo,
            imageEnabled: widget.uploadImage != null,
            onPreserveSelection: _preserveSelection,
            onUndo: _onUndo,
            onRedo: _onRedo,
            onBold: _onBold,
            onItalic: _onItalic,
            onStrike: _onStrike,
            onHeading: _onHeading,
            onList: _onList,
            onTable: () {
              _onTable();
            },
            onQuote: _onQuote,
            onCode: _onCode,
            onHr: _onHr,
            onLink: _onLink,
            onImage: _onImage,
            onTogglePreview: () {
              if (_previewing) {
                setState(() => _previewing = false);
                return;
              }
              _openQuickPreview(previewBuilder);
            },
          ),
        ],
        ),
        ),
      ),
    );
  }
}

enum _EditorExitAction { save, discard, stay }

enum _InlineKind { table, link, image }

class _InlineCaretTarget {
  const _InlineCaretTarget._({
    required this.kind,
    required this.start,
    required this.end,
    this.rows,
    this.label,
    this.alt,
    this.url,
  });

  factory _InlineCaretTarget.table({
    required int start,
    required int end,
    required List<List<String>> rows,
  }) =>
      _InlineCaretTarget._(
        kind: _InlineKind.table,
        start: start,
        end: end,
        rows: rows,
      );

  factory _InlineCaretTarget.link(
    ({int start, int end, String label, String url}) hit,
  ) =>
      _InlineCaretTarget._(
        kind: _InlineKind.link,
        start: hit.start,
        end: hit.end,
        label: hit.label,
        url: hit.url,
      );

  factory _InlineCaretTarget.image(
    ({int start, int end, String alt, String url}) hit,
  ) =>
      _InlineCaretTarget._(
        kind: _InlineKind.image,
        start: hit.start,
        end: hit.end,
        alt: hit.alt,
        url: hit.url,
      );

  final _InlineKind kind;
  final int start;
  final int end;
  final List<List<String>>? rows;
  final String? label;
  final String? alt;
  final String? url;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is _InlineCaretTarget &&
        other.kind == kind &&
        other.start == start &&
        other.end == end &&
        other.label == label &&
        other.alt == alt &&
        other.url == url &&
        _sameRows(other.rows, rows);
  }

  @override
  int get hashCode => Object.hash(kind, start, end, label, alt, url);

  static bool _sameRows(List<List<String>>? a, List<List<String>>? b) {
    if (identical(a, b)) return true;
    if (a == null || b == null) return a == b;
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i].length != b[i].length) return false;
      for (var j = 0; j < a[i].length; j++) {
        if (a[i][j] != b[i][j]) return false;
      }
    }
    return true;
  }
}

extension on _MarkdownEditorPageState {
  Widget _buildInlineEditBar(AppLocalizations l10n) {
    final target = _inlineTarget!;
    switch (target.kind) {
      case _InlineKind.table:
        final rows = target.rows ?? const [];
        final cols = rows.isEmpty ? 0 : rows.first.length;
        return MarkdownInlineEditBar(
          icon: FLucideIcons.table,
          summary: l10n.mdEditorTableSize(rows.length, cols),
          editLabel: l10n.mdEditorTableEdit,
          removeLabel: l10n.mdEditorTableRemove,
          enabled: !_uploading,
          onEdit: _onTable,
          onRemove: _onRemoveTable,
        );
      case _InlineKind.link:
        return MarkdownInlineEditBar(
          icon: FLucideIcons.link,
          summary: target.label?.isNotEmpty == true
              ? target.label!
              : (target.url ?? ''),
          editLabel: l10n.mdEditorLinkEdit,
          removeLabel: l10n.mdEditorLinkRemove,
          enabled: !_uploading,
          onEdit: _onLink,
          onRemove: () {
            _runFormat(
              () => MarkdownSyntax.removeSpan(
                _controller,
                start: target.start,
                end: target.end,
              ),
            );
          },
        );
      case _InlineKind.image:
        return MarkdownInlineEditBar(
          icon: FLucideIcons.image,
          summary: target.alt?.isNotEmpty == true
              ? target.alt!
              : (target.url ?? ''),
          editLabel: l10n.mdEditorImageEdit,
          removeLabel: l10n.mdEditorImageRemove,
          enabled: !_uploading,
          onEdit: () => _onEditImage(target),
          onRemove: () {
            _runFormat(
              () => MarkdownSyntax.removeSpan(
                _controller,
                start: target.start,
                end: target.end,
              ),
            );
          },
        );
    }
  }
}
