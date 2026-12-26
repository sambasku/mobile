import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../l10n/app_localizations.dart';

/// Bagian "Tambah info lain" di form kontribusi: kolom opsional disembunyikan
/// sampai pengguna mengetuknya, supaya form awal hanya berisi yang perlu.
///
/// Sekali terbuka tidak bisa ditutup lagi, jadi isian (atau isian yang salah)
/// tidak pernah tersembunyi. [open] = true membuka langsung, mis. mode edit
/// atau draft yang sudah memuat info opsional.
class OptionalFormSection extends StatefulWidget {
  const OptionalFormSection({
    super.key,
    required this.contents,
    required this.children,
    this.open = false,
  });

  /// Nama kolom di dalamnya, ditampilkan selama bagian ini tertutup.
  final List<String> contents;
  final bool open;
  final List<Widget> children;

  @override
  State<OptionalFormSection> createState() => _OptionalFormSectionState();
}

class _OptionalFormSectionState extends State<OptionalFormSection> {
  late bool _open = widget.open;

  @override
  void didUpdateWidget(OptionalFormSection oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.open) _open = true;
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    if (!_open) {
      return Padding(
        padding: const EdgeInsets.only(top: 20),
        child: FTile(
          title: Text(l10n.contributeMoreInfoTitle),
          subtitle: Text(
            '${l10n.contributeMoreInfoOptional}: ${widget.contents.join(', ')}',
            maxLines: 2,
            softWrap: true,
          ),
          suffix: const Icon(FLucideIcons.plus, size: 18),
          onPress: () => setState(() => _open = true),
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.only(top: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  l10n.contributeMoreInfoTitle,
                  style: theme.typography.body.sm.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              Text(
                l10n.contributeMoreInfoOptional,
                style: theme.typography.body.xs.copyWith(
                  color: theme.colors.mutedForeground,
                ),
              ),
            ],
          ),
          const Gap(12),
          ...widget.children,
        ],
      ),
    );
  }
}
