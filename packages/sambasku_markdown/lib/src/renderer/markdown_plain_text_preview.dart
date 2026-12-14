import 'package:flutter/widgets.dart';
import 'package:forui/forui.dart';

/// Pratinjau teks polos yang mirror [TextField] editor (preserve `\n` + spasi).
///
/// Dipakai saat `formattingEnabled: false` (cuplikan lirik/dialog) supaya
/// Enter tunggal tidak di-collapse jadi spasi seperti di MarkdownBody GFM.
class MarkdownPlainTextPreview extends StatelessWidget {
  const MarkdownPlainTextPreview({
    super.key,
    required this.data,
  });

  final String data;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Text(
      data,
      style: theme.typography.body.sm.copyWith(
        color: theme.colors.foreground,
        height: 1.45,
      ),
    );
  }
}
