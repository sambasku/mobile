import 'dart:io';

import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';
import '../widgets/keyboard_dismiss_exclusion.dart';
import 'text_color_picker.dart';
import 'text_renderer.dart';

/// Hasil editor: baris atas dan bawah, masing-masing dengan teks, rata,
/// ukuran, posisi vertikal, dan warna sendiri. Teks sudah di-trim.
typedef TextLines = ({TextLine top, TextLine bottom});

/// Bottom sheet untuk mengisi teks atas dan bawah plus gayanya.
/// Mengembalikan [TextLines] saat "Pakai teks", null saat ditutup.
Future<TextLines?> showTextEditorSheet(
  BuildContext context, {
  required File baseFile,
  required TextLines initial,
}) {
  return showModalBottomSheet<TextLines>(
    context: context,
    useRootNavigator: true,
    isScrollControlled: true,
    builder: (_) => _TextEditorBody(baseFile: baseFile, initial: initial),
  );
}

class _TextEditorBody extends StatefulWidget {
  const _TextEditorBody({required this.baseFile, required this.initial});

  final File baseFile;
  final TextLines initial;

  @override
  State<_TextEditorBody> createState() => _TextEditorBodyState();
}

class _TextEditorBodyState extends State<_TextEditorBody> {
  static const _kMaxTextLength = 60;
  static const _kPreviewSize = 200.0;
  static const _kSwatchSize = 28.0;
  static const _kChipHeight = 36.0;

  late final TextEditingController _topCtrl;
  late final TextEditingController _bottomCtrl;
  late TextLine _top;
  late TextLine _bottom;

  /// Baris yang sedang diedit: true = atas, false = bawah.
  var _editingTop = true;
  var _textPickerOpen = false;
  var _borderPickerOpen = false;

  TextLine get _cur => _editingTop ? _top : _bottom;
  TextEditingController get _curCtrl => _editingTop ? _topCtrl : _bottomCtrl;

  @override
  void initState() {
    super.initState();
    _top = widget.initial.top;
    _bottom = widget.initial.bottom;
    _topCtrl = TextEditingController(text: _top.text)
      ..addListener(
        () => setState(() => _top = _top.copyWith(text: _topCtrl.text)),
      );
    _bottomCtrl = TextEditingController(text: _bottom.text)
      ..addListener(
        () =>
            setState(() => _bottom = _bottom.copyWith(text: _bottomCtrl.text)),
      );
  }

  @override
  void dispose() {
    _topCtrl.dispose();
    _bottomCtrl.dispose();
    super.dispose();
  }

  void _setCur(TextLine line) => setState(() {
    if (_editingTop) {
      _top = line;
    } else {
      _bottom = line;
    }
  });

  void _selectLine({required bool top}) => setState(() {
    _editingTop = top;
    _textPickerOpen = false;
    _borderPickerOpen = false;
  });

  void _apply() {
    Navigator.of(context).pop<TextLines>((
      top: _top.copyWith(text: _top.text.trim()),
      bottom: _bottom.copyWith(text: _bottom.text.trim()),
    ));
  }

  String _colorName(AppLocalizations l10n, TextColorPreset color) =>
      switch (color) {
        TextColorPreset.white => l10n.stickerTextColorWhite,
        TextColorPreset.black => l10n.stickerTextColorBlack,
        TextColorPreset.yellow => l10n.stickerTextColorYellow,
        TextColorPreset.red => l10n.stickerTextColorRed,
        TextColorPreset.blue => l10n.stickerTextColorBlue,
      };

  String _alignName(AppLocalizations l10n, TextLineAlign a) => switch (a) {
    TextLineAlign.left => l10n.stickerTextAlignLeft,
    TextLineAlign.center => l10n.stickerTextAlignCenter,
    TextLineAlign.right => l10n.stickerTextAlignRight,
  };

  IconData _alignIcon(TextLineAlign a) => switch (a) {
    TextLineAlign.left => Icons.format_align_left,
    TextLineAlign.center => Icons.format_align_center,
    TextLineAlign.right => Icons.format_align_right,
  };

