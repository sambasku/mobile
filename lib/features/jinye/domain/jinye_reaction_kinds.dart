/// Wire kinds for `jinye_reactions` (docs/api/56-api-jinye.md Phase 9).
abstract final class JinyeReactionKinds {
  static const ordered = <String>[
    'love',
    'haha',
    'wow',
    'sad',
    'support',
  ];

  static const emojiByKind = <String, String>{
    'love': '❤️',
    'haha': '😂',
    'wow': '😮',
    'sad': '😢',
    'support': '🙏',
  };

  static const kindByEmoji = <String, String>{
    '❤️': 'love',
    '😂': 'haha',
    '😮': 'wow',
    '😢': 'sad',
    '🙏': 'support',
  };

  /// Twemoji PNG (bundled) - Text emoji di OEM Android sering monokrom hitam.
  static const assetByKind = <String, String>{
    'love': 'assets/emoji/2764.png',
    'haha': 'assets/emoji/1f602.png',
    'wow': 'assets/emoji/1f62e.png',
    'sad': 'assets/emoji/1f622.png',
    'support': 'assets/emoji/1f64f.png',
  };

  static List<String> get quickEmojis => [
        for (final k in ordered) emojiByKind[k]!,
      ];

  static String emojiFor(String kind) => emojiByKind[kind] ?? '❤️';

  static String? kindForEmoji(String emoji) => kindByEmoji[emoji];

  static String? assetForEmoji(String emoji) {
    final kind = kindForEmoji(emoji);
    if (kind == null) return null;
    return assetByKind[kind];
  }

  static String? assetForKind(String kind) => assetByKind[kind];
}