import 'package:forui/forui.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../l10n/app_localizations.dart';
import '../../domain/bejelujor_person_timeline.dart';

/// Daftar kronologis event + foto di person sheet.
class BejelujorPersonTimelineSection extends StatelessWidget {
  const BejelujorPersonTimelineSection({
    super.key,
    required this.items,
    required this.personLabelOf,
  });

  final List<BejelujorTimelineItem> items;
  final String Function(String personId) personLabelOf;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          l10n.bejelujorTimelineSection,
          style: theme.typography.body.sm.copyWith(fontWeight: FontWeight.w600),
        ),
        const Gap(4),
        if (items.isEmpty)
          Text(
            l10n.bejelujorTimelineEmpty,
            style: theme.typography.body.sm.copyWith(
              color: theme.colors.mutedForeground,
            ),
          )
        else
          for (final item in items) ...[
            _TimelineRow(
              title: _title(l10n, item),
              subtitle: _subtitle(l10n, item),
              icon: _icon(item.kind),
            ),
            const Gap(6),
          ],
      ],
    );
  }

  IconData _icon(BejelujorTimelineKind kind) => switch (kind) {
    BejelujorTimelineKind.birth => FLucideIcons.baby,
    BejelujorTimelineKind.death => FLucideIcons.flower2,
    BejelujorTimelineKind.marriage => FLucideIcons.heart,
    BejelujorTimelineKind.lifeEvent => FLucideIcons.calendar,
    BejelujorTimelineKind.photo => FLucideIcons.image,
  };

  String _title(AppLocalizations l10n, BejelujorTimelineItem item) {
    return switch (item.kind) {
      BejelujorTimelineKind.birth => l10n.bejelujorEventBirth,
      BejelujorTimelineKind.death => l10n.bejelujorEventDeath,
      BejelujorTimelineKind.marriage => l10n.bejelujorEventMarriage,
      BejelujorTimelineKind.lifeEvent => switch (item.caption) {
        'grad' => l10n.bejelujorEventGraduation,
        'occu' => l10n.bejelujorEventOccupation,
        null || '' => l10n.bejelujorLifeEventsSection,
        final t => t,
      },
      BejelujorTimelineKind.photo => item.caption == null || item.caption!.isEmpty
          ? l10n.bejelujorTimelinePhoto
          : item.caption!,
    };
  }

  String? _subtitle(AppLocalizations l10n, BejelujorTimelineItem item) {
    final bits = <String>[
      if (item.dateLabel != null && item.dateLabel!.isNotEmpty) item.dateLabel!,
      if (item.placeLabel != null && item.placeLabel!.isNotEmpty)
        item.placeLabel!,
      if (item.relatedPersonId != null)
        personLabelOf(item.relatedPersonId!),
      if (item.ageAtEventYears != null)
        l10n.bejelujorTimelineAgeAt(item.ageAtEventYears!),
    ];
    if (bits.isEmpty) return null;
    return bits.join(' · ');
  }
}

class _TimelineRow extends StatelessWidget {
  const _TimelineRow({
    required this.title,
    required this.icon,
    this.subtitle,
  });

  final String title;
  final String? subtitle;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final theme = context.theme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Icon(icon, size: 16, color: theme.colors.primary),
        const Gap(8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: theme.typography.body.sm.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (subtitle != null) ...[
                const Gap(2),
                Text(
                  subtitle!,
                  style: theme.typography.body.sm.copyWith(
                    color: theme.colors.mutedForeground,
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}
