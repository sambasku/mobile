import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:forui/forui.dart';
import 'package:fpdart/fpdart.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart'
    show
        InputDecoration,
        Material,
        MaterialPageRoute,
        MaterialType,
        OutlineInputBorder,
        TextEditingController,
        TextField;

import '../../../../features/encyclopedia/data/encyclopedia_markdown_upload.dart';
import '../../../../features/encyclopedia/presentation/widgets/encyclopedia_article_hero.dart';
import '../../../../l10n/app_localizations.dart';
import '../../attachment_images_field.dart';
import '../../image_crop_page.dart';
import 'encyclopedia_article_preview_page.dart';
import 'markdown_spike_seed.dart';

/// Shell uji DevTool: meta + cover dual + buka engine + preview detail-like.
class MarkdownSpikeHarness extends ConsumerStatefulWidget {
  const MarkdownSpikeHarness({
    super.key,
    required this.engineLabel,
    required this.openEditor,
  });

  final String engineLabel;

  /// Buka editor engine; kembalikan body markdown hasil edit (atau null batal).
  final Future<String?> Function(
    BuildContext context, {
    required String initialMarkdown,
    required Future<String> Function(File file) uploadImage,
  }) openEditor;

  @override
  ConsumerState<MarkdownSpikeHarness> createState() =>
      _MarkdownSpikeHarnessState();
}

class _MarkdownSpikeHarnessState extends ConsumerState<MarkdownSpikeHarness> {
  late final TextEditingController _title;
  late final TextEditingController _excerpt;
  String _bodyMd = kMarkdownSpikeSeedBody;
  List<AttachmentImageSlot> _cover = const [];

  static const _coverAspect = CropAspectRatio(
    label: '16:10',
    ratio: encyclopediaHeroAspect,
  );

  @override
  void initState() {
    super.initState();
    _title = TextEditingController(text: kMarkdownSpikeSeedTitle);
    _excerpt = TextEditingController(text: kMarkdownSpikeSeedExcerpt);
  }

  @override
  void dispose() {
    _title.dispose();
    _excerpt.dispose();
    super.dispose();
  }

  String? get _coverUrl {
    if (_cover.isEmpty || !_cover.first.isReady) return null;
    return _cover.first.uploaded?.url;
  }

  String? get _coverOri {
    if (_cover.isEmpty || !_cover.first.isReady) return null;
    final ori = _cover.first.uploaded?.originalUrl?.trim();
    if (ori != null && ori.isNotEmpty) return ori;
    return null;
  }

  Future<void> _openEditor() async {
    final l10n = AppLocalizations.of(context);
    final uploader = ref.read(encyclopediaMarkdownUploadProvider(l10n));
    final result = await widget.openEditor(
      context,
      initialMarkdown: _bodyMd,
      uploadImage: uploader.upload,
    );
    if (!mounted || result == null) return;
    setState(() => _bodyMd = result);
  }

  void _openPreview() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => EncyclopediaArticlePreviewPage(
          title: _title.text,
          excerpt: _excerpt.text,
          bodyMd: _bodyMd,
          coverUrl: _coverUrl,
          coverOri: _coverOri,
        ),
      ),
    );
  }

  Future<void> _copyMd() async {
    await Clipboard.setData(ClipboardData(text: _bodyMd));
    if (!mounted) return;
    showFToast(context: context, title: const Text('Markdown disalin'));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(0, 8, 0, 24),
      children: [
        Text(
          'Engine: ${widget.engineLabel}',
          style: theme.typography.body.sm.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        const Gap(12),
        Text(
          'Judul',
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(4),
        Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: _title,
            decoration: const InputDecoration(
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const Gap(12),
        Text(
          'Ringkasan',
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(4),
        Material(
          type: MaterialType.transparency,
          child: TextField(
            controller: _excerpt,
            maxLines: 2,
            decoration: const InputDecoration(
              isDense: true,
              border: OutlineInputBorder(),
            ),
          ),
        ),
        const Gap(12),
        Text(
          l10n.encyclopediaFieldCover,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(4),
        Text(
          'Crop wajib 16:10. Hero pakai cover_url; tap pakai cover_ori.',
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        const Gap(6),
        AttachmentImagesField(
          maxImages: 1,
          maxSizeMb: 5,
          lockedAspectRatio: _coverAspect,
          images: _cover,
          onChanged: (next) => setState(() => _cover = next),
          upload: (file, {required bool isPrimary}) async {
            try {
              final url = await ref
                  .read(encyclopediaMarkdownUploadProvider(l10n))
                  .upload(file);
              return Either.right(
                AttachmentUploadedImage(
                  url: url,
                  providerFileId: url,
                  isPrimary: true,
                ),
              );
            } on EncyclopediaMarkdownUploadException catch (e) {
              return Either.left(AttachmentUploadFailure(e.message));
            }
          },
        ),
        const Gap(16),
        FButton(
          onPress: _openEditor,
          child: Text('Buka editor (${widget.engineLabel})'),
        ),
        const Gap(8),
        FButton(
          variant: .outline,
          onPress: _openPreview,
          child: const Text('Preview (seperti detail)'),
        ),
        const Gap(8),
        FButton(
          variant: .ghost,
          onPress: _copyMd,
          child: const Text('Salin markdown'),
        ),
        const Gap(16),
        Text(
          'Cuplikan body (${_bodyMd.length} karakter)',
          style: theme.typography.body.xs.copyWith(
            color: theme.colors.mutedForeground,
          ),
        ),
        const Gap(4),
        Text(
          _bodyMd.length > 280 ? '${_bodyMd.substring(0, 280)}...' : _bodyMd,
          style: theme.typography.body.xs,
        ),
      ],
    );
  }
}
