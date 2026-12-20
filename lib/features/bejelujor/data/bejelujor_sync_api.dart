import 'package:dio/dio.dart';

/// Gagal dari API sinkronisasi. [code] = `error_code` dari server, atau
/// fallback dari HTTP status. Pesan untuk user dibuat di UI lewat ARB.
class BejelujorSyncException implements Exception {
  BejelujorSyncException(this.code);

  final String code;

  @override
  String toString() => 'BejelujorSyncException($code)';
}

/// Isi snapshot untuk `POST /trees` (silsilah lokal yang naik ke online).
class BejelujorSyncSnapshot {
  const BejelujorSyncSnapshot({
    required this.tree,
    required this.persons,
    required this.families,
    required this.familyChildren,
    required this.events,
    this.appellations = const [],
    this.personTitles = const [],
    this.clans = const [],
    this.personClans = const [],
  });

  /// Berisi `id` dan `title`.
  final Map<String, Object?> tree;
  final List<Map<String, Object?>> persons;
  final List<Map<String, Object?>> families;
  final List<Map<String, Object?>> familyChildren;
  final List<Map<String, Object?>> events;

  /// Petuturan panggilan kekerabatan. Opsional di API (default kosong).
  final List<Map<String, Object?>> appellations;

  /// Gelar adat (Phase 6C). Opsional di API (default kosong).
  final List<Map<String, Object?>> personTitles;

  /// Katalog marga (Phase 6D). Opsional di API (default kosong).
  final List<Map<String, Object?>> clans;

  /// Link orang-marga (Phase 6D). Opsional di API (default kosong).
  final List<Map<String, Object?>> personClans;

  Map<String, Object?> toJson() => {
    'tree': tree,
    'persons': persons,
    'families': families,
    'family_children': familyChildren,
    'events': events,
    'person_appellations': appellations,
    'person_titles': personTitles,
    'clans': clans,
    'person_clans': personClans,
  };
}

/// Satu op di `POST /trees/:id/ops`. Field yang null tidak ikut dikirim.
class BejelujorSyncOp {
  const BejelujorSyncOp({
    required this.opId,
    required this.entity,
    required this.action,
    this.id,
    this.familyId,
    this.personId,
    this.baseRev = 0,
    this.fields,
  });

  final String opId;

  /// `person | family | family_child | event`.
  final String entity;

  /// `upsert | delete`.
  final String action;

  /// Untuk entity selain family_child.
  final String? id;

  /// Khusus family_child.
  final String? familyId;
  final String? personId;
  final int baseRev;

  /// Hanya kolom yang berubah. Null berarti kolom dikosongkan.
  final Map<String, Object?>? fields;

  Map<String, Object?> toJson() => {
    'op_id': opId,
    'entity': entity,
    'action': action,
    if (id != null) 'id': id,
    if (familyId != null) 'family_id': familyId,
    if (personId != null) 'person_id': personId,
    'base_rev': baseRev,
    if (fields != null) 'fields': fields,
  };
}

/// Satu baris dari `GET /api/v1/bejelujor/trees`.
class BejelujorRemoteTreeSummary {
  const BejelujorRemoteTreeSummary({
    required this.id,
    required this.title,
    required this.myRole,
    required this.rev,
  });

  final String id;
  final String title;
  final String myRole;
  final int rev;
}

class BejelujorPullResult {
  const BejelujorPullResult({
    required this.rev,
    required this.myRole,
    required this.hasMore,
    required this.nextSince,
    required this.rows,
    this.title,
  });

  /// Rev tree saat query. Disimpan sebagai `remote_rev` setelah semua halaman.
  final int rev;
  final String myRole;
  final bool hasMore;

  /// Lanjutkan dengan `since = nextSince` saat [hasMore].
  final int? nextSince;

  /// Judul silsilah di server. Null kalau server belum mengirimnya.
  final String? title;

  /// Kunci: `persons`, `families`, `family_children`, `events`.
  /// Baris dengan `deleted_at` tidak null adalah tombstone.
  final Map<String, List<Map<String, Object?>>> rows;
}

class BejelujorPushConflict {
  const BejelujorPushConflict({
    required this.entity,
    required this.id,
    required this.mine,
    required this.theirs,
    this.rowRev = 0,
  });

