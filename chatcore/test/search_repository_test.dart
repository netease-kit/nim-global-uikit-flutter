// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:convert';

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nim_core_v2/nim_core.dart';

void main() {
  group('searchTeams team kind', () {
    test('classifies teams by the discussion extension marker', () async {
      final repository = _repository([
        _team(id: 'advanced', name: 'Alpha'),
        _team(
          id: 'discussion-json',
          name: 'Beta',
          extension: jsonEncode(<String, bool>{discussionGroupMarker: true}),
        ),
        _team(
          id: 'discussion-plain',
          name: 'Gamma',
          extension: discussionGroupMarker,
        ),
        _team(
          id: 'legacy-advanced',
          name: 'Delta',
          type: NIMTeamType.typeSuper,
        ),
      ]);

      final results = await repository.searchTeams('a');
      final advancedById = {
        for (final result in results) result.teamId: result.advanced,
      };

      expect(advancedById['discussion-json'], isFalse);
      expect(advancedById['discussion-plain'], isFalse);
      // NIM creates both kinds as typeNormal; an unmarked team is advanced.
      expect(advancedById['advanced'], isTrue);
      // Teams created before the marker existed are still advanced groups.
      expect(advancedById['legacy-advanced'], isTrue);
    });

    test('sorts advanced groups after discussion groups', () async {
      final repository = _repository([
        _team(id: 'advanced-b', name: 'Alpha'),
        _team(id: 'discussion', name: 'Beta', extension: discussionGroupMarker),
        _team(id: 'advanced-a', name: 'Gamma'),
      ]);

      final results = await repository.searchTeams('a');

      expect(results.map((result) => result.teamId), [
        'discussion',
        'advanced-b',
        'advanced-a',
      ]);
    });
  });
}

DefaultSearchRepository _repository(List<NIMTeam> teams) {
  final container = ProviderContainer(
    overrides: <Override>[
      searchRepositoryProvider.overrideWith(
        (ref) => DefaultSearchRepository(
          ref,
          teamService: _FakeTeamService(teams),
        ),
      ),
    ],
  );
  addTearDown(container.dispose);
  return container.read(searchRepositoryProvider) as DefaultSearchRepository;
}

NIMTeam _team({
  required String id,
  required String name,
  NIMTeamType type = NIMTeamType.typeNormal,
  String? extension,
}) {
  return NIMTeam(
    teamId: id,
    teamType: type,
    name: name,
    ownerAccountId: 'owner',
    memberLimit: 200,
    memberCount: 1,
    createTime: 0,
    updateTime: 0,
    serverExtension: extension,
    joinMode: NIMTeamJoinMode.joinModeFree,
    agreeMode: NIMTeamAgreeMode.agreeModeNoAuth,
    inviteMode: NIMTeamInviteMode.inviteModeAll,
    updateInfoMode: NIMTeamUpdateInfoMode.updateInfoModeManager,
    updateExtensionMode:
        NIMTeamUpdateExtensionMode.updateExtensionModeManager,
    chatBannedMode: NIMTeamChatBannedMode.chatBannedModeNone,
    isValidTeam: true,
  );
}

class _FakeTeamService implements TeamService {
  _FakeTeamService(this.teams);

  final List<NIMTeam> teams;

  @override
  Future<NIMResult<List<NIMTeam>>> searchTeamByKeyword(String keyword) async {
    return NIMResult.success(data: teams);
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
