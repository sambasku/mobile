import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

/// Isi standar `showAppSideDrawer`: judul dengan tombol tutup, daftar yang bisa
/// digulir, lalu [footer] (tombol aksi) yang menempel di bawah.
///
/// Inset system bar sudah diurus `showAppSideDrawer`, jadi [footer] tidak perlu
/// `SafeArea` lagi.
class AppSideDrawerPanel extends StatelessWidget {
  const AppSideDrawerPanel({
    super.key,
    required this.title,
    required this.content,
    this.footer = const [],
  });

  final String title;
  final List<Widget> content;

  /// Tombol dari atas ke bawah; jaraknya diatur di sini.
  final List<Widget> footer;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(8, 8, 8, 0),
          child: FHeader.nested(
            title: Text(title),
            suffixes: [
              FHeaderAction(
                icon: const Icon(FLucideIcons.x),
                semanticsLabel: MaterialLocalizations.of(
                  context,
                ).closeButtonTooltip,
                onPress: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        const Gap(8),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
            children: content,
          ),
        ),
        if (footer.isNotEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: footer,
            ),
          ),
      ],
    );
  }
}