  final String entity;
  final String id;
  final Map<String, Object?> mine;
  final Map<String, Object?> theirs;

  /// Rev baris server saat konflik terdeteksi (untuk base_rev resolve).
  final int rowRev;
}

class BejelujorPushResult {
  const BejelujorPushResult({
    required this.rev,
    required this.applied,
    required this.rejected,
    this.conflicted = const [],
  });

  final int rev;
  final List<String> applied;
  final List<({String opId, String code})> rejected;
  final List<BejelujorPushConflict> conflicted;
}

class BejelujorTreeMember {
  const BejelujorTreeMember({
    required this.userId,
    required this.role,
    required this.joinedAt,
    this.username,
    this.displayName,
    this.avatarUrl,
    this.linkedPersonId,
  });

  final String userId;
  final String role;
  final String joinedAt;
  final String? username;
  final String? displayName;
  final String? avatarUrl;
  final String? linkedPersonId;
}

class BejelujorTreeInvite {
  const BejelujorTreeInvite({
    required this.token,
    required this.role,
    required this.expiresAt,
    required this.url,
    this.inviteeUserId,
  });

  final String token;
  final String role;
  final String expiresAt;
  final String url;
  final String? inviteeUserId;
}

class BejelujorPendingInvite {
  const BejelujorPendingInvite({
    required this.token,
    required this.role,
    required this.treeId,
    required this.treeTitle,
    required this.createdAt,
    required this.expiresAt,
    required this.url,
    this.inviterUserId,
    this.inviterUsername,
    this.inviterDisplayName,
    this.inviterAvatarUrl,
  });

  final String token;
  final String role;
  final String treeId;
  final String treeTitle;
  final String createdAt;
  final String expiresAt;
  final String url;
  final String? inviterUserId;
  final String? inviterUsername;
  final String? inviterDisplayName;
  final String? inviterAvatarUrl;
}

/// Klien `/api/v1/bejelujor/trees`. Error dipetakan ke [BejelujorSyncException].
class BejelujorSyncApi {
  BejelujorSyncApi(this._dio);

  final Dio _dio;

  static const _base = '/api/v1/bejelujor';
  static const _tables = [
    'persons',
    'families',
    'family_children',
    'events',
    'person_appellations',
    'person_titles',
    'clans',
    'person_clans',
  ];

