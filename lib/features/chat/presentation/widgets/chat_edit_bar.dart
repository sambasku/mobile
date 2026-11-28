import 'package:material_ui/material_ui.dart';
import 'package:forui/forui.dart';
import '../../../../l10n/app_localizations.dart';
import '../../domain/chat_models.dart';

/// Banner mode sunting di atas composer. Pola sama dengan [ChatReplyBar].
class ChatEditBar extends StatelessWidget {
  const ChatEditBar({
    super.key,
    required this.target,
    required this.onClear,
  });

  final ChatMessage target;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = context.theme;
    final snippet = (target.body ?? '').trim();

    return ClipRRect(
      borderRadius: BorderRadius.circular(8),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: theme.colors.secondary,
          border: Border(
            left: BorderSide(color: theme.colors.primary, width: 3),
          ),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(10, 8, 4, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.chatEditBarTitle,
                      style: theme.typography.body.sm.copyWith(
                        fontWeight: FontWeight.w600,
                        color: theme.colors.primary,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      snippet,
                      style: theme.typography.body.xs.copyWith(
                        color: theme.colors.foreground,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              FButton.icon(
                variant: FButtonVariant.ghost,
                onPress: onClear,
                child: Icon(
                  FLucideIcons.x,
                  size: 16,
                  semanticLabel: l10n.chatEditCancelSemantics,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
