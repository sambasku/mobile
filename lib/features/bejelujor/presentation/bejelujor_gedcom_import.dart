import 'dart:convert';
import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:forui/forui.dart';
import 'package:material_ui/material_ui.dart';

import '../../../l10n/app_localizations.dart';
import '../../../shared/utils/error_bottom_sheet.dart';
import '../data/bejelujor_repository.dart';
import '../data/gedcom_parser.dart';
import '../domain/bejelujor_models.dart';

/// Pilih file `.ged` lalu impor. Null kalau pengguna batal atau impor gagal
/// (kesalahan sudah ditampilkan).
Future<GedcomImportResult?> importGedcomFromPicker({
  required BuildContext context,
  required BejelujorRepository repo,
  required String? ownerUserId,
  String? intoTreeId,
  String? title,
  String? currentTreeTitle,
  List<BejelujorTreeSummary> existingTrees = const [],
}) async {
  final l10n = AppLocalizations.of(context);
  try {
    // FileType.any: filter tipe sistem tidak konsisten (iOS UTI, Android MIME),
    // jadi ekstensi dicek di sini.
    final picked = await FilePicker.pickFile(type: FileType.any);
    if (picked == null || !context.mounted) return null;
    if (!picked.name.toLowerCase().endsWith('.ged')) {
      throw GedcomImportException('not_ged');
    }

    final treeTitle = title ?? _titleFromFileName(picked.name);
    var targetTreeId = intoTreeId;
    var createdNew = intoTreeId == null;
    if (intoTreeId == null) {
      final match = _matchingTree(existingTrees, treeTitle);
      if (match != null) {
        final choice = await _askDuplicate(context, treeTitle);
        if (choice == null || !context.mounted) return null;
        if (choice == _DuplicateChoice.merge) {
          targetTreeId = match.tree.id;
          createdNew = false;
        }
      }
    } else if (_sameTitle(currentTreeTitle, treeTitle)) {
      final again = await _askImportAgain(context);
      if (again != true || !context.mounted) return null;
    }

    Object? failure;
    final result = await showModalBottomSheet<GedcomImportResult>(
      context: context,
      useRootNavigator: true,
      isScrollControlled: true,
      isDismissible: false,
      enableDrag: false,
      builder: (sheetContext) => _ImportRunSheet(
        fileLabel: treeTitle,
        createdNew: createdNew,
        onError: (error) => failure = error,
        run: (onProgress) async {
          final bytes = await _readBytes(picked);
          if (bytes.length > kGedcomImportMaxChars) {
            throw GedcomImportException('too_large');
          }
          final gedcom = _decodeGedcom(bytes);
          return repo.importGedcom(
            gedcom: gedcom,
            ownerUserId: ownerUserId,
            intoTreeId: targetTreeId,
            title: treeTitle,
            onPersonProgress: onProgress,
          );
        },
      ),
    );
    if (failure != null) throw failure!;
    return result;
  } catch (e) {
    if (context.mounted) {
      await showAppErrorSheet(context, message: _message(l10n, e));
    }
    return null;
  }
}

Future<List<int>> _readBytes(PlatformFile file) async {
  final path = file.path;
  if (path != null && path.isNotEmpty) {
    return File(path).readAsBytes();
  }
  return file.readAsBytes();
}

String _decodeGedcom(List<int> bytes) {
  try {
    return utf8.decode(bytes);
  } on FormatException {
    return latin1.decode(bytes);
  }
}

String _titleFromFileName(String name) {
  final stripped = name.replaceAll(RegExp(r'\.ged$', caseSensitive: false), '');
  final text = stripped.replaceAll(RegExp(r'\s+'), ' ').trim();
  return text.isEmpty ? 'Silsilah' : text;
}

String _message(AppLocalizations l10n, Object error) {
  if (error is FormatException) return l10n.bejelujorImportCharset;
  if (error is GedcomImportException) {
    return switch (error.code) {
      'charset' => l10n.bejelujorImportCharset,
      'too_large' => l10n.bejelujorImportTooLarge,
      'empty' => l10n.bejelujorImportEmpty,
      'not_ged' => l10n.bejelujorImportReadFailed,
      _ => l10n.bejelujorImportReadFailed,
    };
  }
  return l10n.bejelujorImportReadFailed;
}

bool _sameTitle(String? a, String? b) {
  final left = a?.trim().toLowerCase() ?? '';
  final right = b?.trim().toLowerCase() ?? '';
  return left.isNotEmpty && left == right;
}

BejelujorTreeSummary? _matchingTree(
  List<BejelujorTreeSummary> trees,
  String title,
) {
  for (final item in trees) {
    if (_sameTitle(item.tree.title, title)) return item;
  }
  return null;
}

enum _DuplicateChoice { merge, copy }

