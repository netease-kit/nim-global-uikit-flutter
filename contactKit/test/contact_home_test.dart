// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

void main() {
  testWidgets('renders contacts home entries, groups and unread badge', (
    tester,
  ) async {
    final presence = FakePresenceRepository(online: const {'a1'});
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(_FakeFriendRepository()),
          verificationRepositoryProvider.overrideWithValue(
            _FakeVerificationRepository(),
          ),
          presenceRepositoryProvider.overrideWithValue(presence),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            ContactKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ContactKitLocalizations.supportedLocales,
          home: ContactHomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Contacts'), findsOneWidget);
    expect(find.text('New Contacts'), findsOneWidget);
    expect(find.text('Blacklist'), findsOneWidget);
    expect(find.text('Group'), findsOneWidget);
    expect(find.text('Notification'), findsOneWidget);
    expect(find.text('A'), findsWidgets);
    // The letter index only contains letters that exist in the list.
    expect(find.text('B'), findsNothing);
    expect(find.text('#'), findsNothing);
    expect(find.text('Alice'), findsOneWidget);
    expect(find.text('99+'), findsOneWidget);
    // Entries follow the Figma order: New Contacts / Group / Notification /
    // Blacklist.
    final newContactsY = tester.getCenter(find.text('New Contacts')).dy;
    final groupY = tester.getCenter(find.text('Group')).dy;
    final notificationY = tester.getCenter(find.text('Notification')).dy;
    final blacklistY = tester.getCenter(find.text('Blacklist')).dy;
    expect(newContactsY, lessThan(groupY));
    expect(groupY, lessThan(notificationY));
    expect(notificationY, lessThan(blacklistY));
    // Each friend row renders the live presence dot.
    final avatars =
        tester.widgetList<ContactAvatar>(find.byType(ContactAvatar));
    expect(avatars, isNotEmpty);
    expect(avatars.every((avatar) => avatar.showOnline), isTrue);
    expect(avatars.every((avatar) => avatar.online), isTrue);
  });

  testWidgets('top entries scroll with friends and follow presence updates', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final presence = FakePresenceRepository();
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          friendRepositoryProvider.overrideWithValue(
            _FakeFriendRepository(
              friends: const [
                FriendSummary(
                  accountId: 'a1',
                  title: 'Alice',
                  avatarUrl: null,
                ),
                FriendSummary(
                  accountId: 'b1',
                  title: 'Bob',
                  avatarUrl: null,
                ),
                FriendSummary(
                  accountId: 'c1',
                  title: 'Carol',
                  avatarUrl: null,
                ),
                FriendSummary(
                  accountId: 'd1',
                  title: 'David',
                  avatarUrl: null,
                ),
                FriendSummary(
                  accountId: 'e1',
                  title: 'Emma',
                  avatarUrl: null,
                ),
                FriendSummary(
                  accountId: 'f1',
                  title: 'Frank',
                  avatarUrl: null,
                ),
              ],
            ),
          ),
          verificationRepositoryProvider.overrideWithValue(
            _FakeVerificationRepository(),
          ),
          presenceRepositoryProvider.overrideWithValue(presence),
        ],
        child: const MaterialApp(
          locale: Locale('en'),
          localizationsDelegates: <LocalizationsDelegate<dynamic>>[
            ContactKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ContactKitLocalizations.supportedLocales,
          home: ContactHomePage(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    ContactAvatar avatar() =>
        tester.widget<ContactAvatar>(find.byType(ContactAvatar).first);
    expect(avatar().showOnline, isTrue);
    expect(avatar().online, isFalse);

    presence.emit(const {'a1': true});
    await tester.pumpAndSettle();
    expect(avatar().online, isTrue);

    expect(
      find.ancestor(
        of: find.text('New Contacts'),
        matching: find.byType(CustomScrollView),
      ),
      findsOneWidget,
    );
    final before = tester.getTopLeft(find.text('New Contacts')).dy;
    await tester.drag(find.byType(CustomScrollView), const Offset(0, -40));
    await tester.pumpAndSettle();
    final after = tester.getTopLeft(find.text('New Contacts')).dy;
    expect(after, lessThan(before));
  });

  testWidgets(
    'updates the notification unread badge when verification changes arrive',
    (tester) async {
      final verification = FakeVerificationRepository();
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            friendRepositoryProvider.overrideWithValue(
              FakeFriendRepository(),
            ),
            verificationRepositoryProvider.overrideWithValue(verification),
            presenceRepositoryProvider.overrideWithValue(
              FakePresenceRepository(),
            ),
          ],
          child: const MaterialApp(
            locale: Locale('en'),
            localizationsDelegates: <LocalizationsDelegate<dynamic>>[
              ContactKitLocalizations.delegate,
              GlobalMaterialLocalizations.delegate,
              GlobalWidgetsLocalizations.delegate,
              GlobalCupertinoLocalizations.delegate,
            ],
            supportedLocales: ContactKitLocalizations.supportedLocales,
            home: ContactHomePage(),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('3'), findsNothing);

      verification.unread = 3;
      verification.emitChange();
      await tester.pumpAndSettle();

      expect(find.text('3'), findsOneWidget);
    },
  );
}

class _FakeFriendRepository implements FriendRepository {
  _FakeFriendRepository({
    this.friends = const [
      FriendSummary(
        accountId: 'a1',
        title: 'Alice',
        avatarUrl: null,
        online: true,
      ),
    ],
  });

  final List<FriendSummary> friends;

  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<List<FriendSummary>> loadFriends() async => friends;

  @override
  Future<FriendProfile> loadProfile(String accountId) {
    throw UnimplementedError();
  }

  @override
  Future<void> updateAlias(String accountId, String alias) async {}
  @override
  Future<void> setBlocked(String accountId, bool blocked) async {}

  @override
  Future<void> deleteFriend(String accountId) async {}

  @override
  Future<void> addFriend(String accountId, {String? postscript}) async {}
}

class _FakeVerificationRepository implements VerificationRepository {
  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Future<VerificationPageResult> loadFriendApplications({
    required int offset,
    required int limit,
  }) async {
    return const VerificationPageResult(items: [], offset: 0, finished: true);
  }

  @override
  Future<VerificationPageResult> loadTeamApplications({
    required int offset,
    required int limit,
  }) async {
    return const VerificationPageResult(items: [], offset: 0, finished: true);
  }

  @override
  Future<int> loadUnreadCount() async => 135;

  @override
  Future<void> acceptFriendApplication(
    String applicationId, {
    required String greeting,
  }) async {}

  @override
  Future<void> rejectFriendApplication(String applicationId) async {}

  @override
  Future<void> acceptTeamApplication(String applicationId) async {}

  @override
  Future<void> rejectTeamApplication(String applicationId) async {}

  @override
  Future<void> clearFriendApplications() async {}

  @override
  Future<void> clearTeamApplications() async {}

  @override
  Future<void> markFriendApplicationsRead() async {}

  @override
  Future<void> markTeamApplicationsRead() async {}
}
