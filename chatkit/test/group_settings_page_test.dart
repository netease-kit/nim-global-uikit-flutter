// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:chatkit/src/avatar.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _longIntro =
    'I have a deep passion for coffee, photography, and exceptional design. '
    'I love capturing unique moments through my camera lens and creating '
    'visuals that not only tell a story but also inspire others. Whether it '
    "is the rich aroma of freshly brewed coffee or the perfect composition "
    'in a photograph, I find joy in the details that make everyday '
    'experiences special. My creative journey is fueled by a desire to blend '
    'art and emotion, crafting images and designs that resonate on a personal '
    'level. Through my work, I aim to evoke feelings, spark imagination, and '
    'connect with people who appreciate the beauty in simplicity and '
    'creativity. Every cup of coffee and every snapshot is an opportunity to '
    'explore new perspectives and share a piece of my world with others.';

TeamSettings _settings({
  required TeamRole role,
  TeamKind kind = TeamKind.advanced,
  int memberCount = 24,
  String? intro,
}) {
  return TeamSettings(
    teamId: 'team-1',
    name: 'Skyward Navigator',
    kind: kind,
    myRole: role,
    memberCount: memberCount,
    inviteScope: TeamInviteScope.everyone,
    updateInfoScope: TeamUpdateScope.admins,
    requireInviteeConsent: true,
    muteAllMembers: false,
    intro: intro ?? 'Coffee, photography and exceptional design.',
  );
}

TeamSettings _copySettings(
  TeamSettings settings, {
  bool? muteAllMembers,
  String? myNickname,
  TeamInviteScope? inviteScope,
  TeamUpdateScope? updateInfoScope,
}) {
  return TeamSettings(
    teamId: settings.teamId,
    name: settings.name,
    kind: settings.kind,
    myRole: settings.myRole,
    memberCount: settings.memberCount,
    inviteScope: inviteScope ?? settings.inviteScope,
    updateInfoScope: updateInfoScope ?? settings.updateInfoScope,
    requireInviteeConsent: settings.requireInviteeConsent,
    muteAllMembers: muteAllMembers ?? settings.muteAllMembers,
    avatarUrl: settings.avatarUrl,
    intro: settings.intro,
    myNickname: myNickname ?? settings.myNickname,
    mark: settings.mark,
  );
}

/// Captures the two My Setting writes and keeps the settings value in sync so
/// provider refreshes can observe the new state.
class _FakeTeamSettingsRepository implements TeamSettingsRepository {
  _FakeTeamSettingsRepository(this.settings);

  TeamSettings settings;
  final List<bool> muteCalls = <bool>[];
  final List<String> nicknameCalls = <String>[];
  final List<TeamInviteScope> inviteScopeCalls = <TeamInviteScope>[];
  final List<TeamUpdateScope> updateInfoScopeCalls = <TeamUpdateScope>[];
  final List<List<String>> inviteCalls = <List<String>>[];

  @override
  Future<TeamSettings> loadSettings(String teamId) async => settings;

  @override
  Stream<TeamSettingsEvent> watchEvents(String teamId) =>
      const Stream<TeamSettingsEvent>.empty();

  @override
  Future<void> setMuteAll(String teamId, bool mute) async {
    muteCalls.add(mute);
    settings = _copySettings(settings, muteAllMembers: mute);
  }

  @override
  Future<void> updateMyNickname(String teamId, String nickname) async {
    final value = clampTeamText(nickname, teamNicknameMaxLength);
    nicknameCalls.add(value);
    settings = _copySettings(settings, myNickname: value);
  }

  @override
  Future<void> setInviteScope(
    String teamId,
    TeamInviteScope scope,
  ) async {
    inviteScopeCalls.add(scope);
    settings = _copySettings(settings, inviteScope: scope);
  }

  @override
  Future<void> setUpdateInfoScope(
    String teamId,
    TeamUpdateScope scope,
  ) async {
    updateInfoScopeCalls.add(scope);
    settings = _copySettings(settings, updateInfoScope: scope);
  }

