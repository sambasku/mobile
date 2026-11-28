import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:hooks_riverpod/hooks_riverpod.dart';
import 'package:sambasku_mobile/features/auth/presentation/models/auth_status_state.dart';
import 'package:sambasku_mobile/features/auth/presentation/providers/auth_status_providers.dart';
import 'package:sambasku_mobile/features/vote/data/providers/vote_data_providers.dart';
import 'package:sambasku_mobile/features/vote/domain/entities/vote_deck_item.dart';
import 'package:sambasku_mobile/features/vote/domain/entities/vote_target.dart';
import 'package:sambasku_mobile/features/vote/domain/entities/vote_view.dart';
import 'package:sambasku_mobile/features/vote/domain/entities/vote_voter.dart';
import 'package:sambasku_mobile/features/vote/domain/failures/vote_failure.dart';
import 'package:sambasku_mobile/features/vote/domain/providers/vote_domain_providers.dart';
import 'package:sambasku_mobile/features/vote/domain/repositories/vote_repository.dart';
import 'package:sambasku_mobile/features/vote/domain/usecases/get_vote_deck_use_case.dart';
import 'package:sambasku_mobile/features/vote/domain/usecases/toggle_vote_use_case.dart';
import 'package:sambasku_mobile/features/vote/presentation/providers/vote_deck_providers.dart';
import 'package:sambasku_mobile/features/vote/presentation/providers/vote_providers.dart';
import 'package:shared_preferences/shared_preferences.dart';

VoteDeckItem _item(String id) => VoteDeckItem(
      // 0101: id = ID makna, wordId = kata induk.
      id: id,
      wordId: 'word-$id',
      lemma: 'kata-$id',
      languageId: 'lang',
      languageCode: 'id',
      wordType: 'noun',
      status: 'published',
      isVerified: true,
      approvedAt: '2026-01-01T00:00:00.000Z',
      orderIndex: 1,
      sense: 'arti $id',
    );

class _FakeAuthStatus extends AuthStatusNotifier {
  @override
  Future<AuthStatusState> build() async =>
      const AuthStatusState(isAuth: true, username: 'tester');
}

class _FakeDeckRepo implements VoteRepository {
  _FakeDeckRepo(this.deckItems);

  List<VoteDeckItem> deckItems;
  final List<({VoteTarget target, int value})> toggles = [];
  final List<String> skipped = [];
  final List<String> unskipped = [];

  @override
  Future<Either<VoteFailure, Map<String, VoteCounts>>> countMany(
    List<VoteTarget> targets,
  ) async =>
      Either.right({});

  @override
  Future<Either<VoteFailure, Map<String, int>>> myVotes(
    List<VoteTarget> targets,
  ) async =>
      Either.right({});

  @override
  Future<Either<VoteFailure, VoteView>> toggle(
    VoteTarget target,
    int value,
  ) async {
    toggles.add((target: target, value: value));
    return Either.right(VoteView(target: target, myVote: value));
  }

  @override
  Future<Either<VoteFailure, VoteDeckPage>> getDeck({
    int limit = 10,
    String? cursor,
  }) async {
    return Either.right(
      VoteDeckPage(items: List.of(deckItems), hasMore: false),
    );
  }

  @override
  Future<Either<VoteFailure, VoteDeckPage>> getCheckDeck({
    int limit = 20,
    String? cursor,
    String? q,
    bool randomize = false,
  }) async {
    return Either.right(
      VoteDeckPage(items: List.of(deckItems), hasMore: false),
    );
  }

  @override
  Future<Either<VoteFailure, Unit>> skipMeaning(String meaningId) async {
    skipped.add(meaningId);
    return Either.right(unit);
  }

  @override
  Future<Either<VoteFailure, Unit>> unskipMeaning(String meaningId) async {
    unskipped.add(meaningId);
    return Either.right(unit);
  }

