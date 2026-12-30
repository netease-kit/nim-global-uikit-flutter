// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:convert';

import 'package:chatcore/chatcore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('parseTeamKind', () {
    test('unmarked teams are advanced groups', () {
      expect(parseTeamKind(null), TeamKind.advanced);
      expect(parseTeamKind(''), TeamKind.advanced);
      expect(parseTeamKind('{"other":true}'), TeamKind.advanced);
    });

    test('the bare marker means discussion group', () {
      expect(parseTeamKind(discussionGroupMarker), TeamKind.discussion);
    });

    test('the json marker means discussion group', () {
      final extension = jsonEncode(<String, bool>{discussionGroupMarker: true});
      expect(parseTeamKind(extension), TeamKind.discussion);
    });

    test('a malformed extension is treated as advanced', () {
      expect(parseTeamKind('not-json{'), TeamKind.advanced);
    });
  });

  group('clampTeamText', () {
    test('trims surrounding spaces', () {
      expect(clampTeamText('  Skyward  ', 30), 'Skyward');
    });

    test('caps by rune count', () {
      expect(clampTeamText('a' * 40, teamNameMaxLength).length, 30);
    });

    test('keeps emoji intact instead of splitting surrogate pairs', () {
      final value = '🚀' * 40;
      final clamped = clampTeamText(value, 10);
      expect(clamped.runes.length, 10);
      expect(clamped, '🚀' * 10);
    });
  });

  group('TeamSettings permissions', () {
    TeamSettings settings({
      required TeamRole role,
      required TeamInviteScope invite,
      required TeamUpdateScope update,
      int memberCount = 10,
    }) {
      return TeamSettings(
        teamId: 'team',
        name: 'Team',
        kind: TeamKind.advanced,
        myRole: role,
        memberCount: memberCount,
        inviteScope: invite,
        updateInfoScope: update,
        requireInviteeConsent: true,
        muteAllMembers: false,
      );
    }

    test('owner can always edit and invite', () {
      final owner = settings(
        role: TeamRole.owner,
        invite: TeamInviteScope.admins,
        update: TeamUpdateScope.admins,
      );
      expect(owner.canUpdateInfo, isTrue);
      expect(owner.canInvite, isTrue);
      expect(owner.canManagePermission, isTrue);
      expect(owner.canMuteAll, isTrue);
    });

    test('admin follows the platform scopes', () {
      final admin = settings(
        role: TeamRole.admin,
        invite: TeamInviteScope.admins,
        update: TeamUpdateScope.admins,
      );
      expect(admin.canUpdateInfo, isTrue);
      expect(admin.canInvite, isTrue);
      expect(admin.canManagePermission, isFalse);
      expect(admin.canMuteAll, isFalse);
    });

    test('member depends on the everyone scope', () {
      final closed = settings(
        role: TeamRole.member,
        invite: TeamInviteScope.admins,
        update: TeamUpdateScope.admins,
      );
      expect(closed.canUpdateInfo, isFalse);
      expect(closed.canInvite, isFalse);

      final open = settings(
        role: TeamRole.member,
        invite: TeamInviteScope.everyone,
        update: TeamUpdateScope.everyone,
      );
      expect(open.canUpdateInfo, isTrue);
      expect(open.canInvite, isTrue);
    });

    test('add is blocked once the member cap is reached', () {
      final full = settings(
        role: TeamRole.owner,
        invite: TeamInviteScope.everyone,
        update: TeamUpdateScope.everyone,
        memberCount: teamMemberLimit,
      );
      expect(full.canAddMembers, isFalse);
    });

    test('normal-member mute blocks members but not managers or the owner', () {
      TeamSettings muted(TeamRole role) {
        return TeamSettings(
          teamId: 'team',
          name: 'Team',
          kind: TeamKind.advanced,
          myRole: role,
          memberCount: 3,
          inviteScope: TeamInviteScope.admins,
          updateInfoScope: TeamUpdateScope.admins,
          requireInviteeConsent: true,
          muteAllMembers: true,
          muteMode: TeamMuteMode.normalMembers,
        );
      }

      expect(muted(TeamRole.member).isMutedForMe, isTrue);
      expect(muted(TeamRole.admin).isMutedForMe, isFalse);
      expect(muted(TeamRole.owner).isMutedForMe, isFalse);
    });

    test('full mute blocks every role', () {
      TeamSettings muted(TeamRole role) {
        return TeamSettings(
          teamId: 'team',
          name: 'Team',
          kind: TeamKind.advanced,
          myRole: role,
          memberCount: 3,
          inviteScope: TeamInviteScope.admins,
          updateInfoScope: TeamUpdateScope.admins,
          requireInviteeConsent: true,
          muteAllMembers: true,
          muteMode: TeamMuteMode.allMembers,
        );
      }

      expect(muted(TeamRole.member).isMutedForMe, isTrue);
      expect(muted(TeamRole.admin).isMutedForMe, isTrue);
      expect(muted(TeamRole.owner).isMutedForMe, isTrue);
    });
  });
}