  @override
  Future<void> inviteMembers(String teamId, List<String> accountIds) async {
    inviteCalls.add(List<String>.of(accountIds));
  }

  @override
  Future<List<TeamMemberBrief>> loadTopMembers(
    String teamId, {
    int limit = 4,
  }) async {
    return const <TeamMemberBrief>[];
  }

  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pumpPage(
  WidgetTester tester,
  TeamSettings settings, {
  List<TeamMember> members = const <TeamMember>[],
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        teamSettingsProvider.overrideWith((ref, teamId) async => settings),
        teamMemberSnapshotProvider.overrideWith(
          (ref, teamId) async => TeamMemberSnapshot(
            teamId: teamId,
            members: members,
            profileComplete: true,
            generatedAt: DateTime(2026),
          ),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          ChatKitLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: GroupSettingsPage(conversationId: 'team|1|team-1'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 120));
}

Future<void> _pumpWithRepository(
  WidgetTester tester,
  _FakeTeamSettingsRepository repository, {
  Widget? home,
}) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        teamSettingsProvider.overrideWith(
          (ref, teamId) async => repository.settings,
        ),
        teamSettingsRepositoryProvider.overrideWithValue(repository),
        teamMemberSnapshotProvider.overrideWith(
          (ref, teamId) async => TeamMemberSnapshot(
            teamId: teamId,
            members: const <TeamMember>[],
            profileComplete: true,
            generatedAt: DateTime(2026),
          ),
        ),
      ],
      child: MaterialApp(
        locale: const Locale('en'),
        localizationsDelegates: const [
          ChatKitLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [Locale('en')],
        home: home ?? GroupSettingsPage(conversationId: 'team|1|team-1'),
      ),
    ),
  );
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 120));
}

