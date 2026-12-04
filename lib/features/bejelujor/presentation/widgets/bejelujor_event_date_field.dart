import 'package:flutter_hooks/flutter_hooks.dart';
import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_event_date.dart';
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

String? _isoYear(String? raw) {
  final text = raw?.trim();
  if (text == null || text.isEmpty) return null;
  final m = RegExp(r'^(\d{4})').firstMatch(text);
  return m?.group(1);
}

/// Tanggal event: kind GEDCOM + kalender/tahun. Legacy text tetap aman.
class BejelujorEventDateField extends HookWidget {
  const BejelujorEventDateField({
    super.key,
    required this.initial,
    required this.enabled,
    required this.hint,
    required this.bind,
    this.showTodayAge = false,
  });

  final BejelujorEventDate initial;
  final bool enabled;
  final String hint;
  final void Function(BejelujorEventDate Function() read) bind;

  /// Tampilkan umur utuh sampai hari ini bila tanggalnya penuh.
  final bool showTodayAge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final initialKind = initial.kind ?? BejelujorDateKind.exact;
    final kind = useState(initialKind);
    final fromIso = useState<String?>(initial.from ?? initial.primaryIso());
    final toIso = useState<String?>(initial.to);
    final noteCtrl = useTextEditingController(
      text: initial.dateText?.trim() ?? '',
    );
    final showNote = useState(
      (initial.dateText?.trim().isNotEmpty ?? false) &&
          initial.kind == null &&
          parseBejelujorPickerDate(initial.dateText) == null,
    );
    final changed = useState(false);

    final parsedFrom = parseBejelujorPickerDate(fromIso.value);
    final parsedTo = parseBejelujorPickerDate(toIso.value);

    BejelujorEventDate read() {
      if (!changed.value &&
          kind.value == initialKind &&
          (fromIso.value ?? '') == (initial.from ?? initial.primaryIso() ?? '') &&
          (toIso.value ?? '') == (initial.to ?? '') &&
          noteCtrl.text.trim() == (initial.dateText?.trim() ?? '')) {
        return initial;
      }
      final note = noteCtrl.text.trim();
      return BejelujorEventDate(
        kind: kind.value,
        from: fromIso.value?.trim().isEmpty ?? true
            ? null
            : fromIso.value!.trim(),
        to: toIso.value?.trim().isEmpty ?? true ? null : toIso.value!.trim(),
        dateText: note.isEmpty ? null : note,
      );
    }

    useEffect(() {
      bind(read);
      return null;
    });

    void markChanged() => changed.value = true;

    final needsTwo = kind.value.needsTwoBounds;
    final ageToday = showTodayAge && parsedFrom != null
        ? bejelujorCompletedAge(parsedFrom, DateTime.now())
        : null;

    String kindLabel(BejelujorDateKind k) => switch (k) {
      BejelujorDateKind.exact => l10n.bejelujorDateKindExact,
      BejelujorDateKind.about => l10n.bejelujorDateKindAbout,
      BejelujorDateKind.before => l10n.bejelujorDateKindBefore,
      BejelujorDateKind.after => l10n.bejelujorDateKindAfter,
      BejelujorDateKind.between => l10n.bejelujorDateKindBetween,
      BejelujorDateKind.range => l10n.bejelujorDateKindRange,
      BejelujorDateKind.estimated => l10n.bejelujorDateKindEstimated,
      BejelujorDateKind.calculated => l10n.bejelujorDateKindCalculated,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.bejelujorDateKindLabel,
          style: context.theme.typography.body.xs.copyWith(
            color: context.theme.colors.mutedForeground,
          ),
        ),
        const Gap(4),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final k in BejelujorDateKind.values) ...[
                if (k != BejelujorDateKind.values.first) const Gap(4),
                GestureDetector(
                  onTap: !enabled
                      ? null
                      : () {
                          kind.value = k;
                          markChanged();
                        },
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(
                        color: kind.value == k
                            ? context.theme.colors.primary
                            : context.theme.colors.border,
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 6,
                      ),
                      child: Text(
                        kindLabel(k),
                        style: context.theme.typography.body.xs.copyWith(
                          fontWeight: kind.value == k
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: kind.value == k
                              ? context.theme.colors.primary
                              : context.theme.colors.foreground,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
        const Gap(8),
        FDateField.calendar(
          enabled: enabled,
          clearable: true,
          hint: needsTwo ? l10n.bejelujorDateFromHint : hint,
          calendar: FDateFieldGridCalendarProperties(
            control: FGridCalendarControl(
              start: kBejelujorDatePickerStart,
              end: bejelujorDatePickerEnd(),
            ),
          ),
          selectionControl: FDateSelectionControl.managedSingle(
            initial: parsedFrom,
            onChange: (date) {
              markChanged();
              fromIso.value = date == null
                  ? null
                  : formatBejelujorPickerDate(date);
            },
          ),
        ),
        if (needsTwo) ...[
          const Gap(8),
          FDateField.calendar(
            enabled: enabled,
            clearable: true,
            hint: l10n.bejelujorDateToHint,
            calendar: FDateFieldGridCalendarProperties(
              control: FGridCalendarControl(
                start: kBejelujorDatePickerStart,
                end: bejelujorDatePickerEnd(),
              ),
            ),
            selectionControl: FDateSelectionControl.managedSingle(
              initial: parsedTo,
              onChange: (date) {
                markChanged();
                toIso.value = date == null
                    ? null
                    : formatBejelujorPickerDate(date);
              },
            ),
          ),
        ],
        if (ageToday != null) ...[
          const Gap(4),
          Text(
            l10n.bejelujorAgeToday(ageToday),
            style: context.theme.typography.body.xs.copyWith(
              color: context.theme.colors.mutedForeground,
            ),
          ),
        ],
        const Gap(4),
        GestureDetector(
          onTap: enabled ? () => showNote.value = !showNote.value : null,
          child: Text(
            showNote.value
                ? l10n.bejelujorDateNoteHide
                : l10n.bejelujorDateNoteShow,
            style: context.theme.typography.body.xs.copyWith(
              color: context.theme.colors.primary,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        if (showNote.value) ...[
          const Gap(4),
          FTextField(
            enabled: enabled,
            control: FTextFieldControl.managed(
              controller: noteCtrl,
              onChange: (_) => markChanged(),
            ),
            hint: l10n.bejelujorDateNoteHint,
          ),
        ],
        if (initial.kind == null &&
            (initial.dateText?.trim().isNotEmpty ?? false) &&
            parseBejelujorPickerDate(initial.dateText) == null &&
            _isoYear(initial.dateText) == null) ...[
          const Gap(4),
          Text(
            l10n.bejelujorEventDateFromFile(initial.dateText!.trim()),
            style: context.theme.typography.body.xs.copyWith(
              color: context.theme.colors.mutedForeground,
            ),
          ),
        ],
      ],
    );
  }
}
