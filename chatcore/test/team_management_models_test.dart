// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TeamMember member({
    String accountId = 'account-1',
    TeamMemberRole role = TeamMemberRole.member,
    String? alias,
    String teamNick = '',
    String? name,
  }) {
    return TeamMember(
      teamId: 'team-1',
      accountId: accountId,
      role: role,
      teamNick: teamNick,
      title: alias ?? teamNick,
      alias: alias,
      name: name,
    );
  }

  test('search matches alias, team nickname, name and account id', () {
    final value = member(
      alias: 'Sky',
      teamNick: 'Blue Bird',
      name: 'Aisha Patel',
      accountId: 'user-42',
    );

    expect(value.matches('sky'), isTrue);
    expect(value.matches('blue'), isTrue);
    expect(value.matches('AISHA'), isTrue);
    expect(value.matches('USER-42'), isTrue);
    expect(value.matches('missing'), isFalse);
  });

  test('role ordering keeps owner before administrators and members', () {
    expect(TeamMemberRole.owner.sortOrder,
        lessThan(TeamMemberRole.admin.sortOrder));
    expect(TeamMemberRole.admin.sortOrder,
        lessThan(TeamMemberRole.member.sortOrder));
    expect(TeamMemberRole.member.sortOrder,
        lessThan(TeamMemberRole.unknown.sortOrder));
  });

  test('management snapshot exposes role-based write permissions', () {
    const snapshot = TeamManagementSnapshot(
      teamId: 'team-1',
      kind: TeamKind.advanced,
      myRole: TeamMemberRole.owner,
      memberCount: 3,
      managerAccountIds: <String>['admin-1'],
      managerLimit: 10,
      inviteScope: TeamInviteScope.admins,
      updateInfoScope: TeamUpdateScope.admins,
      requireInviteeConsent: true,
      capabilities: EffectiveTeamCapabilities(
        canMentionAll: true,
        canUseTopMessage: true,
        canConfigureJoinApproval: true,
        canConfigureJoinMode: true,
        joinMode: TeamJoinMode.approval,
      ),
    );

    expect(snapshot.isOwner, isTrue);
    expect(snapshot.canManageManagers, isTrue);
    expect(snapshot.canEditJoinSettings, isTrue);
    expect(snapshot.copyWith(myRole: TeamMemberRole.member).canManageManagers,
        isFalse);
  });
}