void main() {
  testWidgets('owner sees the group mute row and the disband action', (
    tester,
  ) async {
    await _pumpPage(tester, _settings(role: TeamRole.owner));

    expect(find.text('Skyward Navigator'), findsOneWidget);
    expect(find.text('Group mute'), findsOneWidget);
    expect(find.text('Disband Group'), findsOneWidget);
    expect(find.text('My nickname in the group'), findsOneWidget);
  });

  testWidgets('the owner sees the administrator entry', (tester) async {
    await _pumpPage(tester, _settings(role: TeamRole.owner));
    final ownerRow = tester.widget<SettingsRow>(
      find.byKey(const ValueKey('group-settings-administrator')),
    );
    expect(ownerRow.title, 'Administrator');
    expect(ownerRow.onTap, isNotNull);
  });

  testWidgets('the admin does not see the administrator entry', (tester) async {
    await _pumpPage(tester, _settings(role: TeamRole.admin));
    expect(
      find.byKey(const ValueKey('group-settings-administrator')),
      findsNothing,
    );
  });

  testWidgets('the member does not see the administrator entry', (
    tester,
  ) async {
    await _pumpPage(tester, _settings(role: TeamRole.member));
    expect(
      find.byKey(const ValueKey('group-settings-administrator')),
      findsNothing,
    );
  });

  testWidgets('discussion groups hide the administrator entry', (tester) async {
    await _pumpPage(
      tester,
      _settings(role: TeamRole.owner, kind: TeamKind.discussion),
    );
    expect(
      find.byKey(const ValueKey('group-settings-administrator')),
      findsNothing,
    );
  });

  testWidgets('members card uses the full member snapshot', (tester) async {
    await _pumpPage(
      tester,
      _settings(role: TeamRole.owner, memberCount: 1),
      members: const [
        TeamMember(
          teamId: 'team-1',
          accountId: 'me',
          role: TeamMemberRole.owner,
          teamNick: '',
          title: 'Emma Carter',
          joinTime: 0,
        ),
        TeamMember(
          teamId: 'team-1',
          accountId: 'a1',
          role: TeamMemberRole.member,
          teamNick: '',
          title: 'Aisha Patel',
          joinTime: 1,
        ),
        TeamMember(
          teamId: 'team-1',
          accountId: 'a2',
          role: TeamMemberRole.member,
          teamNick: '',
          title: 'Aaron Nelson',
          joinTime: 2,
        ),
      ],
    );

    expect(find.text('3 Members'), findsOneWidget);
    expect(find.text('Emma Carter'), findsOneWidget);
    expect(find.text('Aisha Patel'), findsOneWidget);
    expect(find.text('Aaron Nelson'), findsOneWidget);
  });

  testWidgets('member hides owner-only rows and sees the leave action', (
    tester,
  ) async {
    await _pumpPage(tester, _settings(role: TeamRole.member));

    expect(find.text('Group mute'), findsNothing);
    expect(find.text('Leave Group'), findsOneWidget);
    expect(find.text('My nickname in the group'), findsOneWidget);
  });

  testWidgets('discussion groups hide the nickname row', (tester) async {
    await _pumpPage(
      tester,
      _settings(role: TeamRole.member, kind: TeamKind.discussion),
    );

    expect(find.text('My nickname in the group'), findsNothing);
    expect(find.text('Leave Discussion Group'), findsOneWidget);
  });

  testWidgets('renders the full page at 375 width without overflow', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(375, 812);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpPage(tester, _settings(role: TeamRole.owner));

    expect(find.text("Require invitee's consent?"), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a discussion group owner still disbands the group', (
    tester,
  ) async {
    await _pumpPage(
      tester,
      _settings(role: TeamRole.owner, kind: TeamKind.discussion),
    );

    expect(find.text('Disband Group'), findsOneWidget);
  });

  testWidgets('discussion groups hide the My Setting card and group mute', (
    tester,
  ) async {
    await _pumpPage(
      tester,
      _settings(role: TeamRole.owner, kind: TeamKind.discussion),
    );

    expect(find.text('My Setting'), findsNothing);
    expect(find.text('My nickname in the group'), findsNothing);
    expect(find.text('Group mute'), findsNothing);
  });

  testWidgets('the member cap disables the add entry', (tester) async {
    await _pumpPage(
      tester,
      _settings(role: TeamRole.owner, memberCount: teamMemberLimit),
    );

    expect(find.text('200 Members'), findsOneWidget);
    final addButton = tester.widget<InviteButton>(find.byType(InviteButton));
    expect(addButton.enabled, isFalse);
  });

  testWidgets('the Members Add opens the contact selector and invites', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _FakeTeamSettingsRepository(
      _settings(role: TeamRole.member),
    );
    Map<String, String>? selectorQuery;
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const GroupSettingsPage(
            conversationId: 'team|1|team-1',
          ),
        ),
        GoRoute(
          name: UIKitRouteNames.contactSelector,
          path: UIKitRoutePaths.contactSelector,
          builder: (context, state) {
            selectorQuery = state.uri.queryParameters;
            return Scaffold(
              body: TextButton(
                key: const ValueKey('group-invite-confirm'),
                onPressed: () => context.pop<ContactSelectionResult>(
                  const ContactSelectionResult(accountIds: ['user-2']),
                ),
                child: const Text('INVITE'),
              ),
            );
          },
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          teamSettingsProvider.overrideWith(
            (ref, teamId) async => repository.settings,
          ),
          teamSettingsRepositoryProvider.overrideWithValue(repository),
          teamMemberSnapshotProvider.overrideWith(
            (ref, teamId) async => TeamMemberSnapshot(
              teamId: teamId,
              members: [
                TeamMember(
                  teamId: teamId,
                  accountId: 'user-0',
                  role: TeamMemberRole.member,
                  teamNick: 'Emma',
                  title: 'Emma',
                ),
              ],
              profileComplete: true,
              generatedAt: DateTime(2026),
            ),
          ),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: const [
            ChatKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    final addButton = find.byType(InviteButton);
    await tester.ensureVisible(addButton);
    await tester.pumpAndSettle();
    await tester.tap(addButton);
    await tester.pumpAndSettle();

    expect(selectorQuery, isNotNull);
    expect(
      selectorQuery![UIKitRouteParams.mode],
      ContactSelectorMode.multiple.name,
    );
    expect(
      selectorQuery![UIKitRouteParams.tabs],
      ContactSelectorTabs.friends.name,
    );
    expect(
      selectorQuery![UIKitRouteParams.presentation],
      ContactSelectorPresentation.groupMemberAdd.name,
    );
    expect(
      selectorQuery![UIKitRouteParams.maxSelection],
      '${teamMemberLimit - 24}',
    );
    expect(
      selectorQuery![UIKitRouteParams.excluded]!.split(','),
      contains('user-0'),
    );

    await tester.tap(find.byKey(const ValueKey('group-invite-confirm')));
    await tester.pumpAndSettle();

    expect(repository.inviteCalls, [
      ['user-2'],
    ]);
  });

  testWidgets('matches the Figma header, card and row metrics', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpPage(tester, _settings(role: TeamRole.owner));

    final avatar = tester.widget<ChatAvatar>(find.byType(ChatAvatar).first);
    expect(avatar.size, 80);
    final name = tester.widget<Text>(find.text('Skyward Navigator'));
    expect(name.style?.fontSize, 24);
    expect(find.textContaining('GroupID'), findsNothing);

    final membersTitle = tester.widget<Text>(find.text('Members'));
    expect(membersTitle.style?.fontSize, 17);
    expect(membersTitle.style?.fontWeight, FontWeight.w600);

    final markRow = tester.widget<SettingsRow>(
      find.widgetWithText(SettingsRow, 'Mark'),
    );
    expect(markRow.height, 56);
    expect(markRow.padding, EdgeInsets.zero);
    expect(markRow.titleStyle?.fontSize, 15);
    expect(markRow.titleStyle?.color, ChatTheme.incomingText);

    final addButton = tester.widget<InviteButton>(find.byType(InviteButton));
    expect(addButton.size, 44);
    expect(addButton.filled, isTrue);
  });

  testWidgets('the group name is not clickable and opens no profile page', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpPage(tester, _settings(role: TeamRole.owner));
    await tester.tap(find.text('Skyward Navigator'));
    await tester.pumpAndSettle();

    expect(find.byType(GroupSettingsPage), findsOneWidget);
    expect(find.byType(EditGroupAvatarPage), findsNothing);
    expect(find.textContaining('GroupID'), findsNothing);
  });

  testWidgets('tapping the header avatar opens the avatar picker', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpPage(tester, _settings(role: TeamRole.owner));
    await tester.tap(find.byKey(const ValueKey('group-settings-avatar')));
    await tester.pumpAndSettle();

    expect(find.byType(EditGroupAvatarPage), findsOneWidget);
    expect(find.text('Avatar'), findsOneWidget);
    expect(find.text('Cancel'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('Default Avatar'), findsOneWidget);
  });

  testWidgets('short introductions show no More action', (tester) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpPage(tester, _settings(role: TeamRole.owner));

    expect(find.text('Coffee, photography and exceptional design.'),
        findsOneWidget);
    expect(find.text('More'), findsNothing);
    expect(
      find.byKey(const ValueKey('group-settings-intro-more')),
      findsNothing,
    );
  });

  testWidgets('long introductions show More and expand in place', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpPage(
      tester,
      _settings(role: TeamRole.owner, intro: _longIntro),
    );

    final more = find.byKey(const ValueKey('group-settings-intro-more'));
    expect(more, findsOneWidget);
    final moreText = tester.widget<Text>(find.text('More'));
    expect(moreText.style?.fontSize, 17);
    expect(moreText.style?.color, ChatTheme.primary);

    final introTextFinder =
        find.byKey(const ValueKey('group-settings-intro-text'));
    expect(tester.widget<Text>(introTextFinder).maxLines, 3);

    await tester.tap(more);
    await tester.pumpAndSettle();

    expect(tester.widget<Text>(introTextFinder).maxLines, isNull);
    expect(tester.widget<Text>(introTextFinder).data, _longIntro);
    expect(more, findsNothing);
    expect(find.byType(GroupSettingsPage), findsOneWidget);
  });

  testWidgets('the Mark row opens the marked message list', (tester) async {
    final router = GoRouter(
      initialLocation: '/',
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const GroupSettingsPage(
            conversationId: 'team|1|team-1',
          ),
        ),
        GoRoute(
          name: UIKitRouteNames.chatPin,
          path: UIKitRoutePaths.chatPin,
          builder: (context, state) =>
              const Scaffold(body: Text('MARKED_LIST')),
        ),
      ],
    );
    addTearDown(router.dispose);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          teamSettingsProvider.overrideWith(
            (ref, teamId) async => _settings(role: TeamRole.owner),
          ),
          teamMemberSnapshotProvider.overrideWith(
            (ref, teamId) async => TeamMemberSnapshot(
              teamId: teamId,
              members: const <TeamMember>[],
              profileComplete: true,
              generatedAt: DateTime(2026),
            ),
          ),
          pinRepositoryProvider.overrideWithValue(_EmptyPinRepository()),
        ],
        child: MaterialApp.router(
          routerConfig: router,
          locale: const Locale('en'),
          localizationsDelegates: const [
            ChatKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: const [Locale('en')],
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));

    await tester.tap(find.widgetWithText(SettingsRow, 'Mark'));
    await tester.pumpAndSettle();

    expect(find.text('MARKED_LIST'), findsOneWidget);
  });

  testWidgets('the group mute switch writes and updates in place', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _FakeTeamSettingsRepository(
      _settings(role: TeamRole.owner),
    );
    await _pumpWithRepository(tester, repository);

    final muteRow = find.ancestor(
      of: find.text('Group mute'),
      matching: find.byType(SettingsRow),
    );
    final muteSwitch = find.descendant(
      of: muteRow,
      matching: find.byType(PillSwitch),
    );
    expect(tester.widget<PillSwitch>(muteSwitch).value, isFalse);

    await tester.tap(muteSwitch);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(repository.muteCalls, [true]);
    expect(tester.widget<PillSwitch>(muteSwitch).value, isTrue);
  });

  testWidgets('a member can edit their own nickname without update rights', (
    tester,
  ) async {
    final repository = _FakeTeamSettingsRepository(
      TeamSettings(
        teamId: 'team-1',
        name: 'Skyward Navigator',
        kind: TeamKind.advanced,
        myRole: TeamRole.member,
        memberCount: 24,
        inviteScope: TeamInviteScope.admins,
        updateInfoScope: TeamUpdateScope.admins,
        requireInviteeConsent: true,
        muteAllMembers: false,
        myNickname: 'Old Nick',
      ),
    );
    await _pumpWithRepository(
      tester,
      repository,
      home: const EditMyNicknamePage(
        conversationId: 'team|1|team-1',
      ),
    );
    expect(
      find.widgetWithText(TextButton, 'Done'),
      findsOneWidget,
    );

    await tester.enterText(find.byType(TextField), '  New Nick  ');
    await tester.tap(find.widgetWithText(TextButton, 'Done'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 200));

    expect(repository.nicknameCalls, ['New Nick']);
  });

  testWidgets('the top-right menu offers Edit Name and Edit Description', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpWithRepository(
      tester,
      _FakeTeamSettingsRepository(_settings(role: TeamRole.owner)),
    );
    await tester.tap(find.byKey(const ValueKey('group-settings-more')));
    await tester.pumpAndSettle();

    final menuFinder = find.byKey(const ValueKey('group-settings-menu'));
    expect(menuFinder, findsOneWidget);
    expect(find.text('Edit Name'), findsOneWidget);
    expect(find.text('Edit Description'), findsOneWidget);

    final menuRect = tester.getRect(menuFinder);
    final moreRect = tester.getRect(
      find.byKey(const ValueKey('group-settings-more')),
    );
    expect(menuRect.width, 220);
    expect(menuRect.height, 122);
    expect(menuRect.top, moreRect.bottom + 2);
    expect(menuRect.right, moreRect.right);
  });

  testWidgets('Edit Name opens the group name editor', (tester) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpWithRepository(
      tester,
      _FakeTeamSettingsRepository(_settings(role: TeamRole.owner)),
    );
    await tester.tap(find.byKey(const ValueKey('group-settings-more')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('group-settings-edit-name')));
    await tester.pumpAndSettle();

    expect(find.text('Edit Name'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(field.controller?.text, 'Skyward Navigator');
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('Edit Description opens the group introduction editor', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpWithRepository(
      tester,
      _FakeTeamSettingsRepository(_settings(role: TeamRole.owner)),
    );
    await tester.tap(find.byKey(const ValueKey('group-settings-more')));
    await tester.pumpAndSettle();
    await tester
        .tap(find.byKey(const ValueKey('group-settings-edit-description')));
    await tester.pumpAndSettle();

    expect(find.text('Edit Description'), findsOneWidget);
    final field = tester.widget<TextField>(find.byType(TextField));
    expect(
        field.controller?.text, 'Coffee, photography and exceptional design.');
    expect(find.text('Done'), findsOneWidget);
  });

  testWidgets('the group text editors share the Figma edit page style', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _FakeTeamSettingsRepository(
      _settings(role: TeamRole.owner),
    );
    Future<void> pump(Widget page) async {
      await _pumpWithRepository(tester, repository, home: page);
    }

    await pump(const EditGroupNamePage(conversationId: 'team|1|team-1'));
    expect(find.text('Edit Name'), findsOneWidget);
    expect(find.byKey(const ValueKey('group-edit-nav')), findsOneWidget);
    expect(find.byKey(const ValueKey('group-edit-back')), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('group-edit-done'))),
      const Size(72, 44),
    );
    expect(
      tester.getSize(find.byKey(const ValueKey('group-edit-field'))).height,
      40,
    );
    final field = tester.widget<Container>(
      find.byKey(const ValueKey('group-edit-field')),
    );
    final decoration = field.decoration! as BoxDecoration;
    expect(decoration.color, ChatTheme.searchFieldBackground);
    expect(decoration.borderRadius, BorderRadius.circular(20));
    expect(find.text('17/30'), findsOneWidget);
    expect(find.byKey(const ValueKey('group-edit-clear')), findsOneWidget);

    await pump(const EditGroupIntroPage(conversationId: 'team|1|team-1'));
    expect(find.text('Edit Description'), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('group-edit-field'))).height,
      122,
    );
    expect(find.byKey(const ValueKey('group-edit-done')), findsOneWidget);

    await pump(const EditMyNicknamePage(conversationId: 'team|1|team-1'));
    expect(find.byKey(const ValueKey('group-edit-done')), findsOneWidget);
    expect(find.byKey(const ValueKey('group-edit-field')), findsOneWidget);

    await pump(const EditGroupMarkPage(conversationId: 'team|1|team-1'));
    expect(find.byKey(const ValueKey('group-edit-done')), findsOneWidget);
    expect(find.byKey(const ValueKey('group-edit-field')), findsOneWidget);
  });

  testWidgets('the multiline editor keeps the fixed field height', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _FakeTeamSettingsRepository(
      _settings(role: TeamRole.owner, intro: _longIntro),
    );
    await _pumpWithRepository(
      tester,
      repository,
      home: const EditGroupIntroPage(conversationId: 'team|1|team-1'),
    );

    expect(find.text(_longIntro), findsOneWidget);
    expect(
      tester.getSize(find.byKey(const ValueKey('group-edit-field'))).height,
      122,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('the name editor counts, clears and disables Done when empty', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _FakeTeamSettingsRepository(
      _settings(role: TeamRole.owner),
    );
    await _pumpWithRepository(
      tester,
      repository,
      home: const EditGroupNamePage(conversationId: 'team|1|team-1'),
    );

    expect(find.text('17/30'), findsOneWidget);
    expect(
      tester
          .widget<TextButton>(find.byKey(const ValueKey('group-edit-done')))
          .onPressed,
      isNotNull,
    );

    await tester.tap(find.byKey(const ValueKey('group-edit-clear')));
    await tester.pump();

    expect(find.text('0/30'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).controller?.text,
        isEmpty);
    expect(
      tester
          .widget<TextButton>(find.byKey(const ValueKey('group-edit-done')))
          .onPressed,
      isNull,
    );
  });

  testWidgets('read-only group editors hide Done', (tester) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _FakeTeamSettingsRepository(
      _settings(role: TeamRole.member),
    );
    await _pumpWithRepository(
      tester,
      repository,
      home: const EditGroupNamePage(conversationId: 'team|1|team-1'),
    );

    expect(find.text('Done'), findsNothing);
    expect(tester.widget<TextField>(find.byType(TextField)).readOnly, isTrue);
  });

  testWidgets('discussion groups hide Edit Description in the menu', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    await _pumpWithRepository(
      tester,
      _FakeTeamSettingsRepository(
        _settings(role: TeamRole.owner, kind: TeamKind.discussion),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('group-settings-more')));
    await tester.pumpAndSettle();

    expect(find.text('Edit Name'), findsOneWidget);
    expect(find.text('Edit Description'), findsNothing);
  });

  testWidgets('the header uses the Figma group settings backdrop', (
    tester,
  ) async {
    await _pumpPage(tester, _settings(role: TeamRole.owner));

    final backdrop = find.byKey(const ValueKey('group-settings-background'));
    expect(backdrop, findsOneWidget);
    expect(tester.getSize(backdrop).height, 195);
    final image = tester.widget<Image>(backdrop);
    expect(image.fit, BoxFit.cover);
  });

  testWidgets('Invite others picks a permission from a bottom sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _FakeTeamSettingsRepository(
      _settings(role: TeamRole.owner),
    );
    await _pumpWithRepository(tester, repository);
    final row = find.byKey(const ValueKey('group-settings-invite-others'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(find.byType(GroupPermissionPage), findsNothing);
    expect(
      find.byKey(const ValueKey('group-permission-everyone')),
      findsOneWidget,
    );
    expect(
      find.byKey(const ValueKey('group-permission-admins')),
      findsOneWidget,
    );

    await tester.tap(find.byKey(const ValueKey('group-permission-admins')));
    await tester.pumpAndSettle();

    expect(repository.inviteScopeCalls, [TeamInviteScope.admins]);
    // Invite others now shows Admins alongside the Edit group info default.
    expect(find.text('Admins'), findsNWidgets(2));
  });

  testWidgets('Edit group info picks a permission from a bottom sheet', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(402, 1328);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _FakeTeamSettingsRepository(
      _settings(role: TeamRole.owner),
    );
    await _pumpWithRepository(tester, repository);
    final row = find.byKey(const ValueKey('group-settings-edit-group-info'));
    await tester.ensureVisible(row);
    await tester.pumpAndSettle();
    await tester.tap(row);
    await tester.pumpAndSettle();

    expect(find.byType(GroupPermissionPage), findsNothing);
    await tester.tap(find.byKey(const ValueKey('group-permission-everyone')));
    await tester.pumpAndSettle();

    expect(repository.updateInfoScopeCalls, [TeamUpdateScope.everyone]);
  });
}

class _EmptyPinRepository implements PinRepository {
  @override
  Stream<void> get changes => const Stream.empty();

  @override
  Stream<PinChange> get detailedChanges => const Stream.empty();

  @override
  Future<List<ChatMessage>> loadPinnedMessages(String conversationId) async {
    return const <ChatMessage>[];
  }

  @override
  Future<void> pin(String messageId) async {}

  @override
  Future<void> unpin(String messageId) async {}
}
