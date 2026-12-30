// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import 'mappers.dart';
import 'models.dart';
import '../team/models.dart';
import '../team/team_mapper.dart';

/// Reads joined teams and team profiles.
abstract interface class TeamRepository {
  Future<List<TeamSummary>> loadJoinedTeams();
  Future<TeamProfile> loadTeamProfile(String teamId);
  Future<TeamProfile?> searchTeam(String teamId);
  Future<TeamJoinOutcome> applyJoinTeam(String teamId);
  Stream<void> get changes;
}

/// A [TeamRepository] backed by the NIM team service.
class NimTeamRepository implements TeamRepository {
  NimTeamRepository() {
    _subscriptions.add(
      NimCore.instance.teamService.onTeamJoined
          .listen((_) => _changes.add(null)),
    );
    _subscriptions.add(
      NimCore.instance.teamService.onTeamLeft.listen((_) => _changes.add(null)),
    );
    _subscriptions.add(
      NimCore.instance.teamService.onTeamInfoUpdated.listen(
        (_) => _changes.add(null),
      ),
    );
    _subscriptions.add(
      NimCore.instance.teamService.onTeamDismissed.listen(
        (_) => _changes.add(null),
      ),
    );
  }

  final _changes = StreamController<void>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<TeamSummary>> loadJoinedTeams() async {
    final result = await NimCore.instance.teamService.getJoinedTeamList(
      const <NIMTeamType>[],
    );
    if (!result.isSuccess || result.data == null) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to load joined teams',
      );
    }
    return result.data!.map(TeamMapper.summary).toList(growable: false);
  }

  @override
  Future<TeamProfile> loadTeamProfile(String teamId) async {
    final result = await NimCore.instance.teamService.getTeamInfo(
      teamId,
      NIMTeamType.typeNormal,
    );
    if (!result.isSuccess || result.data == null) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to load the team profile',
      );
    }
    final team = result.data!;
    return TeamMapper.profile(team, isJoined: team.isValidTeam);
  }

  @override
  Future<TeamProfile?> searchTeam(String teamId) async {
    final result = await NimCore.instance.teamService.getTeamInfo(
      teamId,
      NIMTeamType.typeNormal,
    );
    if (!result.isSuccess || result.data == null) {
      return null;
    }
    final team = result.data!;
    return TeamMapper.profile(team, isJoined: team.isValidTeam);
  }

  @override
  Future<TeamJoinOutcome> applyJoinTeam(String teamId) async {
    final result = await NimCore.instance.teamService.applyJoinTeam(
      teamId,
      NIMTeamType.typeNormal,
      null,
    );
    if (!result.isSuccess) {
      // NIM reports `alreadyInTeam` when the account joined in another client
      // or a previous request was approved; treat it like a direct join.
      if (result.code == teamAlreadyJoinedCode) {
        return TeamJoinOutcome.joined;
      }
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to apply to join the team',
      );
    }
    return mapTeamJoinOutcome(result.data);
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _changes.close();
  }
}