  /// Chip kecil bergaya terpilih/tidak. Lebar mengikuti parent (Expanded)
  /// atau [width], jadi isi tidak overflow di layar sempit.
  Widget _chip({
    required bool selected,
    required String semanticLabel,
    required VoidCallback onTap,
    required Widget Function(Color foreground) childBuilder,
    double? width,
  }) {
    final theme = context.theme;
    final foreground = selected
        ? theme.colors.primaryForeground
        : theme.colors.foreground;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: width,
          height: _kChipHeight,
          padding: const EdgeInsets.symmetric(horizontal: 8),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? theme.colors.primary : null,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: selected ? theme.colors.primary : theme.colors.border,
            ),
          ),
          child: childBuilder(foreground),
        ),
      ),
    );
  }

  Widget _lineTab(AppLocalizations l10n, {required bool top}) {
    return Expanded(
      child: _chip(
        selected: _editingTop == top,
        semanticLabel: top ? l10n.stickerTextTabTop : l10n.stickerTextTabBottom,
        onTap: () => _selectLine(top: top),
        childBuilder: (fg) => FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            top ? l10n.stickerTextTabTop : l10n.stickerTextTabBottom,
            style: context.theme.typography.body.sm.copyWith(
              fontWeight: FontWeight.w600,
              color: fg,
            ),
          ),
        ),
      ),
    );
  }

  Widget _swatch({
    required Color fill,
    required bool selected,
    required String semanticLabel,
    required VoidCallback onTap,
    Gradient? gradient,
    Widget? child,
  }) {
    final theme = context.theme;
    return Semantics(
      button: true,
      selected: selected,
      label: semanticLabel,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          width: _kSwatchSize,
          height: _kSwatchSize,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: gradient == null ? fill : null,
            gradient: gradient,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: selected ? theme.colors.primary : theme.colors.border,
              width: selected ? 3 : 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  /// Satu baris: label di kiri, swatch preset + warna bebas di kanan.
  /// Picker HSV terbuka di bawah baris hanya saat "Warna lain" ditekan.
  Widget _colorRow({
    required AppLocalizations l10n,
    required String label,
    required Color selected,
    required ValueChanged<Color> onSelect,
    required bool pickerOpen,
    required VoidCallback onTogglePicker,
  }) {
    final theme = context.theme;
    final isPreset = TextColorPreset.values.any((c) => c.value == selected);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 84,
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ),
            Expanded(
              child: Wrap(
                spacing: 8,
                runSpacing: 6,
                children: [
                  for (final color in TextColorPreset.values)
                    _swatch(
                      fill: color.value,
                      selected: color.value == selected,
                      semanticLabel: _colorName(l10n, color),
                      onTap: () => onSelect(color.value),
                    ),
                  // Warna bebas: tampil warna terpilih kalau bukan preset,
                  // kalau tidak pelangi.
                  _swatch(
                    fill: selected,
                    selected: !isPreset || pickerOpen,
                    semanticLabel: l10n.stickerTextColorCustom,
                    onTap: onTogglePicker,
                    gradient: isPreset
                        ? const SweepGradient(
                            colors: [
                              Color(0xFFFF0000),
                              Color(0xFFFFFF00),
                              Color(0xFF00FF00),
                              Color(0xFF00FFFF),
                              Color(0xFF0000FF),
                              Color(0xFFFF00FF),
                              Color(0xFFFF0000),
                            ],
                          )
                        : null,
                    child: isPreset
                        ? const Icon(Icons.add, size: 16, color: Colors.white)
                        : null,
                  ),
                ],
              ),
            ),
          ],
        ),
        if (pickerOpen) ...[
          const Gap(8),
          TextColorPicker(
            color: selected,
            onChanged: onSelect,
            areaSemanticLabel: l10n.stickerTextColorPickerArea,
            hueSemanticLabel: l10n.stickerTextColorPickerHue,
          ),
        ],
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    final l10n = AppLocalizations.of(context);
    final viewInsets = MediaQuery.viewInsetsOf(context).bottom;
    final line = _cur;
    final side = _editingTop ? 'top' : 'bottom';

    return KeyboardDismissExclusion(
      child: SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + viewInsets),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.stickerTextEditorTitle,
                style: theme.typography.body.lg.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Gap(10),
              Center(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(12),
                  child: SizedBox(
                    width: _kPreviewSize,
                    height: _kPreviewSize,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.file(widget.baseFile, fit: BoxFit.fill),
                        // Fungsi gambar yang sama dengan render akhir,
                        // di-scale dari kanvas 512: preview == hasil simpan.
                        CustomPaint(
                          painter: _TextPreviewPainter(
                            top: _top,
                            bottom: _bottom,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const Gap(10),
              Row(
                children: [
                  _lineTab(l10n, top: true),
                  const Gap(8),
                  _lineTab(l10n, top: false),
                ],
              ),
              const Gap(8),
              FTextField(
                key: ValueKey('text-$side'),
                control: FTextFieldControl.managed(controller: _curCtrl),
                label: Text(
                  _editingTop
                      ? l10n.stickerTextTopLabel
                      : l10n.stickerTextBottomLabel,
                ),
                hint: l10n.stickerTextInputHint,
                maxLength: _kMaxTextLength,
              ),
              const Gap(8),
              // Rata + ukuran dalam satu baris supaya ringkas.
              Row(
                children: [
                  for (final a in TextLineAlign.values) ...[
                    _chip(
                      selected: line.align == a,
                      semanticLabel: _alignName(l10n, a),
                      width: 40,
                      onTap: () => _setCur(line.copyWith(align: a)),
                      childBuilder: (fg) =>
                          Icon(_alignIcon(a), size: 18, color: fg),
                    ),
                    const Gap(6),
                  ],
                  const Gap(6),
                  Icon(
                    Icons.format_size,
                    size: 20,
                    color: theme.colors.mutedForeground,
                  ),
                  const Gap(4),
                  Expanded(
                    child: Semantics(
                      label: l10n.stickerTextFontSizeLabel,
                      child: FSlider(
                        key: ValueKey('size-$side'),
                        control: FSliderControl.managedContinuous(
                          initial: FSliderValue(max: line.fontScale),
                          onChange: (v) =>
                              _setCur(_cur.copyWith(fontScale: v.max)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(8),
              Row(
                children: [
                  Icon(
                    Icons.vertical_align_center,
                    size: 20,
                    color: theme.colors.mutedForeground,
                  ),
                  const Gap(4),
                  Expanded(
                    child: Semantics(
                      label: l10n.stickerTextVerticalPositionLabel,
                      child: FSlider(
                        key: ValueKey('vpos-$side'),
                        control: FSliderControl.managedContinuous(
                          initial: FSliderValue(max: line.verticalScale),
                          onChange: (v) =>
                              _setCur(_cur.copyWith(verticalScale: v.max)),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const Gap(8),
              _colorRow(
                l10n: l10n,
                label: l10n.stickerTextColorLabel,
                selected: line.textColor,
                onSelect: (c) => _setCur(_cur.copyWith(textColor: c)),
                pickerOpen: _textPickerOpen,
                onTogglePicker: () =>
                    setState(() => _textPickerOpen = !_textPickerOpen),
              ),
              const Gap(8),
              _colorRow(
                l10n: l10n,
                label: l10n.stickerTextBorderColorLabel,
                selected: line.borderColor,
                onSelect: (c) => _setCur(_cur.copyWith(borderColor: c)),
                pickerOpen: _borderPickerOpen,
                onTogglePicker: () =>
                    setState(() => _borderPickerOpen = !_borderPickerOpen),
              ),
              const Gap(12),
              FButton(onPress: _apply, child: Text(l10n.stickerTextApply)),
            ],
          ),
        ),
      ),
      ),
    );
  }
}

/// Preview teks: memanggil [paintTextLines] yang sama dengan render akhir.
class _TextPreviewPainter extends CustomPainter {
  const _TextPreviewPainter({required this.top, required this.bottom});

  final TextLine top;
  final TextLine bottom;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / kTextCanvasSize);
    paintTextLines(canvas, top: top, bottom: bottom);
  }

  @override
  bool shouldRepaint(_TextPreviewPainter old) =>
      top != old.top || bottom != old.bottom;
}
