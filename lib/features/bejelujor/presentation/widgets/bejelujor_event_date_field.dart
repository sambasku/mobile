import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_person_lifespan.dart';

/// Tahun kalender silsilah: cukup jauh ke belakang untuk leluhur.
final DateTime kBejelujorDatePickerStart = DateTime.utc(1500, 1, 1);

DateTime bejelujorDatePickerEnd() {
  final year = DateTime.now().year + 1;
  return DateTime.utc(year, 12, 31);
}

/// `yyyy-MM-dd` jadi tanggal. Teks GEDCOM lain (tahun saja, "ABT 1884") tetap null.
DateTime? parseBejelujorPickerDate(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  final match = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(text);
  if (match == null) return null;
  final year = int.parse(match.group(1)!);
  final month = int.parse(match.group(2)!);
  final day = int.parse(match.group(3)!);
  if (month < 1 || month > 12 || day < 1 || day > 31) return null;
  final date = DateTime.utc(year, month, day);
  if (date.month != month || date.day != day) return null;
  if (date.isBefore(kBejelujorDatePickerStart)) return null;
  if (date.isAfter(bejelujorDatePickerEnd())) return null;
  return date;
}

String formatBejelujorPickerDate(DateTime date) {
  final year = date.year.toString().padLeft(4, '0');
  final month = date.month.toString().padLeft(2, '0');
  final day = date.day.toString().padLeft(2, '0');
  return '$year-$month-$day';
}

/// Tanggal event lewat kalender. Teks lama yang bukan tanggal penuh tidak
/// ditimpa sampai kamu memilih atau mengosongkan tanggal.
class BejelujorEventDateField extends HookWidget {
  const BejelujorEventDateField({
    super.key,
    required this.initialText,
    required this.enabled,
    required this.hint,
    required this.bind,
    this.showTodayAge = false,
  });

  final String? initialText;
  final bool enabled;
  final String hint;
  final void Function(String Function() read) bind;

  /// Tampilkan umur utuh sampai hari ini bila tanggalnya penuh.
  final bool showTodayAge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initial = initialText?.trim() ?? '';
    final parsed = parseBejelujorPickerDate(initial);
    final selected = useState<DateTime?>(parsed);
    final changed = useState(false);

    String read() {
      if (!changed.value) return initial;
      final date = selected.value;
      return date == null ? '' : formatBejelujorPickerDate(date);
    }

    useEffect(() {
      bind(read);
      return null;
    });

    final legacy = parsed == null && initial.isNotEmpty;
    final picked = changed.value ? selected.value : parsed;
    final ageToday = showTodayAge && picked != null
        ? bejelujorCompletedAge(picked, DateTime.now())
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FDateField.calendar(
          enabled: enabled,
          clearable: true,
          hint: hint,
          calendar: FDateFieldGridCalendarProperties(
            control: FGridCalendarControl(
              start: kBejelujorDatePickerStart,
              end: bejelujorDatePickerEnd(),
            ),
          ),
          selectionControl: FDateSelectionControl.managedSingle(
            initial: parsed,
            onChange: (date) {
              changed.value = true;
              selected.value = date;
            },
          ),
        ),
        if (ageToday != null) ...[
          const Gap(4),
          Text(
            l10n.bejelujorAgeToday(ageToday),
            style: context.theme.typography.body.xs.copyWith(
              color: context.theme.colors.mutedForeground,
            ),
          ),
        ],
        if (legacy) ...[
          const Gap(4),
          Text(
            l10n.bejelujorEventDateFromFile(initial),
            style: context.theme.typography.body.xs.copyWith(
              color: context.theme.colors.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}
