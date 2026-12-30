// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nim_core_v2/nim_core.dart';

import '../contact/contact_providers.dart';
import '../team/models.dart';

/// A keyword hit with the range to highlight inside [label].
class SearchHitRange {
  const SearchHitRange(this.start, this.end);

  final int start;
  final int end;
}

/// A matched friend.
class FriendSearchResult {
  const FriendSearchResult({
    required this.accountId,
    required this.title,
    this.avatarUrl,
    this.hit,
  });

  final String accountId;
  final String title;
  final String? avatarUrl;
  final SearchHitRange? hit;
}

/// A matched team; [advanced] distinguishes 高级群 from 讨论组.
class TeamSearchResult {
  const TeamSearchResult({
    required this.teamId,
    required this.title,
    required this.advanced,
    this.avatarUrl,
    this.hit,
  });

  final String teamId;
  final String title;
  final bool advanced;
  final String? avatarUrl;
  final SearchHitRange? hit;
}

/// Keyword search over the local contact list and the team service.
///
/// Mirrors the domestic `SearchRepo`: friends are matched locally on name,
/// alias and account id, teams come from the server-side keyword search.
abstract interface class SearchRepository {
  /// Friends whose title or account id contains [keyword].
  Future<List<FriendSearchResult>> searchFriends(String keyword);

  /// Teams whose name contains [keyword], advanced groups last.
  Future<List<TeamSearchResult>> searchTeams(String keyword);
}

/// Default implementation backed by the contact and team services.
class DefaultSearchRepository implements SearchRepository {
  DefaultSearchRepository(this._ref, {TeamService? teamService})
      : _teamService = teamService;

  final Ref _ref;
  final TeamService? _teamService;

  @override
  Future<List<FriendSearchResult>> searchFriends(String keyword) async {
    final query = keyword.trim().toLowerCase();
    if (query.isEmpty) return const [];
    final friends = await _ref.read(friendRepositoryProvider).loadFriends();
    return [
      for (final friend in friends)
        if (_match(friend.title, query) ?? _match(friend.accountId, query)
            case final hit?)
          FriendSearchResult(
            accountId: friend.accountId,
            title: friend.title,
            avatarUrl: friend.avatarUrl,
            hit: hit,
          ),
    ];
  }

  @override
  Future<List<TeamSearchResult>> searchTeams(String keyword) async {
    final query = keyword.trim();
    if (query.isEmpty) return const [];
    final teamService = _teamService ?? NimCore.instance.teamService;
    final result =
        await teamService.searchTeamByKeyword(query);
    if (!result.isSuccess || result.data == null) return const [];
    final teams = [
      for (final team in result.data!)
        if (team.isValidTeam && team.name.isNotEmpty)
          TeamSearchResult(
            teamId: team.teamId,
            title: team.name,
            // NIM has no dedicated team type for a discussion group: both
            // kinds are created as `typeNormal`, and the customer extension
            // marker is what distinguishes them. Resolve the kind from the
            // same extension the domestic client writes and the group
            // settings pages already read so legacy `typeSuper` teams stay
            // advanced groups as well.
            advanced: parseTeamKind(team.serverExtension) == TeamKind.advanced,
            avatarUrl: (team.avatar == null || team.avatar!.isEmpty)
                ? null
                : team.avatar,
            hit: _match(team.name, query.toLowerCase()),
          ),
    ];
    teams.sort((a, b) => a.advanced == b.advanced ? 0 : (a.advanced ? 1 : -1));
    return teams;
  }

  /// Case-insensitive match of [query] inside [value].
  static SearchHitRange? _match(String? value, String query) {
    if (value == null || query.isEmpty) return null;
    final index = value.toLowerCase().indexOf(query);
    return index < 0 ? null : SearchHitRange(index, index + query.length);
  }
}

/// Provides the search repository.
final searchRepositoryProvider = Provider<SearchRepository>(
  (ref) => DefaultSearchRepository(ref),
);
