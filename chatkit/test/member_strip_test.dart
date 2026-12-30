// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/src/avatar.dart';
import 'package:chatkit/src/group_settings/widgets/member_strip.dart';
import 'package:chatkit/src/settings/invite_button.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

Future<void> _pumpStrip(
  WidgetTester tester,
  List<TeamMemberBrief> members,
) async {
  await tester.pumpWidget(
    MaterialApp(
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 354,
            child: MemberStrip(
              members: members,
              addLabel: 'Add',
              onAdd: () {},
            ),
          ),
        ),
      ),
    ),
  );
}

void main() {
  testWidgets('a short roster keeps members in the second Figma slot', (
    tester,
  ) async {
    await _pumpStrip(tester, const <TeamMemberBrief>[
      TeamMemberBrief(accountId: 'a1', name: 'Alice'),
    ]);

    final addRect = tester.getRect(find.byType(InviteButton));
    final avatarRect = tester.getRect(find.byType(ChatAvatar));
    expect(addRect.left, 6);
    expect(avatarRect.left, closeTo(80.5, 0.5));
    expect(avatarRect.right, lessThan(150));
  });

  testWidgets('five slots hold the add entry and four members', (tester) async {
    await _pumpStrip(tester, const <TeamMemberBrief>[
      TeamMemberBrief(accountId: 'a1', name: 'Alice'),
      TeamMemberBrief(accountId: 'a2', name: 'Bob'),
      TeamMemberBrief(accountId: 'a3', name: 'Carol'),
      TeamMemberBrief(accountId: 'a4', name: 'Dave'),
      TeamMemberBrief(accountId: 'a5', name: 'Ella'),
    ]);

    expect(find.byType(ChatAvatar), findsNWidgets(4));
    expect(find.text('Ella'), findsNothing);
    final avatarRect = tester.getRect(find.byType(ChatAvatar).first);
    expect(avatarRect.left, closeTo(80.5, 0.5));
    final lastRect = tester.getRect(find.byType(ChatAvatar).last);
    expect(lastRect.right, closeTo(348, 0.5));
  });
}
