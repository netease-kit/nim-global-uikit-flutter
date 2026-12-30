// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/src/mention_picker.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('picker rows follow the domestic name and avatar priority', () {
    const members = [
      ChatTeamMember(
        accountId: 'a1',
        name: 'Group Alice',
        accountName: 'Alice Account',
        avatarUrl: 'https://example.com/alice.png',
      ),
      ChatTeamMember(
        accountId: 'a2',
        name: '',
        accountName: 'Bob Account',
        avatarUrl: 'https://example.com/bob.png',
      ),
      ChatTeamMember(accountId: 'a3', name: ''),
      ChatTeamMember(
        accountId: 'a4',
        name: 'Carol Nick',
        accountName: 'Carol Account',
      ),
    ];
    const profiles = {
      'a1': FriendSummary(
        accountId: 'a1',
        title: 'Alias Alice',
        alias: 'Alias Alice',
        avatarUrl: null,
      ),
      'a2': FriendSummary(
        accountId: 'a2',
        title: 'Bob Account',
        avatarUrl: 'https://example.com/friend-bob.png',
      ),
    };

    final candidates = buildChatMentionCandidates(
      members: members,
      profiles: profiles,
      // The current account is hidden from the picker.
      currentAccountId: 'me',
    );

    expect(candidates, hasLength(4));

    final alice = candidates[0];
    // Friend remark wins for the row label; the inserted token keeps the
    // group nickname.
    expect(alice.displayName, 'Alias Alice');
    expect(alice.name, 'Group Alice');
    expect(alice.avatarLabel, 'Alice Account');
    expect(alice.avatarUrl, 'https://example.com/alice.png');

    final bob = candidates[1];
    expect(bob.displayName, 'Bob Account');
    expect(bob.name, 'Bob Account');
    expect(bob.avatarLabel, 'Bob Account');
    // The global profile avatar wins over the friend record.
    expect(bob.avatarUrl, 'https://example.com/bob.png');

    final carol = candidates[3];
    expect(carol.displayName, 'Carol Nick');
    expect(carol.name, 'Carol Nick');
    expect(carol.avatarLabel, 'Carol Account');
    expect(carol.avatarUrl, isNull);
  });

  test('a friend without a remark keeps the group nickname', () {
    final candidates = buildChatMentionCandidates(
      members: const [
        ChatTeamMember(
          accountId: 'a1',
          name: 'Team Nick',
          accountName: 'Global Name',
        ),
      ],
      profiles: const {
        'a1': FriendSummary(
          accountId: 'a1',
          title: 'Global Name',
          avatarUrl: null,
        ),
      },
    );

    expect(candidates.single.displayName, 'Team Nick');
    expect(candidates.single.name, 'Team Nick');
  });

  test('a member without nickname or profile name keeps the account id', () {
    final candidates = buildChatMentionCandidates(
      members: const [ChatTeamMember(accountId: 'a9', name: '')],
      profiles: const {},
    );

    expect(candidates.single.displayName, 'a9');
    expect(candidates.single.name, 'a9');
    expect(candidates.single.avatarLabel, 'a9');
  });
}
