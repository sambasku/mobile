import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart'
    show
        InputBorder,
        InputDecoration,
        Material,
        MaterialType,
        TextAlignVertical,
        TextField,
        TextInputType,
        showModalBottomSheet;

import '../config/markdown_editor_strings.dart';
import '../renderer/markdown_plain_text_preview.dart';
import '../renderer/sambasku_markdown_view.dart';
import '../syntax/markdown_syntax.dart';
import 'markdown_image_sheet.dart';
import 'markdown_inline_edit_bar.dart';
import 'markdown_link_sheet.dart';
import 'markdown_table_sheet.dart';
import 'markdown_toolbar.dart';

/// Callback pilih + unggah gambar berbasis alur host (mis. bottom sheet picker).
///
/// Host memanggil [onUploadingChanged] saat proses upload mulai/selesai,
/// [onUploaded] dengan URL HTTPS publik saat sukses, atau [onError] saat gagal.
/// Jika user membatalkan pemilihan file, host cukup tidak memanggil apa pun.
typedef MarkdownPickAndUploadImage = void Function(
  BuildContext context, {
  required ValueChanged<bool> onUploadingChanged,
  required ValueChanged<String> onUploaded,
  required ValueChanged<Object> onError,
});

/// Builder pratinjau Markdown (default: [SambaskuMarkdownView]).
typedef MarkdownPreviewBuilder =
    Widget Function(BuildContext context, String md);

/// Wrapper opsional di sekitar layar editor (mis. KeyboardDismissExclusion).
typedef MarkdownEditorWrapper = Widget Function(BuildContext context, Widget child);

/// Halaman editor Markdown full-screen: toolbar format, sisip gambar, preview.
///
/// Selesai -> `Navigator.pop(context, markdown)`. Batal -> `pop(null)`.
class MarkdownEditorPage extends StatefulWidget {
  const MarkdownEditorPage({
    super.key,
    this.initialMarkdown = '',
    this.onChanged,
    this.onPickAndUploadImage,
    this.previewBuilder,
    this.editorWrapper,
    this.title,
    this.hintText,
    this.formattingEnabled = true,
    this.showUndo = true,
    this.showRedo = true,
    this.showBold = true,
    this.showItalic = true,
    this.showStrike = true,
    this.showHeading = true,
    this.showList = true,
    this.showTable = true,
    this.showQuote = true,
    this.showCode = true,
    this.showHr = true,
    this.showLink = true,
    this.showImage = true,
    this.showPreview = true,
    this.trailingTools,
    this.doneLabel,
    this.onSubmit,
    this.hasExternalUnsavedChanges,
    this.strings = const SambaskuMarkdownStrings(),
  });

  final String initialMarkdown;

  /// Dipanggil setiap kali isi teks Markdown berubah (bukan sekadar pindah kursor).
  /// Berguna untuk auto-save draft di form induk saat editor masih terbuka.
  final ValueChanged<String>? onChanged;
  final MarkdownPickAndUploadImage? onPickAndUploadImage;
  final MarkdownPreviewBuilder? previewBuilder;
  final MarkdownEditorWrapper? editorWrapper;
  final String? title;
  final String? hintText;

  /// Kalau false: editor teks penuh tanpa tombol format/gambar/bar inline.
  /// Undo/redo + preview tetap. Cocok untuk cuplikan lirik/dialog.
  final bool formattingEnabled;
  final bool showUndo;
  final bool showRedo;
  final bool showBold;
  final bool showItalic;
  final bool showStrike;
  final bool showHeading;
  final bool showList;
  final bool showTable;
  final bool showQuote;
  final bool showCode;
  final bool showHr;
  final bool showLink;
  final bool showImage;
  final bool showPreview;
  final List<Widget>? trailingTools;
  final String? doneLabel;
  final Future<void> Function(String markdown)? onSubmit;

  /// Perubahan di luar editor (mis. pin lokasi) yang ikut memicu konfirmasi keluar.
  final bool Function()? hasExternalUnsavedChanges;
  final SambaskuMarkdownStrings strings;

  @override
  State<MarkdownEditorPage> createState() => _MarkdownEditorPageState();
}

class _MarkdownEditorPageState extends State<MarkdownEditorPage> {
  late final TextEditingController _controller;
  late String _lastNotifiedText;
  final FocusNode _focusNode = FocusNode();
  final GlobalKey _fieldKey = GlobalKey();
  final UndoHistoryController _undoController = UndoHistoryController();

