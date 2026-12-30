// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/src/message/team_member_repository.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('mention name prefers group nickname, then account name', () {
    expect(
      const ChatTeamMember(
        accountId: 'a1',
        name: 'Group Alice',
        accountName: 'Alice',
      ).mentionName,
      'Group Alice',
    );
    expect(
      const ChatTeamMember(accountId: 'a1', name: '', accountName: 'Alice')
          .mentionName,
      'Alice',
    );
    expect(
      const ChatTeamMember(accountId: 'a1', name: '').mentionName,
      'a1',
    );
    expect(
      const ChatTeamMember(accountId: 'a1', name: '   ', accountName: 'Alice')
          .mentionName,
      'Alice',
    );
    // NIM sometimes echoes the account id as the group nickname; fall through
    // to the profile name instead of showing the id.
    expect(
      const ChatTeamMember(accountId: 'a1', name: 'a1', accountName: 'Alice')
          .mentionName,
      'Alice',
    );
  });

  test('avatar label uses the account name, never the nickname', () {
    expect(
      const ChatTeamMember(
        accountId: 'a1',
        name: 'Group Alice',
        accountName: 'Alice',
      ).avatarLabel,
      'Alice',
    );
    expect(
      const ChatTeamMember(accountId: 'a1', name: 'Group Alice').avatarLabel,
      'a1',
    );
  });
}
