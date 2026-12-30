// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/src/contact/mappers.dart';
import 'package:chatcore/src/contact/models.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nim_core_v2/nim_core.dart';

void main() {
  group('FriendMapper', () {
    test('uses alias, name and account fallbacks and maps profile fields', () {
      final friend = NIMFriend(
        accountId: 'a1',
        alias: 'Alias',
        createTime: 0,
        userProfile: NIMUserInfo(
          accountId: 'a1',
          name: 'Name',
          avatar: 'avatar',
          birthday: '2000-01-01',
          mobile: '123',
          email: 'a@b.com',
          sign: 'hi',
        ),
      );

      final summary = FriendMapper.summary(friend);
      final profile = FriendMapper.profile(
        accountId: 'a1',
        user: friend.userProfile,
        friend: friend,
      );

      expect(summary.title, 'Alias');
      expect(summary.avatarUrl, 'avatar');
      expect(profile.title, 'Alias');
      expect(profile.birthday, '2000-01-01');
      expect(profile.mobile, '123');
      expect(profile.email, 'a@b.com');
      expect(profile.signature, 'hi');
      expect(profile.isFriend, isTrue);
    });

    test('falls back to account id when alias and name are empty', () {
      final summary = FriendMapper.summary(
        NIMFriend(accountId: 'a1', createTime: 0),
      );
      expect(summary.title, 'a1');
      expect(summary.avatarUrl, isNull);
    });
  });

  group('VerificationMapper', () {
    test('maps friend application status and unread', () {
      final item = VerificationMapper.friendApplication(
        NIMFriendAddApplication(
          applicantAccountId: 'a1',
          status:
              NIMFriendAddApplicationStatus.nimFriendAddApplicationStatusInit,
          read: false,
          serverId: 'server-1',
          postscript: 'hello',
          timestamp: 10,
        ),
      );

      expect(item.tab, VerificationTab.friend);
      expect(item.status, VerificationStatus.pending);
      expect(item.unread, isTrue);
      expect(item.postscript, 'hello');
    });

    test('maps team application status', () {
      final item = VerificationMapper.teamApplication(
        NIMTeamJoinActionInfo(
          actionType: NIMTeamJoinActionType.joinActionTypeApplication,
          teamId: 't1',
          teamType: NIMTeamType.typeNormal,
          actionStatus: NIMTeamJoinActionStatus.joinActionStatusAgreed,
          read: true,
          timestamp: 10,
        ),
        teamName: 'Team',
      );

      expect(item.tab, VerificationTab.team);
      expect(item.status, VerificationStatus.accepted);
      expect(item.unread, isFalse);
      expect(item.title, 'Team');
      expect(item.teamAction, TeamVerificationAction.application);
    });

    test('maps team invitation action type', () {
      final item = VerificationMapper.teamApplication(
        NIMTeamJoinActionInfo(
          actionType: NIMTeamJoinActionType.joinActionTypeInvitation,
          teamId: 't1',
          teamType: NIMTeamType.typeNormal,
          actionStatus: NIMTeamJoinActionStatus.joinActionStatusInit,
          read: false,
          timestamp: 20,
        ),
        teamName: 'Team',
      );

      expect(item.teamAction, TeamVerificationAction.invitation);
      expect(item.canRespond, isTrue);
    });

    test('does not allow responding to rejected team actions', () {
      final item = VerificationMapper.teamApplication(
        NIMTeamJoinActionInfo(
          actionType: NIMTeamJoinActionType.joinActionTypeRejectInvitation,
          teamId: 't1',
          teamType: NIMTeamType.typeNormal,
          actionStatus: NIMTeamJoinActionStatus.joinActionStatusRejected,
          timestamp: 20,
        ),
        teamName: 'Team',
      );

      expect(item.teamAction, TeamVerificationAction.rejectInvitation);
      expect(item.canRespond, isFalse);
    });
  });
}