  /// 201 -> rev. 409 `TREE_EXISTS` -> exception (pemilik sama menganggap sukses).
  Future<int> createTree(BejelujorSyncSnapshot snapshot) => _guard(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/trees',
      data: snapshot.toJson(),
    );
    return (_data(res)['rev'] as num).toInt();
  });

  /// Silsilah online di mana akun login anggota aktif (rehydrate cache lokal).
  Future<List<BejelujorRemoteTreeSummary>> listMyTrees() => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>('$_base/trees');
    final trees = _data(res)['trees'];
    if (trees is! List) throw BejelujorSyncException('INVALID_RESPONSE');
    return [
      for (final raw in trees)
        BejelujorRemoteTreeSummary(
          id: (raw as Map)['id'] as String,
          title: raw['title'] as String? ?? 'Silsilah',
          myRole: raw['my_role'] as String,
          rev: (raw['rev'] as num?)?.toInt() ?? 0,
        ),
    ];
  });

  Future<BejelujorPullResult> pull(String treeId, {required int since}) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '$_base/trees/${_id(treeId)}/changes',
          queryParameters: {'since': since},
        );
        final data = _data(res);
        return BejelujorPullResult(
          rev: (data['rev'] as num).toInt(),
          myRole: data['my_role'] as String,
          hasMore: data['has_more'] as bool,
          nextSince: (data['next_since'] as num?)?.toInt(),
          rows: {for (final t in _tables) t: _rows(data[t])},
          title: data['title'] as String?,
        );
      });

  /// Rev tree di server (poll indikator remote). Tidak mengunduh baris.
  Future<int> fetchRev(String treeId) => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/trees/${_id(treeId)}/rev',
    );
    return (_data(res)['rev'] as num).toInt();
  });

  Future<BejelujorPushResult> push(String treeId, List<BejelujorSyncOp> ops) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '$_base/trees/${_id(treeId)}/ops',
          data: {
            'ops': [for (final op in ops) op.toJson()],
          },
        );
        final data = _data(res);
        final conflictedRaw = data['conflicted'];
        return BejelujorPushResult(
          rev: (data['rev'] as num).toInt(),
          applied: (data['applied'] as List).cast<String>(),
          rejected: [
            for (final r in data['rejected'] as List)
              (opId: (r as Map)['op_id'] as String, code: r['code'] as String),
          ],
          conflicted: [
            for (final c in (conflictedRaw as List?) ?? const [])
              BejelujorPushConflict(
                entity: (c as Map)['entity'] as String,
                id: c['id'] as String,
                mine: Map<String, Object?>.from((c['mine'] as Map?) ?? const {}),
                theirs: Map<String, Object?>.from(
                  (c['theirs'] as Map?) ?? const {},
                ),
                rowRev: (c['row_rev'] as num?)?.toInt() ?? 0,
              ),
          ],
        );
      });

  Future<void> deleteTree(String treeId) => _guard(() async {
    await _dio.delete<Map<String, dynamic>>('$_base/trees/${_id(treeId)}');
  });

  Future<List<Map<String, dynamic>>> listHistory(
    String treeId, {
    String? entity,
    String? entityId,
    int limit = 50,
  }) => _guard(() async {
    final res = await _dio.get<Map<String, dynamic>>(
      '$_base/trees/${_id(treeId)}/history',
      queryParameters: {
        'entity': ?entity,
        'entity_id': ?entityId,
        'limit': limit,
      },
    );
    final items = _data(res)['items'];
    if (items is! List) throw BejelujorSyncException('INVALID_RESPONSE');
    return [
      for (final raw in items) Map<String, dynamic>.from(raw as Map),
    ];
  });

  /// Salinan mandiri di server. Return id + rev pohon baru.
  Future<({String id, int rev})> forkTree(String treeId) => _guard(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/trees/${_id(treeId)}/fork',
    );
    final data = _data(res);
    return (
      id: data['id'] as String,
      rev: (data['rev'] as num).toInt(),
    );
  });

  Future<List<BejelujorTreeMember>> listMembers(String treeId) =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '$_base/trees/${_id(treeId)}/members',
        );
        final members = _data(res)['members'];
        if (members is! List) throw BejelujorSyncException('INVALID_RESPONSE');
        return [
          for (final m in members)
            BejelujorTreeMember(
              userId: (m as Map)['user_id'] as String,
              role: m['role'] as String,
              joinedAt: m['joined_at'] as String? ?? '',
              username: m['username'] as String?,
              displayName: m['display_name'] as String?,
              avatarUrl: m['avatar_url'] as String?,
              linkedPersonId: m['linked_person_id'] as String?,
            ),
        ];
      });

  /// Kaitkan person ke anggota aktif. Return rev pohon setelah bump.
  Future<int> linkPersonUser({
    required String treeId,
    required String personId,
    required String userId,
  }) => _guard(() async {
    final res = await _dio.put<Map<String, dynamic>>(
      '$_base/trees/${_id(treeId)}/persons/${_id(personId)}/linked-user',
      data: {'user_id': userId},
    );
    return (_data(res)['rev'] as num).toInt();
  });

  Future<int> unlinkPersonUser({
    required String treeId,
    required String personId,
  }) => _guard(() async {
    final res = await _dio.delete<Map<String, dynamic>>(
      '$_base/trees/${_id(treeId)}/persons/${_id(personId)}/linked-user',
    );
    return (_data(res)['rev'] as num).toInt();
  });

  Future<BejelujorTreeInvite> createInvite({
    required String treeId,
    required String role,
    String? username,
  }) => _guard(() async {
    final body = <String, Object?>{
      'role': role,
      if (username != null && username.trim().isNotEmpty)
        'username': username.trim().replaceFirst(RegExp(r'^@'), ''),
    };
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/trees/${_id(treeId)}/invites',
      data: body,
    );
    final data = _data(res);
    return BejelujorTreeInvite(
      token: data['token'] as String,
      role: data['role'] as String,
      expiresAt: data['expires_at'] as String,
      url: data['url'] as String,
      inviteeUserId: data['invitee_user_id'] as String?,
    );
  });

  Future<List<BejelujorPendingInvite>> listPendingInvites() =>
      _guard(() async {
        final res = await _dio.get<Map<String, dynamic>>(
          '$_base/invites/pending',
        );
        final invites = _data(res)['invites'];
        if (invites is! List) throw BejelujorSyncException('INVALID_RESPONSE');
        return [
          for (final raw in invites)
            BejelujorPendingInvite(
              token: (raw as Map)['token'] as String,
              role: raw['role'] as String,
              treeId: raw['tree_id'] as String,
              treeTitle: raw['tree_title'] as String? ?? '',
              createdAt: raw['created_at'] as String? ?? '',
              expiresAt: raw['expires_at'] as String? ?? '',
              url: raw['url'] as String? ?? '',
              inviterUserId: (raw['invited_by'] as Map?)?['user_id'] as String?,
              inviterUsername:
                  (raw['invited_by'] as Map?)?['username'] as String?,
              inviterDisplayName:
                  (raw['invited_by'] as Map?)?['display_name'] as String?,
              inviterAvatarUrl:
                  (raw['invited_by'] as Map?)?['avatar_url'] as String?,
            ),
        ];
      });

  Future<({String treeId, String role})> acceptInvite(String token) =>
      _guard(() async {
        final res = await _dio.post<Map<String, dynamic>>(
          '$_base/invites/${_id(token)}/accept',
        );
        final data = _data(res);
        return (
          treeId: data['tree_id'] as String,
          role: data['role'] as String,
        );
      });

  Future<void> declineInvite(String token) => _guard(() async {
    await _dio.post<Map<String, dynamic>>(
      '$_base/invites/${_id(token)}/decline',
    );
  });

  Future<void> revokeMember({
    required String treeId,
    required String userId,
  }) => _guard(() async {
    await _dio.delete<Map<String, dynamic>>(
      '$_base/trees/${_id(treeId)}/members/${_id(userId)}',
    );
  });

  Future<({String newOwnerUserId, String myRole})> transferOwnership({
    required String treeId,
    required String newOwnerUserId,
    String? password,
    String? appleAuthorizationCode,
  }) => _guard(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/trees/${_id(treeId)}/transfer-ownership',
      data: {
        'new_owner_user_id': newOwnerUserId,
        if (password != null && password.isNotEmpty) 'password': password,
        if (appleAuthorizationCode != null && appleAuthorizationCode.isNotEmpty)
          'apple_authorization_code': appleAuthorizationCode,
      },
    );
    final data = _data(res);
    return (
      newOwnerUserId: data['new_owner_user_id'] as String,
      myRole: data['my_role'] as String,
    );
  });

  /// Buat tautan publik (owner). Living dimask kecuali [includeLiving].
  Future<({String slug, String url, bool includeLiving})> createPublicShare({
    required String treeId,
    bool includeLiving = false,
  }) => _guard(() async {
    final res = await _dio.post<Map<String, dynamic>>(
      '$_base/trees/${_id(treeId)}/public-shares',
      data: {'include_living': includeLiving},
    );
    final data = _data(res);
    return (
      slug: data['slug'] as String,
      url: data['url'] as String,
      includeLiving: data['include_living'] == true,
    );
  });

  String _id(String treeId) => Uri.encodeComponent(treeId);

  Map<String, dynamic> _data(Response<Map<String, dynamic>> res) {
    final data = res.data?['data'];
    if (data is! Map<String, dynamic>) {
      throw BejelujorSyncException('INVALID_RESPONSE');
    }
    return data;
  }

  List<Map<String, Object?>> _rows(Object? raw) => [
    for (final r in (raw as List?) ?? const <Object?>[])
      Map<String, Object?>.from(r as Map),
  ];

  Future<T> _guard<T>(Future<T> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw BejelujorSyncException(_codeOf(e));
    }
  }

  String _codeOf(DioException e) {
    final body = e.response?.data;
    if (body is Map && body['error_code'] is String) {
      return body['error_code'] as String;
    }
    if (e.response == null) return 'NETWORK';
    return e.response?.statusCode == 404 ? 'TREE_NOT_FOUND' : 'UNKNOWN';
  }
}
