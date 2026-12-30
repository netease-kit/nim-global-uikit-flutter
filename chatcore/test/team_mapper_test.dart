// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nim_core_v2/nim_core.dart';

void main() {
  group('mapTeamRole', () {
    test('maps every NIM role', () {
      expect(mapTeamRole(NIMTeamMemberRole.memberRoleOwner), TeamRole.owner);
      expect(mapTeamRole(NIMTeamMemberRole.memberRoleManager), TeamRole.admin);
      expect(mapTeamRole(NIMTeamMemberRole.memberRoleNormal), TeamRole.member);
      expect(mapTeamRole(null), TeamRole.member);
    });
  });

  group('invite and update scopes', () {
    test('invite mode round trip', () {
      expect(
        mapInviteMode(NIMTeamInviteMode.inviteModeAll),
        TeamInviteScope.everyone,
      );
      expect(
        mapInviteMode(NIMTeamInviteMode.inviteModeManager),
        TeamInviteScope.admins,
      );
      expect(
        inviteScopeToMode(TeamInviteScope.everyone),
        NIMTeamInviteMode.inviteModeAll,
      );
      expect(
        inviteScopeToMode(TeamInviteScope.admins),
        NIMTeamInviteMode.inviteModeManager,
      );
    });

    test('an unknown invite mode falls back to admins only', () {
      expect(
        mapInviteMode(NIMTeamInviteMode.unknown),
        TeamInviteScope.admins,
      );
    });

    test('update info mode round trip', () {
      expect(
        mapUpdateInfoMode(NIMTeamUpdateInfoMode.updateInfoModeAll),
        TeamUpdateScope.everyone,
      );
      expect(
        mapUpdateInfoMode(NIMTeamUpdateInfoMode.updateInfoModeManager),
        TeamUpdateScope.admins,
      );
      expect(
        updateInfoScopeToMode(TeamUpdateScope.everyone),
        NIMTeamUpdateInfoMode.updateInfoModeAll,
      );
      expect(
        updateInfoScopeToMode(TeamUpdateScope.admins),
        NIMTeamUpdateInfoMode.updateInfoModeManager,
      );
    });

    test('an unknown update mode falls back to admins only', () {
      expect(
        mapUpdateInfoMode(NIMTeamUpdateInfoMode.unknown),
        TeamUpdateScope.admins,
      );
    });
  });

  group('invitee consent', () {
    test('only noAuth disables the requirement', () {
      expect(
        mapRequireInviteeConsent(NIMTeamAgreeMode.agreeModeNoAuth),
        isFalse,
      );
      expect(mapRequireInviteeConsent(NIMTeamAgreeMode.agreeModeAuth), isTrue);
      expect(mapRequireInviteeConsent(NIMTeamAgreeMode.unknown), isTrue);
    });

    test('round trip', () {
      expect(requireConsentToAgreeMode(true), NIMTeamAgreeMode.agreeModeAuth);
      expect(
          requireConsentToAgreeMode(false), NIMTeamAgreeMode.agreeModeNoAuth);
    });
  });

  group('mute all', () {
    test('both muted modes render as on', () {
      expect(
        mapMuteAll(NIMTeamChatBannedMode.chatBannedModeBannedNormal),
        isTrue,
      );
      expect(mapMuteAll(NIMTeamChatBannedMode.chatBannedModeBannedAll), isTrue);
      expect(mapMuteAll(NIMTeamChatBannedMode.chatBannedModeNone), isFalse);
      expect(mapMuteAll(NIMTeamChatBannedMode.unknown), isFalse);
    });

    test('the client never writes bannedAll', () {
      expect(
        muteAllToBannedMode(true),
        NIMTeamChatBannedMode.chatBannedModeBannedNormal,
      );
      expect(
        muteAllToBannedMode(false),
        NIMTeamChatBannedMode.chatBannedModeNone,
      );
    });

    test('maps the exact mute mode', () {
      expect(
        mapTeamMuteMode(NIMTeamChatBannedMode.chatBannedModeNone),
        TeamMuteMode.none,
      );
      expect(
        mapTeamMuteMode(NIMTeamChatBannedMode.chatBannedModeBannedNormal),
        TeamMuteMode.normalMembers,
      );
      expect(
        mapTeamMuteMode(NIMTeamChatBannedMode.chatBannedModeBannedAll),
        TeamMuteMode.allMembers,
      );
      expect(mapTeamMuteMode(NIMTeamChatBannedMode.unknown), TeamMuteMode.none);
    });
  });

  group('mapTeamJoinOutcome', () {
    test('a free-join team joins immediately', () {
      expect(
        mapTeamJoinOutcome(_team(NIMTeamJoinMode.joinModeFree)),
        TeamJoinOutcome.joined,
      );
    });

    test('approval and invite teams only submit a request', () {
      expect(
        mapTeamJoinOutcome(_team(NIMTeamJoinMode.joinModeApply)),
        TeamJoinOutcome.requested,
      );
      expect(
        mapTeamJoinOutcome(_team(NIMTeamJoinMode.joinModeInvite)),
        TeamJoinOutcome.requested,
      );
      expect(
        mapTeamJoinOutcome(_team(NIMTeamJoinMode.unknown)),
        TeamJoinOutcome.requested,
      );
    });

    test('a missing team payload is treated as a submitted request', () {
      expect(mapTeamJoinOutcome(null), TeamJoinOutcome.requested);
    });
  });

  group('KeyValueTeamMarkStore', () {
    test('persists through the injected key-value store', () async {
      final store = _MemoryKeyValueStore();
      final markStore = KeyValueTeamMarkStore(store);

      await markStore.write('team-1', '  Renamed  ');
      expect(await markStore.read('team-1'), 'Renamed');
      expect(store.values['team.mark.team-1'], 'Renamed');

      await markStore.write('team-1', null);
      expect(await markStore.read('team-1'), isNull);
      expect(store.values.containsKey('team.mark.team-1'), isFalse);
    });

    test('falls back to memory when no store is injected', () async {
      final markStore = KeyValueTeamMarkStore(null);

      expect(await markStore.read('team-2'), isNull);
      await markStore.write('team-2', 'Local only');
      expect(await markStore.read('team-2'), 'Local only');
      await markStore.write('team-2', '   ');
      expect(await markStore.read('team-2'), isNull);
    });
  });
}

NIMTeam _team(NIMTeamJoinMode joinMode) {
  return NIMTeam(
    teamId: 'team-1',
    teamType: NIMTeamType.typeNormal,
    name: 'Team',
    ownerAccountId: 'owner',
    memberLimit: 200,
    memberCount: 2,
    createTime: 0,
    updateTime: 0,
    joinMode: joinMode,
    agreeMode: NIMTeamAgreeMode.agreeModeNoAuth,
    inviteMode: NIMTeamInviteMode.inviteModeAll,
    updateInfoMode: NIMTeamUpdateInfoMode.updateInfoModeManager,
    updateExtensionMode: NIMTeamUpdateExtensionMode.updateExtensionModeManager,
    chatBannedMode: NIMTeamChatBannedMode.chatBannedModeNone,
    isValidTeam: true,
  );
}

class _MemoryKeyValueStore implements UIKitKeyValueStore {
  final Map<String, Object?> values = <String, Object?>{};

  @override
  Future<Object?> read(String key) async => values[key];

  @override
  Future<void> write(String key, Object? value) async {
    if (value == null) {
      values.remove(key);
    } else {
      values[key] = value;
    }
  }
}
