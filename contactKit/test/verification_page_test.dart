// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('shows friend verification and accepts an application', (
    tester,
  ) async {
    final repository = FakeVerificationRepository(
      friendItems: const [
        VerificationItem(
          id: 'f1',
          tab: VerificationTab.friend,
          targetId: 'a1',
          title: 'Alice',
          avatarUrl: null,
          postscript: 'hello',
          status: VerificationStatus.pending,
          unread: true,
          timestamp: 1,
        ),
      ],
      unread: 1,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verificationRepositoryProvider.overrideWithValue(repository),
        ],
        child: wrapContactPage(const VerificationPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Notifications'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('notifications-back')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('notifications-clear')),
      findsOneWidget,
    );
    final titleCenter = tester.getCenter(find.text('Notifications'));
    final pageCenter = tester.getCenter(find.byType(Scaffold));
    expect((titleCenter.dx - pageCenter.dx).abs(), lessThan(1));
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('Accept'), findsOneWidget);

    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await tester.pumpAndSettle();

    expect(repository.accepted, contains('f1'));
  });

  testWidgets('shows team verification only when enabled', (tester) async {
    final repository = FakeVerificationRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verificationRepositoryProvider.overrideWithValue(repository),
          contactKitConfigProvider.overrideWithValue(
            const ContactKitConfig(groupJoinApprovalEnabled: false),
          ),
        ],
        child: wrapContactPage(const VerificationPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Friends'), findsOneWidget);
    expect(find.text('Groups'), findsNothing);
  });

  testWidgets('shows a group invitation in the Groups tab and accepts it', (
    tester,
  ) async {
    final repository = FakeVerificationRepository(
      teamItems: const [
        VerificationItem(
          id: 't1:1',
          tab: VerificationTab.team,
          targetId: 't1',
          title: 'Team One',
          avatarUrl: null,
          status: VerificationStatus.pending,
          unread: true,
          timestamp: 1,
          teamAction: TeamVerificationAction.invitation,
        ),
      ],
      unread: 1,
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verificationRepositoryProvider.overrideWithValue(repository),
        ],
        child: wrapContactPage(const VerificationPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();

    expect(find.text('Team One'), findsOneWidget);
    expect(find.text('Invited you to join the group'), findsOneWidget);
    await tester.tap(find.widgetWithText(FilledButton, 'Accept'));
    await tester.pumpAndSettle();

    expect(repository.accepted, contains('t1:1'));
  });

  testWidgets('refreshes the Groups tab when verification changes arrive', (
    tester,
  ) async {
    final repository = FakeVerificationRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          verificationRepositoryProvider.overrideWithValue(repository),
        ],
        child: wrapContactPage(const VerificationPage()),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Groups'));
    await tester.pumpAndSettle();
    expect(find.text('No verification messages'), findsOneWidget);

    repository.teamItems = const [
      VerificationItem(
        id: 't1:1',
        tab: VerificationTab.team,
        targetId: 't1',
        title: 'Team One',
        avatarUrl: null,
        status: VerificationStatus.pending,
        unread: true,
        timestamp: 1,
        teamAction: TeamVerificationAction.application,
      ),
    ];
    repository.emitChange();
    await tester.pumpAndSettle();

    expect(find.text('Team One'), findsOneWidget);
    expect(find.text('Requested to join the group'), findsOneWidget);
  });
}
