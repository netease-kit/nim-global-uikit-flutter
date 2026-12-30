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
  testWidgets('selects friends and enforces the maximum selection', (
    tester,
  ) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            FakeFriendRepository(
              friends: const [
                FriendSummary(accountId: 'a1', title: 'Alice', avatarUrl: null),
                FriendSummary(accountId: 'a2', title: 'Bob', avatarUrl: null),
              ],
            ),
          ),
          presenceRepositoryProvider
              .overrideWithValue(FakePresenceRepository()),
        ],
        child: wrapContactPage(
          const ContactSelectorPage(
            request: ContactSelectorRequest(
              mode: ContactSelectorMode.multiple,
              tabs: ContactSelectorTabs.friends,
              maxSelection: 1,
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.byKey(const ValueKey('selector-back')), findsOneWidget);
    final firstRow = tester.getRect(
      find.byKey(const ValueKey('selector-item-friend:a1')),
    );
    expect(firstRow.height, 64);

    await tester.tap(find.text('Alice'));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('selector-indicator-friend:a1')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );

    await tester.tap(find.text('Bob'));
    await tester.pumpAndSettle();

    expect(find.text('Selection limit reached'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('selector-indicator-friend:a1')),
        matching: find.byIcon(Icons.check),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byKey(const ValueKey('selector-indicator-friend:a2')),
        matching: find.byIcon(Icons.check),
      ),
      findsNothing,
    );
  });

  testWidgets('shows unblocked blacklist users', (tester) async {
    final repository = FakeBlacklistRepository([
      const BlockedUser(accountId: 'a1', title: 'Bob', avatarUrl: null),
    ]);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          blacklistRepositoryProvider.overrideWithValue(repository),
        ],
        child: wrapContactPage(const BlacklistPage()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(ListTile), findsNothing);
    expect(find.text('Blacklist'), findsOneWidget);
    expect(find.byKey(const ValueKey('blacklist-back')), findsOneWidget);
    expect(find.byKey(const ValueKey('blacklist-add')), findsOneWidget);
    final backRect =
        tester.getRect(find.byKey(const ValueKey('blacklist-back')));
    expect(backRect.height, 44);
    final rowRect =
        tester.getRect(find.byKey(const ValueKey('blacklist-item-a1')));
    expect(rowRect.height, 64);
    expect(
      find.byKey(const ValueKey('blacklist-unblock-a1')),
      findsOneWidget,
    );

    expect(find.text('Bob'), findsOneWidget);
    await tester.tap(find.text('Unblock'));
    await tester.pumpAndSettle();

    expect(repository.users, isEmpty);
    expect(find.text('No blocked users'), findsOneWidget);
  });
}
