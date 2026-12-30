// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nim_core_v2/nim_core.dart';

void main() {
  test(
      'advanced groups created from the picker let the selected members join immediately',
      () async {
    final teamService = _FakeTeamService();
    final service = NimGroupCreationService(
      teamService: teamService,
      storageService: _FakeStorageService(),
      conversationIdUtil: _FakeConversationIdUtil(),
    );

    final result = await service.createGroup(
      kind: GroupKind.advanced,
      memberIds: const ['a1', 'a2'],
      name: 'Trip',
    );

    expect(result.teamId, 'team-1');
    expect(teamService.invitees, ['a1', 'a2']);
    expect(
      teamService.params!.agreeMode,
      NIMTeamAgreeMode.agreeModeNoAuth,
    );
  });

  test('discussion groups keep the immediate join defaults', () async {
    final teamService = _FakeTeamService();
    final service = NimGroupCreationService(
      teamService: teamService,
      storageService: _FakeStorageService(),
      conversationIdUtil: _FakeConversationIdUtil(),
    );

    await service.createGroup(
      kind: GroupKind.discussion,
      memberIds: const ['a1'],
    );

    expect(teamService.params!.agreeMode, NIMTeamAgreeMode.agreeModeNoAuth);
    expect(teamService.invitees, ['a1']);
  });
}

class _FakeTeamService implements TeamService {
  NIMCreateTeamParams? params;
  List<String>? invitees;

  @override
  Future<NIMResult<NIMCreateTeamResult>> createTeam(
    NIMCreateTeamParams createTeamParams,
    List<String>? inviteeAccountIds,
    String? postscript,
    NIMAntispamConfig? antispamConfig,
  ) async {
    params = createTeamParams;
    invitees = inviteeAccountIds;
    return NIMResult.success(
      data: NIMCreateTeamResult(
        team: NIMTeam(
          teamId: 'team-1',
          teamType: NIMTeamType.typeNormal,
          name: createTeamParams.name,
          ownerAccountId: 'me',
          memberLimit: 200,
          memberCount: 1 + (inviteeAccountIds?.length ?? 0),
          createTime: 0,
          updateTime: 0,
          joinMode: NIMTeamJoinMode.joinModeFree,
          agreeMode: NIMTeamAgreeMode.agreeModeNoAuth,
          inviteMode: NIMTeamInviteMode.inviteModeAll,
          updateInfoMode: NIMTeamUpdateInfoMode.updateInfoModeManager,
          updateExtensionMode:
              NIMTeamUpdateExtensionMode.updateExtensionModeManager,
          chatBannedMode: NIMTeamChatBannedMode.chatBannedModeNone,
          isValidTeam: true,
        ),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeConversationIdUtil implements ConversationIdUtil {
  @override
  Future<NIMResult<String>> teamConversationId(String teamId) async {
    return NIMResult.success(data: 'team:$teamId');
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeStorageService implements StorageService {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