  // Status pointer-down terakhir di field: dipakai [_onFieldTap] untuk
  // membedakan "tap saat kursor aktif" dari "tap yang menyalakan kursor".
  bool _downWasFocused = false;
  Offset _downPosition = Offset.zero;

  TextSelection? _preservedSelection;

  bool _previewing = false;
  bool _uploading = false;
  bool _submitting = false;
  bool _allowPop = false;
  bool _exitSheetOpen = false;

  _InlineCaretTarget? _inlineTarget;

  SambaskuMarkdownStrings get _s => widget.strings;

  @override
  void initState() {
    super.initState();
    _lastNotifiedText = widget.initialMarkdown;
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
    final text = _controller.text;
    if (text != _lastNotifiedText) {
      _lastNotifiedText = text;
      widget.onChanged?.call(text);
    }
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

  bool get _hasUnsavedChanges =>
      _controller.text != widget.initialMarkdown ||
      (widget.hasExternalUnsavedChanges?.call() ?? false);

  void _done() {
    _allowPop = true;
    Navigator.of(context).pop(_controller.text);
  }

  void _discardAndExit() {
    _allowPop = true;
    Navigator.of(context).pop();
  }

  Future<_EditorExitAction?> _confirmExitSheet({required bool onSubmitMode}) {
    return showModalBottomSheet<_EditorExitAction>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) => Padding(
        padding: MediaQuery.of(sheetContext).viewInsets,
        child: SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FTileGroup(
                children: [
                  FTile(
                    title: Text(_s.editorExitConfirmTitle),
                    subtitle: Text(
                      onSubmitMode
                          ? _s.editorExitDiscardConfirmBody
                          : _s.editorExitConfirmBody,
                    ),
                  ),
                  FTile(
                    title: const SizedBox.shrink(),
                    suffix: FButton(
                      variant: onSubmitMode
                          ? FButtonVariant.destructive
                          : FButtonVariant.primary,
                      onPress: () => Navigator.of(sheetContext).pop(
                        onSubmitMode
                            ? _EditorExitAction.discard
                            : _EditorExitAction.save,
                      ),
                      child: Text(
                        onSubmitMode
                            ? _s.editorExitDiscard
                            : _s.editorExitSave,
                      ),
                    ),
                  ),
                  FTile(
                    title: const SizedBox.shrink(),
                    suffix: FButton(
                      variant: FButtonVariant.secondary,
                      onPress: () => Navigator.of(sheetContext)
                          .pop(_EditorExitAction.stay),
                      child: Text(
                        onSubmitMode
                            ? _s.editorExitContinueWriting
                            : _s.editorExitStay,
                      ),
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

  /// Back (header, tombol sistem, swipe iOS): tanpa perubahan langsung keluar;
  /// ada perubahan = konfirmasi, "Keluar" menyimpan draf lewat pop(teks).
  Future<void> _onBack() async {
    if (_uploading || _submitting || _exitSheetOpen) return;
    if (!_hasUnsavedChanges) {
      _discardAndExit();
      return;
    }
    final onSubmitMode = widget.onSubmit != null;
    _exitSheetOpen = true;
    final _EditorExitAction? action;
    try {
      action = await _confirmExitSheet(onSubmitMode: onSubmitMode);
    } finally {
      _exitSheetOpen = false;
    }
    if (!mounted) return;
    if (onSubmitMode) {
      if (action == _EditorExitAction.discard) _discardAndExit();
    } else if (action == _EditorExitAction.save) {
      _done();
    }
  }

  Future<void> _openQuickPreview(Widget Function(BuildContext, String) builder) {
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
                    _s.editorPreview,
                    style: context.theme.typography.body.md.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Expanded(
                    child: SingleChildScrollView(
                      child: md.trim().isEmpty
                          ? Text(
                              _s.editorEmptyPreview,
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

  Future<T?> _showOptionSheet<T>({
    required String title,
    required IconData icon,
    required List<({T value, String label})> items,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      builder: (sheetContext) {
        final theme = sheetContext.theme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Icon(icon, size: 16, color: theme.colors.mutedForeground),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        title,
                        style: theme.typography.body.sm.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                FTileGroup(
                  children: [
                    for (final item in items)
                      FTile(
                        title: Text(item.label),
                        onPress: () =>
                            Navigator.of(sheetContext).pop(item.value),
                      ),
                  ],
                ),
              ],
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

  RenderEditable? _findRenderEditable() {
    RenderEditable? found;
    void visit(RenderObject node) {
      if (found != null) return;
      if (node is RenderEditable) {
        found = node;
        return;
      }
      node.visitChildren(visit);
    }

    final root = _fieldKey.currentContext?.findRenderObject();
    if (root != null) visit(root);
    return found;
  }

  /// True bila [globalPosition] jatuh di bawah baris teks terakhir.
  bool _isBlankArea(Offset globalPosition) {
    final editable = _findRenderEditable();
    if (editable == null || !editable.hasSize) return false;
    final caret = editable.getLocalRectForCaret(
      TextPosition(offset: _controller.text.length),
    );
    return editable.globalToLocal(globalPosition).dy > caret.bottom;
  }

  /// Editor full area: kursor aktif lalu tap area kosong = tutup keyboard
  /// (iOS tidak punya tombol back). Dipanggil setelah requestKeyboard bawaan
  /// TextField, jadi `hide` selalu menyusul `show`.
  void _onFieldTap() {
    if (!_downWasFocused || !_isBlankArea(_downPosition)) return;
    _focusNode.unfocus();
    SystemChannels.textInput.invokeMethod<void>('TextInput.hide').catchError(
      (Object _) {
        // Fail-soft: platform tanpa channel ini.
      },
    );
  }

  void _ensureFocus() {
    if (!_focusNode.hasFocus) {
      _focusNode.requestFocus();
    }
  }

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
    final level = await _showOptionSheet<int>(
      title: _s.editorHeadingPick,
      icon: FLucideIcons.heading,
      items: [
        (value: 1, label: _s.editorHeading1),
        (value: 2, label: _s.editorHeading2),
        (value: 3, label: _s.editorHeading3),
      ],
    );
    if (level == null || !mounted) return;
    _runFormat(
      () => MarkdownSyntax.setHeadingLine(_controller, level: level),
    );
  }

  Future<void> _onList() async {
    _preserveSelection();
    final ordered = await _showOptionSheet<bool>(
      title: _s.editorListPick,
      icon: FLucideIcons.list,
      items: [
        (value: false, label: _s.editorListBullet),
        (value: true, label: _s.editorListOrdered),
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
      strings: _s,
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
    final existing =
        _inlineTarget?.kind == _InlineKind.link ? _inlineTarget : null;
    final result = await showMarkdownLinkEditSheet(
      context,
      initialLabel: existing?.label ?? _selectedText(),
      initialUrl: existing?.url ?? '',
      editing: existing != null,
      strings: _s,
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
    final existing =
        _inlineTarget?.kind == _InlineKind.image ? _inlineTarget : null;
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
      strings: _s,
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
    final pickAndUpload = widget.onPickAndUploadImage;
    if (pickAndUpload == null || _uploading) return;
    _preserveSelection();

    pickAndUpload(
      context,
      onUploadingChanged: (busy) {
        if (mounted) setState(() => _uploading = busy);
      },
      onUploaded: (url) {
        if (!mounted || url.trim().isEmpty) return;
        final alt = (keepAlt != null && keepAlt.trim().isNotEmpty)
            ? keepAlt
            : _s.editorImageAlt;
        final md = MarkdownSyntax.formatImage(alt: alt, url: url.trim());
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
              url: url.trim(),
              alt: alt,
            ),
          );
        }
      },
      onError: (error) {
        if (!mounted) return;
        final raw = error.toString().trim();
        final message = raw.isNotEmpty
            ? raw.replaceFirst(RegExp(r'^[A-Za-z]+Exception:\s*'), '')
            : _s.editorUploadFailed;
        showFToast(
          context: context,
          title: Text(message.isNotEmpty ? message : _s.editorUploadFailed),
          variant: FToastVariant.destructive,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final md = _controller.text;
    final previewBuilder =
        widget.previewBuilder ??
        (BuildContext ctx, String data) => widget.formattingEnabled
            ? SambaskuMarkdownView(
                data: data,
                strings: _s,
              )
            : MarkdownPlainTextPreview(data: data);
    final undoValue = _undoController.value;

    final body = PopScope(
      canPop: _allowPop,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _onBack();
      },
      child: FScaffold(
        header: FHeader.nested(
          title: Text(widget.title ?? _s.editorTitle),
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
              onPress: (_uploading || _submitting)
                  ? null
                  : () async {
                      final md = _controller.text;
                      final submit = widget.onSubmit;
                      if (submit != null) {
                        setState(() => _submitting = true);
                        try {
                          await submit(md);
                        } finally {
                          if (mounted) setState(() => _submitting = false);
                        }
                      } else {
                        _done();
                      }
                    },
              prefix: (_uploading || _submitting)
                  ? const FCircularProgress()
                  : null,
              child: Text(widget.doneLabel ?? _s.editorDone),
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
                              _s.editorEmptyPreview,
                              style: theme.typography.body.sm.copyWith(
                                color: theme.colors.mutedForeground,
                              ),
                            )
                          : previewBuilder(context, md),
                    )
                  : Material(
                      type: MaterialType.transparency,
                      child: Listener(
                        onPointerDown: (event) {
                          _downWasFocused = _focusNode.hasFocus;
                          _downPosition = event.position;
                        },
                        child: TextField(
                          key: _fieldKey,
                          onTap: _onFieldTap,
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
                            // Selalu ada zona kosong di bawah baris terakhir
                            // untuk tap-tutup-keyboard (dokumen panjang juga).
                            contentPadding: const EdgeInsets.only(bottom: 120),
                            hintText: widget.hintText ?? _s.editorHint,
                            hintStyle: theme.typography.body.sm.copyWith(
                              color: theme.colors.mutedForeground,
                            ),
                          ),
                        ),
                      ),
                    ),
            ),
            if (widget.formattingEnabled &&
                !_previewing &&
                _inlineTarget != null)
              _buildInlineEditBar(),
            MarkdownToolbar(
              previewing: _previewing,
              uploading: _uploading,
              canUndo: undoValue.canUndo,
              canRedo: undoValue.canRedo,
              imageEnabled: widget.onPickAndUploadImage != null,
              formattingEnabled: widget.formattingEnabled,
              showUndo: widget.showUndo,
              showRedo: widget.showRedo,
              showBold: widget.showBold,
              showItalic: widget.showItalic,
              showStrike: widget.showStrike,
              showHeading: widget.showHeading,
              showList: widget.showList,
              showTable: widget.showTable,
              showQuote: widget.showQuote,
              showCode: widget.showCode,
              showHr: widget.showHr,
              showLink: widget.showLink,
              showImage: widget.showImage,
              showPreview: widget.showPreview,
              trailingTools: widget.trailingTools,
              strings: _s,
              onPreserveSelection: _preserveSelection,
              onUndo: _onUndo,
              onRedo: _onRedo,
              onBold: _onBold,
              onItalic: _onItalic,
              onStrike: _onStrike,
              onHeading: _onHeading,
              onList: _onList,
              onTable: _onTable,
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
    );

    final withSwipeBack = defaultTargetPlatform == TargetPlatform.iOS
        ? Stack(
            children: [
              body,
              // canPop false mematikan swipe-back bawaan iOS: tangkap sendiri
              // dari tepi kiri dan arahkan ke konfirmasi yang sama.
              Positioned(
                left: 0,
                top: 0,
                bottom: 0,
                width: 20,
                child: GestureDetector(
                  behavior: HitTestBehavior.translucent,
                  onHorizontalDragEnd: (details) {
                    if ((details.primaryVelocity ?? 0) > 300) _onBack();
                  },
                ),
              ),
            ],
          )
        : body;

    return widget.editorWrapper?.call(context, withSwipeBack) ?? withSwipeBack;
  }

  Widget _buildInlineEditBar() {
    final target = _inlineTarget!;
    switch (target.kind) {
      case _InlineKind.table:
        final rows = target.rows ?? const [];
        final cols = rows.isEmpty ? 0 : rows.first.length;
        return MarkdownInlineEditBar(
          icon: FLucideIcons.table,
          summary: _s.tableSize(rows.length, cols),
          editLabel: _s.editorTableEdit,
          removeLabel: _s.editorTableRemove,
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
          editLabel: _s.editorLinkEdit,
          removeLabel: _s.editorLinkRemove,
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
          editLabel: _s.editorImageEdit,
          removeLabel: _s.editorImageRemove,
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

enum _EditorExitAction { save, stay, discard }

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