Future<_DuplicateChoice?> _askDuplicate(BuildContext context, String name) {
  return showModalBottomSheet<_DuplicateChoice>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottom),
          child: FTileGroup(
            children: [
              FTile(
                title: Text(l10n.bejelujorImportDuplicateTitle(name)),
                subtitle: Text(l10n.bejelujorImportDuplicateBody),
              ),
              FTile(
                title: Text(l10n.bejelujorImportDuplicateMerge),
                onPress: () =>
                    Navigator.pop(sheetContext, _DuplicateChoice.merge),
              ),
              FTile(
                title: Text(l10n.bejelujorImportDuplicateCopy),
                onPress: () =>
                    Navigator.pop(sheetContext, _DuplicateChoice.copy),
              ),
              FTile(
                title: Text(l10n.bejelujorCancel),
                onPress: () => Navigator.pop(sheetContext),
              ),
            ],
          ),
        ),
      );
    },
  );
}

Future<bool?> _askImportAgain(BuildContext context) {
  return showModalBottomSheet<bool>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (sheetContext) {
      final l10n = AppLocalizations.of(sheetContext);
      final bottom = MediaQuery.paddingOf(sheetContext).bottom;
      return SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 12, 12, 12 + bottom),
          child: FTileGroup(
            children: [
              FTile(
                title: Text(l10n.bejelujorImportAgainTitle),
                subtitle: Text(l10n.bejelujorImportAgainBody),
              ),
              FTile(
                title: Text(l10n.bejelujorImportAgainConfirm),
                onPress: () => Navigator.pop(sheetContext, true),
              ),
              FTile(
                title: Text(l10n.bejelujorCancel),
                onPress: () => Navigator.pop(sheetContext, false),
              ),
            ],
          ),
        ),
      );
    },
  );
}

class _ImportRunSheet extends StatefulWidget {
  const _ImportRunSheet({
    required this.fileLabel,
    required this.createdNew,
    required this.run,
    required this.onError,
  });

  final String fileLabel;
  final bool createdNew;
  final Future<GedcomImportResult> Function(void Function(int done, int total))
  run;
  final void Function(Object error) onError;

  @override
  State<_ImportRunSheet> createState() => _ImportRunSheetState();
}

class _ImportRunSheetState extends State<_ImportRunSheet> {
  String? _line;
  int? _done;
  int? _total;
  GedcomImportResult? _result;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _start());
  }

  Future<void> _start() async {
    final l10n = AppLocalizations.of(context);
    setState(() => _line = l10n.bejelujorImportProgressRead);
    try {
      final result = await widget.run((done, total) {
        if (!mounted) return;
        setState(() {
          _done = done;
          _total = total;
          _line = l10n.bejelujorImportProgressSave(done, total);
        });
      });
      if (!mounted) return;
      setState(() => _result = result);
    } catch (error) {
      widget.onError(error);
      if (mounted) Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final result = _result;
    final bottom = MediaQuery.paddingOf(context).bottom;
    final lines = result == null
        ? <String>[_line ?? l10n.bejelujorImportProgressRead]
        : <String>[
            l10n.bejelujorImportAdded(result.personsAdded),
            if (result.personsMerged > 0)
              l10n.bejelujorImportMerged(result.personsMerged),
            if (result.linksSkipped > 0)
              l10n.bejelujorImportSkipped(result.linksSkipped),
            if (widget.createdNew) l10n.bejelujorImportCreatedNew,
          ];

    return PopScope(
      canPop: false,
      child: SafeArea(
        top: false,
        child: Padding(
          padding: EdgeInsets.fromLTRB(12, 16, 12, 12 + bottom),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.bejelujorImportProgressTitle(widget.fileLabel),
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              for (final line in lines) ...[
                Text(line, style: theme.typography.body.sm),
                const SizedBox(height: 4),
              ],
              const SizedBox(height: 12),
              if (result == null)
                _ImportProgressBar(done: _done, total: _total)
              else
                FButton(
                  onPress: () => Navigator.pop(context, result),
                  child: Text(l10n.bejelujorImportDone),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ImportProgressBar extends StatelessWidget {
  const _ImportProgressBar({required this.done, required this.total});

  final int? done;
  final int? total;

  @override
  Widget build(BuildContext context) {
    final totalCount = total;
    final doneCount = done;
    if (totalCount == null || totalCount <= 0 || doneCount == null) {
      return const FProgress();
    }
    final value = (doneCount / totalCount).clamp(0.0, 1.0);
    return FDeterminateProgress(
      value: value,
      style: const FDeterminateProgressStyleDelta.delta(
        motion: FDeterminateProgressMotionDelta.delta(
          duration: Duration(milliseconds: 200),
        ),
      ),
    );
  }
}