  @override
  Future<Either<VoteFailure, VoteVotersPage>> listVoters(
    VoteTarget target, {
    int limit = 20,
    String? cursor,
  }) async =>
      Either.right(const VoteVotersPage(items: [], hasMore: false));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _FakeDeckRepo repo;
  late ProviderContainer container;

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    repo = _FakeDeckRepo([_item('a'), _item('b'), _item('c')]);
    container = ProviderContainer(
      overrides: [
        authStatusProvider.overrideWith(_FakeAuthStatus.new),
        getVoteDeckUseCaseProvider.overrideWithValue(
          GetVoteDeckUseCase(repo),
        ),
        toggleVoteUseCaseProvider.overrideWithValue(
          ToggleVoteUseCase(repo),
        ),
        voteRepositoryProvider.overrideWithValue(repo),
      ],
    );
  });

  tearDown(() => container.dispose());

  Future<VoteDeckState> ready() async {
    // Auth harus siap dulu: watch AsyncNotifier lain sebelum auth settle
    // bisa membuat .future deck menggantung.
    await container.read(authStatusProvider.future);
    return container.read(voteDeckControllerProvider.future);
  }

  test('skipAndAdvance menghapus kartu dan menyimpan rewind', () async {
    final initial = await ready();
    expect(initial.items.map((i) => i.id), ['a', 'b', 'c']);

    container
        .read(voteDeckControllerProvider.notifier)
        .skipAndAdvance(initial.items.first);

    final state = container.read(voteDeckControllerProvider).value!;
    expect(state.items.map((i) => i.id), ['b', 'c']);
    expect(state.canRewind, isTrue);
    expect(state.rewindEntry?.item.id, 'a');
    expect(state.rewindEntry?.kind, VoteDeckRewindKind.skip);

    await Future<void>.delayed(Duration.zero);
    expect(repo.skipped, ['a']);
  });

  test('rewind skip mengembalikan kartu ke depan antrean', () async {
    final initial = await ready();
    container
        .read(voteDeckControllerProvider.notifier)
        .skipAndAdvance(initial.items.first);

    final failure =
        await container.read(voteDeckControllerProvider.notifier).rewind();

    expect(failure, isNull);
    final state = container.read(voteDeckControllerProvider).value!;
    expect(state.items.map((i) => i.id), ['a', 'b', 'c']);
    expect(state.canRewind, isFalse);
    expect(repo.toggles, isEmpty);
    expect(repo.unskipped, repo.skipped);
  });

  test('castOptimistic drop kartu segera; rewind cancel job belum terkirim',
      () async {
    final initial = await ready();
    final first = initial.items.first;

    container.read(voteDeckControllerProvider.notifier).castOptimistic(
          item: first,
          value: 1,
        );

    var state = container.read(voteDeckControllerProvider).value!;
    expect(state.items.map((i) => i.id), ['b', 'c']);
    expect(state.rewindEntry?.kind, VoteDeckRewindKind.upvote);

    // Rewind sebelum worker sempat POST → cancel queue, tanpa toggle.
    final rewindFailure =
        await container.read(voteDeckControllerProvider.notifier).rewind();
    expect(rewindFailure, isNull);
    expect(repo.toggles, isEmpty);

    state = container.read(voteDeckControllerProvider).value!;
    expect(state.items.map((i) => i.id), ['a', 'b', 'c']);
    expect(state.canRewind, isFalse);
  });

  test('castOptimistic setelah settle + rewind undo via toggle', () async {
    final initial = await ready();
    final first = initial.items.first;

    container.read(voteDeckControllerProvider.notifier).castOptimistic(
          item: first,
          value: 1,
        );

    for (var i = 0; i < 40 && repo.toggles.isEmpty; i++) {
      await Future<void>.delayed(Duration.zero);
    }
    expect(repo.toggles.length, 1);
    expect(repo.toggles.first.value, 1);

    final rewindFailure =
        await container.read(voteDeckControllerProvider.notifier).rewind();
    expect(rewindFailure, isNull);
    expect(repo.toggles.length, 2);
    expect(repo.toggles.last.value, 1);

    final state = container.read(voteDeckControllerProvider).value!;
    expect(state.items.map((i) => i.id), ['a', 'b', 'c']);
    expect(state.canRewind, isFalse);
  });

  test('openDetail: vote di detail = kartu dibuang + bisa di-undo', () async {
    final initial = await ready();
    final first = initial.items.first;
    final target = VoteTarget(type: 'meaning', id: first.id);

    final dropped = await container
        .read(voteDeckControllerProvider.notifier)
        .openDetail(first, () async {
      // Halaman detail: muat state vote lalu user menekan upvote.
      await container.read(voteControllerProvider(target).future);
      await container.read(voteControllerProvider(target).notifier).toggle(1);
      return null;
    });

    expect(dropped, isTrue);
    final state = container.read(voteDeckControllerProvider).value!;
    expect(state.items.map((i) => i.id), ['b', 'c']);
    expect(state.rewindEntry?.kind, VoteDeckRewindKind.upvote);
  });

  test('openDetail: kembali tanpa vote = kartu tetap di depan', () async {
    final initial = await ready();
    final first = initial.items.first;
    final target = VoteTarget(type: 'meaning', id: first.id);

    final dropped = await container
        .read(voteDeckControllerProvider.notifier)
        .openDetail(first, () async {
      await container.read(voteControllerProvider(target).future);
      return null;
    });

    expect(dropped, isFalse);
    final state = container.read(voteDeckControllerProvider).value!;
    expect(state.items.map((i) => i.id), ['a', 'b', 'c']);
    expect(state.canRewind, isFalse);
  });

  test('patchWordClass update chip tanpa menggeser antrean (#263)', () async {
    final initial = await ready();
    expect(initial.items.map((i) => i.id), ['a', 'b', 'c']);
    expect(initial.items.first.wordClass, isNull);

    const next = VoteDeckWordClass(
      id: 'wc-verb',
      code: 'kata_kerja',
      name: 'Kata Kerja',
      alias: 'v',
    );
    container
        .read(voteDeckControllerProvider.notifier)
        .patchWordClass('a', next);

    final state = container.read(voteDeckControllerProvider).value!;
    expect(state.items.map((i) => i.id), ['a', 'b', 'c']);
    expect(state.items.first.wordClass?.id, 'wc-verb');
    expect(state.items.first.wordClass?.code, 'kata_kerja');
    expect(state.canRewind, isFalse);
  });

  test('refreshKeepingFront pin meaning aktif ke depan (#263)', () async {
    await ready();
    // Simulasikan urutan API baru yang beda dari posisi lokal.
    repo.deckItems = [_item('c'), _item('a'), _item('b')];

    await container
        .read(voteDeckControllerProvider.notifier)
        .refreshKeepingFront('b');

    final state = container.read(voteDeckControllerProvider).value!;
    expect(state.items.map((i) => i.id), ['b', 'c', 'a']);
  });

  test('patchPronunciation isi semua kartu lemma yang sama (#274)', () async {
    // Dua makna satu kata + satu lemma lain.
    final m1 = _item('m1').copyWith(wordId: 'word-same', lemma: 'sama');
    final m2 = _item('m2').copyWith(wordId: 'word-same', lemma: 'sama');
    final other = _item('other');
    repo.deckItems = [m1, m2, other];

    await ready();
    container.read(voteDeckControllerProvider.notifier).patchPronunciation(
          'word-same',
          pronunciationValue: '/sa.ma/',
          hasAudio: true,
        );

    final state = container.read(voteDeckControllerProvider).value!;
    expect(state.items[0].pronunciationValue, '/sa.ma/');
    expect(state.items[0].hasAudio, isTrue);
    expect(state.items[1].pronunciationValue, '/sa.ma/');
    expect(state.items[1].hasAudio, isTrue);
    expect(state.items[2].pronunciationValue, isNull);
    expect(state.items[2].hasAudio, isFalse);
  });
}
