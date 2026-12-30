// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/src/message/team_member_repository.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nim_core_v2/nim_core.dart';

void main() {
  test('loadMembers hydrates profile name and avatar from the local cache',
      () async {
    final repository = NimChatTeamMemberRepository(
      teamService: _FakeTeamService([
        _member('a1'),
        _member('a2', teamNick: 'Group Bob'),
      ]),
      userService: _FakeUserService(
        local: [
          _user('a1', name: 'Aisha Patel', avatar: 'https://a.com/a.png'),
          _user('a2', name: 'Bob Johnson'),
        ],
      ),
    );

    final members = await repository.loadMembers('team-1');

    expect(members, hasLength(2));
    final aisha = members.firstWhere((member) => member.accountId == 'a1');
    expect(aisha.name, isEmpty);
    expect(aisha.accountName, 'Aisha Patel');
    expect(aisha.mentionName, 'Aisha Patel');
    expect(aisha.avatarLabel, 'Aisha Patel');
    expect(aisha.avatarUrl, 'https://a.com/a.png');

    final bob = members.firstWhere((member) => member.accountId == 'a2');
    expect(bob.name, 'Group Bob');
    expect(bob.mentionName, 'Group Bob');
    expect(bob.avatarLabel, 'Bob Johnson');
    expect(bob.avatarUrl, isNull);
  });

  test('loadMembers falls back to the cloud user list', () async {
    final repository = NimChatTeamMemberRepository(
      teamService: _FakeTeamService([_member('a1')]),
      userService: _FakeUserService(
        local: const [],
        cloud: [
          _user('a1', name: 'Cloud Aisha', avatar: 'https://a.com/c.png')
        ],
      ),
    );

    final members = await repository.loadMembers('team-1');

    expect(members.single.mentionName, 'Cloud Aisha');
    expect(members.single.avatarUrl, 'https://a.com/c.png');
  });

  test('loadMembers degrades to account ids when profiles fail', () async {
    final repository = NimChatTeamMemberRepository(
      teamService: _FakeTeamService([_member('a1')]),
      userService: _FakeUserService(fail: true),
    );

    final members = await repository.loadMembers('team-1');

    expect(members.single.mentionName, 'a1');
    expect(members.single.avatarLabel, 'a1');
    expect(members.single.avatarUrl, isNull);
  });
}

NIMTeamMember _member(String accountId, {String? teamNick}) {
  return NIMTeamMember(
    teamId: 'team-1',
    teamType: NIMTeamType.typeNormal,
    accountId: accountId,
    memberRole: NIMTeamMemberRole.memberRoleNormal,
    teamNick: teamNick,
    joinTime: 0,
    inTeam: true,
  );
}

NIMUserInfo _user(String accountId, {String? name, String? avatar}) {
  return NIMUserInfo(accountId: accountId, name: name, avatar: avatar);
}

class _FakeTeamService implements TeamService {
  _FakeTeamService(this.members);

  final List<NIMTeamMember> members;

  @override
  Future<NIMResult<NIMTeamMemberListResult>> getTeamMemberList(
    String teamId,
    NIMTeamType teamType,
    NIMTeamMemberQueryOption option,
  ) async {
    return NIMResult.success(
      data: NIMTeamMemberListResult(
        finished: true,
        memberList: List<NIMTeamMember>.of(members),
      ),
    );
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeUserService implements UserService {
  _FakeUserService({
    this.local = const <NIMUserInfo>[],
    this.cloud = const <NIMUserInfo>[],
    this.fail = false,
  });

  final List<NIMUserInfo> local;
  final List<NIMUserInfo> cloud;
  final bool fail;

  @override
  Future<NIMResult<List<NIMUserInfo>>> getUserList(
    List<String> userIdList,
  ) async {
    if (fail) {
      return NIMResult.failure(message: 'offline');
    }
    return NIMResult.success(data: List<NIMUserInfo>.of(local));
  }

  @override
  Future<NIMResult<List<NIMUserInfo>>> getUserListFromCloud(
    List<String> userIdList,
  ) async {
    if (fail) {
      return NIMResult.failure(message: 'offline');
    }
    return NIMResult.success(data: List<NIMUserInfo>.of(cloud));
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}
