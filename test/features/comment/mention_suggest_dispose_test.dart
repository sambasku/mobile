import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:sambasku_mobile/features/comment/presentation/providers/mention_suggest_providers.dart';
import 'package:sambasku_mobile/features/user_profile/domain/entities/public_profile.dart';
import 'package:sambasku_mobile/features/user_profile/domain/failures/user_profile_failure.dart';
import 'package:sambasku_mobile/features/user_profile/domain/providers/user_profile_domain_providers.dart';
import 'package:sambasku_mobile/features/user_profile/domain/usecases/suggest_mentions_use_case.dart';

/// CreateJinyePage: TextEditingController masih notify saat fokus berubah
/// setelah provider autoDispose. onTextChanged tidak boleh throw.
void main() {
  const budi = MentionSuggestion(
    id: '1',
    username: 'budi',
    displayName: 'Budi',
  );

  ProviderContainer makeContainer(SuggestMentionsUseCase suggest) {
    final container = ProviderContainer(
      overrides: [
        suggestMentionsUseCaseProvider.overrideWith((ref) => suggest),
      ],
    );
    addTearDown(container.dispose);
    return container;
  }

  test('onTextChanged after provider dispose does not throw', () {
    final container = ProviderContainer(
      overrides: [
        suggestMentionsUseCaseProvider.overrideWith((ref) => _FakeSuggest()),
      ],
    );
    final sub = container.listen(mentionSuggestControllerProvider, (_, _) {});
    final notifier = container.read(mentionSuggestControllerProvider.notifier);

    sub.close();
    container.dispose();

    expect(() => notifier.onTextChanged('hello', 5), returnsNormally);
    expect(() => notifier.onTextChanged('@bu', 3), returnsNormally);
  });

  test('dismiss after provider dispose does not throw', () {
    final container = ProviderContainer(
      overrides: [
        suggestMentionsUseCaseProvider.overrideWith((ref) => _FakeSuggest()),
      ],
    );
    final sub = container.listen(mentionSuggestControllerProvider, (_, _) {});
    final notifier = container.read(mentionSuggestControllerProvider.notifier);

    sub.close();
    container.dispose();

    expect(notifier.dismiss, returnsNormally);
  });

  test('short or missing mention resets state', () {
    final container = makeContainer(_FakeSuggest());
    final notifier = container.read(mentionSuggestControllerProvider.notifier);

    notifier.onTextChanged('@bu', 3);
    expect(container.read(mentionSuggestControllerProvider).isLoading, isTrue);

    notifier.onTextChanged('hello', 5);
    final cleared = container.read(mentionSuggestControllerProvider);
    expect(cleared.query, isEmpty);
    expect(cleared.isLoading, isFalse);
    expect(cleared.items, isEmpty);
    expect(cleared.isVisible, isFalse);
  });

  test('query >= 2 loads suggestions after debounce', () async {
    final container = makeContainer(_FakeSuggest());
    container.listen(mentionSuggestControllerProvider, (_, _) {});
    final notifier = container.read(mentionSuggestControllerProvider.notifier);

    notifier.onTextChanged('@bu', 3);
    final loading = container.read(mentionSuggestControllerProvider);
    expect(loading.query, 'bu');
    expect(loading.isLoading, isTrue);
    expect(loading.isVisible, isTrue);

    await Future<void>.delayed(const Duration(milliseconds: 350));
    final loaded = container.read(mentionSuggestControllerProvider);
    expect(loaded.isLoading, isFalse);
    expect(loaded.items, [budi]);
    expect(loaded.query, 'bu');
    expect(loaded.isVisible, isTrue);
  });

  test('fetch failure hides suggestions', () async {
    final container = makeContainer(_FailingSuggest());
    container.listen(mentionSuggestControllerProvider, (_, _) {});
    final notifier = container.read(mentionSuggestControllerProvider.notifier);

    notifier.onTextChanged('@bu', 3);
    await Future<void>.delayed(const Duration(milliseconds: 350));

    final failed = container.read(mentionSuggestControllerProvider);
    expect(failed.query, 'bu');
    expect(failed.items, isEmpty);
    expect(failed.isLoading, isFalse);
    expect(failed.isVisible, isFalse);
  });

  test('dismiss clears suggestions', () async {
    final container = makeContainer(_FakeSuggest());
    container.listen(mentionSuggestControllerProvider, (_, _) {});
    final notifier = container.read(mentionSuggestControllerProvider.notifier);

    notifier.onTextChanged('@bu', 3);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    expect(container.read(mentionSuggestControllerProvider).items, isNotEmpty);

    notifier.dismiss();
    final dismissed = container.read(mentionSuggestControllerProvider);
    expect(dismissed.query, isEmpty);
    expect(dismissed.items, isEmpty);
  });

  test('stale fetch does not overwrite newer query', () async {
    final first =
        Completer<Either<UserProfileFailure, List<MentionSuggestion>>>();
    final second =
        Completer<Either<UserProfileFailure, List<MentionSuggestion>>>();
    var calls = 0;
    final container = makeContainer(
      _QueuedSuggest(() {
        calls += 1;
        return calls == 1 ? first.future : second.future;
      }),
    );
    container.listen(mentionSuggestControllerProvider, (_, _) {});
    final notifier = container.read(mentionSuggestControllerProvider.notifier);

    notifier.onTextChanged('@bu', 3);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    notifier.onTextChanged('@an', 3);
    await Future<void>.delayed(const Duration(milliseconds: 350));

    first.complete(Either.right(const [budi]));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(mentionSuggestControllerProvider).query, 'an');
    expect(container.read(mentionSuggestControllerProvider).items, isEmpty);

    second.complete(
      Either.right(const [
        MentionSuggestion(id: '2', username: 'andi', displayName: 'Andi'),
      ]),
    );
    await Future<void>.delayed(Duration.zero);
    expect(
      container.read(mentionSuggestControllerProvider).items.single.username,
      'andi',
    );
  });

  test('stale fetch failure does not overwrite newer query', () async {
    final first =
        Completer<Either<UserProfileFailure, List<MentionSuggestion>>>();
    final second =
        Completer<Either<UserProfileFailure, List<MentionSuggestion>>>();
    var calls = 0;
    final container = makeContainer(
      _QueuedSuggest(() {
        calls += 1;
        return calls == 1 ? first.future : second.future;
      }),
    );
    container.listen(mentionSuggestControllerProvider, (_, _) {});
    final notifier = container.read(mentionSuggestControllerProvider.notifier);

    notifier.onTextChanged('@bu', 3);
    await Future<void>.delayed(const Duration(milliseconds: 350));
    notifier.onTextChanged('@an', 3);
    await Future<void>.delayed(const Duration(milliseconds: 350));

    first.complete(Either.left(UserProfileFailure('stale')));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(mentionSuggestControllerProvider).query, 'an');
    expect(container.read(mentionSuggestControllerProvider).isLoading, isTrue);

    second.complete(Either.right(const [budi]));
    await Future<void>.delayed(Duration.zero);
    expect(container.read(mentionSuggestControllerProvider).items, [budi]);
  });

  test('in-flight fetch after dispose does not throw', () async {
    final gate =
        Completer<Either<UserProfileFailure, List<MentionSuggestion>>>();
    final container = ProviderContainer(
      overrides: [
        suggestMentionsUseCaseProvider.overrideWith(
          (ref) => _QueuedSuggest(() => gate.future),
        ),
      ],
    );
    final sub = container.listen(mentionSuggestControllerProvider, (_, _) {});
    final notifier = container.read(mentionSuggestControllerProvider.notifier);

    notifier.onTextChanged('@bu', 3);
    await Future<void>.delayed(const Duration(milliseconds: 350));

    sub.close();
    container.dispose();
    gate.complete(Either.right(const [budi]));
    await Future<void>.delayed(Duration.zero);
  });

  test('MentionSuggestState copyWith keeps unspecified fields', () {
    const original = MentionSuggestState(
      items: [budi],
      query: 'bu',
      isLoading: true,
    );
    final copied = original.copyWith();
    expect(copied.items, original.items);
    expect(copied.query, original.query);
    expect(copied.isLoading, original.isLoading);

    final updated = original.copyWith(
      items: const [],
      query: 'an',
      isLoading: false,
    );
    expect(updated.items, isEmpty);
    expect(updated.query, 'an');
    expect(updated.isLoading, isFalse);
  });
}

class _FakeSuggest implements SuggestMentionsUseCase {
  @override
  Future<Either<UserProfileFailure, List<MentionSuggestion>>> call(
    String query,
  ) async => Either.right(const [
    MentionSuggestion(id: '1', username: 'budi', displayName: 'Budi'),
  ]);
}

class _FailingSuggest implements SuggestMentionsUseCase {
  @override
  Future<Either<UserProfileFailure, List<MentionSuggestion>>> call(
    String query,
  ) async => Either.left(UserProfileFailure('offline'));
}

class _QueuedSuggest implements SuggestMentionsUseCase {
  _QueuedSuggest(this._next);

  final Future<Either<UserProfileFailure, List<MentionSuggestion>>> Function()
  _next;

  @override
  Future<Either<UserProfileFailure, List<MentionSuggestion>>> call(
    String query,
  ) => _next();
}
