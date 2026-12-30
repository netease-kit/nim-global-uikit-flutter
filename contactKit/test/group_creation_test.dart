// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:math';

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

import 'support/fakes.dart';

const _friends = <FriendSummary>[
  FriendSummary(accountId: 'a1', title: 'Alice', avatarUrl: null),
  FriendSummary(accountId: 'a2', title: 'Bob', avatarUrl: null),
  FriendSummary(accountId: 'a3', title: 'Carol', avatarUrl: null),
  FriendSummary(accountId: 'a4', title: 'Dave', avatarUrl: null),
];

Future<void> _pumpGroupCreation(
  WidgetTester tester, {
  required FakeGroupCreationService service,
  required List<String> resolvedAssets,
  GroupKind kind = GroupKind.advanced,
  ContactSelectionEntry? selfMember,
}) async {
  tester.view.physicalSize = const Size(1206, 2700);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);

  final router = GoRouter(
    initialLocation: '/create',
    routes: [
      GoRoute(
        path: '/create',
        builder: (context, state) => GroupCreationPage(
          kind: kind,
          maxMembers: 200,
        ),
      ),
      GoRoute(
        path: '/uikit/chat',
        name: UIKitRouteNames.chat,
        builder: (context, state) =>
            const Scaffold(body: Text('Chat destination')),
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        friendRepositoryProvider.overrideWithValue(
          FakeFriendRepository(friends: _friends),
        ),
        connectionStatusProvider.overrideWith((ref) => true),
        groupCreationServiceProvider.overrideWithValue(service),
        groupAvatarAssetResolverProvider.overrideWithValue((assetPath) async {
          resolvedAssets.add(assetPath);
          return '/tmp/${assetPath.split('/').last}';
        }),
        if (selfMember != null)
          currentUserSelectionProvider.overrideWith(
            (ref) async => selfMember,
          ),
      ],
      child: MaterialApp.router(
        locale: const Locale('en'),
        localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
          ContactKitLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: ContactKitLocalizations.supportedLocales,
        routerConfig: router,
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _selectFriends(
    WidgetTester tester, List<String> accountIds) async {
  for (final accountId in accountIds) {
    final row = find.byKey(ValueKey('group-member-friend:$accountId'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();
  }
}

Future<void> _openInfoStep(WidgetTester tester, List<String> accountIds) async {
  await _selectFriends(tester, accountIds);
  await tester.tap(find.byKey(const ValueKey('group-selector-create')));
  await tester.pumpAndSettle();
  expect(find.byKey(const ValueKey('group-creation-info')), findsOneWidget);
}

Widget _wrapInfoPageWithTextScale(Widget child, {double scale = 1.3}) {
  return MaterialApp(
    locale: const Locale('en'),
    localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
      ContactKitLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    supportedLocales: ContactKitLocalizations.supportedLocales,
    home: Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(
          textScaler: TextScaler.linear(scale),
        ),
        child: child,
      ),
    ),
  );
}

void main() {
  test('fallback group name concatenates at most three member names', () {
    expect(
      defaultGroupNameFor(
        [' Alice ', 'Bob', '', 'Carol', 'Dave'],
        separator: ', ',
        fallback: 'Group',
      ),
      'Alice, Bob, Carol',
    );
    expect(
      defaultGroupNameFor(
        ['', '   '],
        separator: ', ',
        fallback: 'Group',
      ),
      'Group',
    );
  });

  test('random default avatar is one of the bundled presets', () {
    final random = Random(7);
    for (var index = 0; index < 30; index++) {
      expect(
        groupAvatarPresets,
        contains(randomGroupAvatarPreset(random)),
      );
    }
    expect(groupAvatarPresets, hasLength(8));
  });

  testWidgets(
      'selects members, then creates with fallback name and random avatar', (
    tester,
  ) async {
    final service = FakeGroupCreationService();
    final resolvedAssets = <String>[];
    await _pumpGroupCreation(
      tester,
      service: service,
      resolvedAssets: resolvedAssets,
    );

    expect(find.text('Select Members'), findsOneWidget);
    final createButton = tester.widget<FilledButton>(
      find.byKey(const ValueKey('group-selector-create')),
    );
    expect(createButton.onPressed, isNull);

    await _selectFriends(tester, ['a1', 'a2', 'a3', 'a4']);
    expect(find.text('Selected Member 4'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('group-selected-friend:a1')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('group-selector-create')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('group-creation-info')), findsOneWidget);
    expect(find.text('Create Group Chat'), findsOneWidget);
    expect(find.text('Group Name'), findsOneWidget);
    expect(find.text('Group Name (Optional)'), findsOneWidget);
    expect(find.text('Members'), findsOneWidget);
    expect(find.byKey(const ValueKey('group-member-item-a4')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('group-creation-done')));
    await tester.pumpAndSettle();

    expect(service.calls, 1);
    expect(service.kind, GroupKind.advanced);
    expect(service.memberIds, ['a1', 'a2', 'a3', 'a4']);
    expect(service.name, 'Alice, Bob, Carol');
    expect(resolvedAssets, hasLength(1));
    expect(groupAvatarPresets, contains(resolvedAssets.single));
    expect(service.avatarFilePath,
        contains(resolvedAssets.single.split('/').last));
    expect(find.text('Chat destination'), findsOneWidget);
  });

  testWidgets('uses the typed name and the chosen default avatar', (
    tester,
  ) async {
    final service = FakeGroupCreationService();
    final resolvedAssets = <String>[];
    await _pumpGroupCreation(
      tester,
      service: service,
      resolvedAssets: resolvedAssets,
      kind: GroupKind.discussion,
    );

    await _openInfoStep(tester, ['a1', 'a2']);
    await tester.enterText(
      find.byKey(const ValueKey('group-creation-name')),
      'My Team',
    );
    await tester.pump();

    await tester.tap(find.byKey(const ValueKey('group-creation-avatar')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('groupAvatarPicker')), findsOneWidget);
    expect(find.text('Default Avatar'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);

    await tester.tap(find.byKey(const ValueKey('groupAvatarPreset-3')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('groupAvatarDone')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('group-creation-info')), findsOneWidget);

    // Cancelling the picker keeps the previously chosen avatar.
    await tester.tap(find.byKey(const ValueKey('group-creation-avatar')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('groupAvatarCancel')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('group-creation-info')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('group-creation-done')));
    await tester.pumpAndSettle();

    expect(service.calls, 1);
    expect(service.kind, GroupKind.discussion);
    expect(service.memberIds, ['a1', 'a2']);
    expect(service.name, 'My Team');
    expect(resolvedAssets, [groupAvatarPresets[3]]);
    expect(find.text('Chat destination'), findsOneWidget);
  });

  testWidgets('going back from the info step keeps the selection', (
    tester,
  ) async {
    final service = FakeGroupCreationService();
    final resolvedAssets = <String>[];
    await _pumpGroupCreation(
      tester,
      service: service,
      resolvedAssets: resolvedAssets,
    );
    await _openInfoStep(tester, ['a1', 'a2']);

    await tester.tap(find.byKey(const ValueKey('group-creation-back')));
    await tester.pumpAndSettle();

    expect(find.byKey(const ValueKey('group-creation-info')), findsNothing);
    expect(find.text('Selected Member 2'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('group-selected-friend:a1')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('group-selector-create')));
    await tester.pumpAndSettle();
    expect(find.byKey(const ValueKey('group-creation-info')), findsOneWidget);
    expect(service.calls, 0);
  });

  testWidgets('the selected member sheet can remove a member', (tester) async {
    final service = FakeGroupCreationService();
    final resolvedAssets = <String>[];
    await _pumpGroupCreation(
      tester,
      service: service,
      resolvedAssets: resolvedAssets,
    );
    await _selectFriends(tester, ['a1', 'a2']);

    await tester.tap(find.byKey(const ValueKey('group-selected-chevron')));
    await tester.pumpAndSettle();
    expect(find.text('Selected 2'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('group-selected-list-item-friend:a1')),
      findsOneWidget,
    );

    await tester.tap(
      find.byKey(const ValueKey('group-selected-list-remove-friend:a1')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Selected 1'), findsOneWidget);

    await tester.tap(
      find.byKey(const ValueKey('group-selected-list-done')),
    );
    await tester.pumpAndSettle();
    expect(find.text('Selected Member 1'), findsOneWidget);
    expect(
      find.byKey(const ValueKey('group-selected-friend:a1')),
      findsNothing,
    );
    expect(
      find.byKey(const ValueKey('group-selected-friend:a2')),
      findsOneWidget,
    );
  });

  testWidgets('the member grid grows with larger text scale without overflow', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      _wrapInfoPageWithTextScale(
        GroupCreationInfoPage(
          members: const [
            ContactSelectionEntry(accountId: 'a1', title: 'Alice'),
            ContactSelectionEntry(accountId: 'a2', title: 'Bob'),
            ContactSelectionEntry(accountId: 'a3', title: 'Carol'),
            ContactSelectionEntry(accountId: 'a4', title: 'Dave'),
            ContactSelectionEntry(accountId: 'a5', title: 'Ella'),
            ContactSelectionEntry(accountId: 'a6', title: 'Frank'),
          ],
          nameController: controller,
          avatar: null,
          onBack: () {},
          onPickAvatar: () {},
          onDone: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.byKey(const ValueKey('group-member-item-a1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('group-member-item-a6')),
      findsOneWidget,
    );
  });

  testWidgets('group info controls match the Figma sizes and spacing', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402 * 3, 874 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    await tester.pumpWidget(
      wrapContactPage(
        GroupCreationInfoPage(
          members: const [
            ContactSelectionEntry(accountId: 'a1', title: 'Alice'),
            ContactSelectionEntry(accountId: 'a2', title: 'Bob'),
          ],
          nameController: controller,
          avatar: null,
          onBack: () {},
          onPickAvatar: () {},
          onDone: () async {},
        ),
      ),
    );
    await tester.pumpAndSettle();

    final avatarRect = tester.getRect(
      find.byKey(const ValueKey('group-creation-avatar')),
    );
    final fieldRect = tester.getRect(
      find.byKey(const ValueKey('group-creation-name')),
    );
    expect(avatarRect.size, const Size(40, 40));
    expect(fieldRect.size, const Size(338, 40));
    expect(avatarRect.left, 8);
    expect(fieldRect.left - avatarRect.right, 8);
    expect(402 - fieldRect.right, 8);

    final cameraIcon = find.descendant(
      of: find.byKey(const ValueKey('group-creation-avatar')),
      matching: find.byType(SvgPicture),
    );
    expect(tester.getSize(cameraIcon), const Size(24, 24));
  });

  testWidgets(
      'group info shows the current user as a member without inviting them', (
    tester,
  ) async {
    final service = FakeGroupCreationService();
    final resolvedAssets = <String>[];
    await _pumpGroupCreation(
      tester,
      service: service,
      resolvedAssets: resolvedAssets,
      selfMember: const ContactSelectionEntry(
        accountId: 'me',
        title: 'Me',
        avatarUrl: null,
      ),
    );
    await _openInfoStep(tester, ['a1', 'a2']);

    expect(
      find.byKey(const ValueKey('group-member-item-me')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('group-member-item-a1')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('group-member-item-a2')),
      findsOneWidget,
    );
    expect(find.text('3'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('group-creation-done')));
    await tester.pumpAndSettle();

    // The creator is added by NIM automatically; only other members are
    // passed as invitees.
    expect(service.memberIds, ['a1', 'a2']);
    expect(service.name, 'Alice, Bob');
    expect(find.text('Chat destination'), findsOneWidget);
  });

  testWidgets('stays on the info step when group creation fails', (
    tester,
  ) async {
    final service = FakeGroupCreationService(
      error: const ContactException(500, 'create failed'),
    );
    final resolvedAssets = <String>[];
    await _pumpGroupCreation(
      tester,
      service: service,
      resolvedAssets: resolvedAssets,
    );
    await _openInfoStep(tester, ['a1']);

    await tester.tap(find.byKey(const ValueKey('group-creation-done')));
    await tester.pumpAndSettle();

    expect(service.calls, 1);
    expect(find.byKey(const ValueKey('group-creation-info')), findsOneWidget);
    expect(find.text('Operation failed'), findsOneWidget);
    expect(find.text('Chat destination'), findsNothing);
  });

  testWidgets('the avatar picker only offers default, shoot and album choices',
      (
    tester,
  ) async {
    await tester.pumpWidget(
      wrapContactPage(const GroupAvatarPickerPage()),
    );
    await tester.pumpAndSettle();

    expect(find.text('Avatar'), findsOneWidget);
    expect(find.text('Default Avatar'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    for (var index = 0; index < groupAvatarPresets.length; index++) {
      expect(find.byKey(ValueKey('groupAvatarPreset-$index')), findsOneWidget);
    }

    await tester.tap(find.byKey(const ValueKey('groupAvatarCameraMenu')));
    await tester.pumpAndSettle();
    expect(find.text('Shoot'), findsOneWidget);
    expect(find.text('Album'), findsOneWidget);
  });
}
