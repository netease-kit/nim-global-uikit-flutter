// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';

const _teamId = 'team-1';

TeamSettings _settings() {
  return TeamSettings(
    teamId: _teamId,
    name: 'Skyward Navigator',
    kind: TeamKind.advanced,
    myRole: TeamRole.owner,
    memberCount: 4,
    inviteScope: TeamInviteScope.everyone,
    updateInfoScope: TeamUpdateScope.everyone,
    requireInviteeConsent: false,
    muteAllMembers: false,
  );
}

TeamMember _member(
  String accountId,
  TeamMemberRole role, {
  String? title,
}) {
  return TeamMember(
    teamId: _teamId,
    accountId: accountId,
    role: role,
    teamNick: '',
    title: title ?? accountId,
    joinTime: 0,
  );
}

TeamMemberSnapshot _snapshot(List<TeamMember> members) {
  return TeamMemberSnapshot(
    teamId: _teamId,
    members: List<TeamMember>.unmodifiable(members),
    profileComplete: true,
    generatedAt: DateTime(2026),
  );
}

TeamManagementSnapshot _management({
  TeamMemberRole role = TeamMemberRole.owner,
  List<String> managerAccountIds = const <String>['a1'],
  int managerLimit = 10,
}) {
  return TeamManagementSnapshot(
    teamId: _teamId,
    kind: TeamKind.advanced,
    myRole: role,
    memberCount: 4,
    managerAccountIds: managerAccountIds,
    managerLimit: managerLimit,
    inviteScope: TeamInviteScope.everyone,
    updateInfoScope: TeamUpdateScope.everyone,
    requireInviteeConsent: false,
    capabilities: const EffectiveTeamCapabilities(
      canMentionAll: true,
      canUseTopMessage: true,
      canConfigureJoinApproval: true,
      canConfigureJoinMode: true,
      joinMode: TeamJoinMode.free,
    ),
  );
}

List<TeamMember> _initialMembers() => <TeamMember>[
      _member('me', TeamMemberRole.owner, title: 'Emma Carter'),
      _member('a1', TeamMemberRole.admin, title: 'Aisha Patel'),
      _member('a2', TeamMemberRole.member, title: 'Alice Turner'),
      _member('a3', TeamMemberRole.member, title: 'Bella Martinez'),
    ];

class _FakeMemberRepository implements TeamMemberRepository {
  _FakeMemberRepository(this.snapshot);

  TeamMemberSnapshot snapshot;
  final StreamController<TeamManagementEvent> _events =
      StreamController<TeamManagementEvent>.broadcast();

  @override
  Future<TeamMemberSnapshot> loadSnapshot(
    String teamId, {
    bool forceRefresh = false,
  }) async {
    return snapshot;
  }

  @override
  Stream<TeamManagementEvent> watchEvents(String teamId) => _events.stream;

  @override
  void invalidate(String teamId) {
    _events.add(
      const TeamManagementEvent(TeamManagementEventType.membersChanged),
    );
  }

  @override
  Future<void> dispose() async {
    await _events.close();
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeManagementRepository implements TeamManagementRepository {
  _FakeManagementRepository(this._memberRepository, this.snapshot);

  final _FakeMemberRepository _memberRepository;
  TeamManagementSnapshot snapshot;
  final List<List<String>> removedManagerCalls = <List<String>>[];
  final List<List<String>> addedManagerCalls = <List<String>>[];

  @override
  Future<TeamManagementSnapshot> load(
    String teamId, {
    bool forceRefresh = false,
  }) async {
    return snapshot;
  }

  @override
  Future<void> addManagers(String teamId, List<String> accountIds) async {
    addedManagerCalls.add(List<String>.of(accountIds));
    _setRoles(accountIds, TeamMemberRole.admin);
    snapshot = _withManagers(
      <String>{...snapshot.managerAccountIds, ...accountIds}.toList(),
    );
    _memberRepository.invalidate(teamId);
  }

  @override
  Future<void> removeManagers(String teamId, List<String> accountIds) async {
    removedManagerCalls.add(List<String>.of(accountIds));
    _setRoles(accountIds, TeamMemberRole.member);
    snapshot = _withManagers(
      snapshot.managerAccountIds
          .where((accountId) => !accountIds.contains(accountId))
          .toList(),
    );
    _memberRepository.invalidate(teamId);
  }

  void _setRoles(List<String> accountIds, TeamMemberRole role) {
    _memberRepository.snapshot = _snapshot(
      _memberRepository.snapshot.members
          .map(
            (member) => accountIds.contains(member.accountId)
                ? _member(member.accountId, role, title: member.title)
                : member,
          )
          .toList(growable: false),
    );
  }

  TeamManagementSnapshot _withManagers(List<String> managerAccountIds) {
    return TeamManagementSnapshot(
      teamId: snapshot.teamId,
      kind: snapshot.kind,
      myRole: snapshot.myRole,
      memberCount: snapshot.memberCount,
      managerAccountIds: managerAccountIds,
      managerLimit: snapshot.managerLimit,
      inviteScope: snapshot.inviteScope,
      updateInfoScope: snapshot.updateInfoScope,
      requireInviteeConsent: snapshot.requireInviteeConsent,
      capabilities: snapshot.capabilities,
    );
  }

  @override
  Stream<TeamManagementEvent> watchEvents(String teamId) {
    return _memberRepository.watchEvents(teamId);
  }

  @override
  Future<void> dispose() async {}

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

Future<void> _pumpPage(
  WidgetTester tester, {
  required _FakeMemberRepository memberRepository,
  required _FakeManagementRepository managementRepository,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final router = GoRouter(
    routes: <RouteBase>[
      GoRoute(
        path: '/',
        builder: (context, state) => const TeamManagersPage(teamId: _teamId),
      ),
      GoRoute(
        name: UIKitRouteNames.teamMemberPicker,
        path: UIKitRoutePaths.teamMemberPicker,
        builder: (context, state) {
          final params = state.uri.queryParameters;
          final excluded = (params[UIKitRouteParams.excluded] ?? '')
              .split(',')
              .where((value) => value.isNotEmpty)
              .toSet();
          return TeamMemberPickerPage(
            teamId: params[UIKitRouteParams.teamId] ?? '',
            maxSelection:
                int.tryParse(params[UIKitRouteParams.maxSelection] ?? '') ?? 10,
            excludedAccountIds: excluded,
          );
        },
      ),
    ],
  );

  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        teamMemberRepositoryProvider.overrideWithValue(memberRepository),
        teamManagementRepositoryProvider.overrideWith((ref) {
          ref.watch(teamCapabilityConfigProvider);
          return managementRepository;
        }),
        teamSettingsProvider.overrideWith((ref, teamId) async => _settings()),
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

void main() {
  testWidgets('the add row leads the administrator list', (tester) async {
    final memberRepository =
        _FakeMemberRepository(_snapshot(_initialMembers()));
    final managementRepository =
        _FakeManagementRepository(memberRepository, _management());
    await _pumpPage(
      tester,
      memberRepository: memberRepository,
      managementRepository: managementRepository,
    );

    expect(find.text('Add Administrator'), findsOneWidget);
    expect(find.text('Owner'), findsOneWidget);
    expect(find.text('Remove'), findsNWidgets(1));
    expect(find.text('Aisha Patel'), findsOneWidget);

    final addRowTop =
        tester.getTopLeft(find.byKey(const ValueKey('team-manager-add'))).dy;
    final ownerTop =
        tester.getTopLeft(find.byKey(const ValueKey('team-manager-me'))).dy;
    expect(addRowTop, lessThan(ownerTop));
    expect(find.text('Admin'), findsNothing);
  });

  testWidgets('the owner can remove an administrator after confirmation', (
    tester,
  ) async {
    final memberRepository =
        _FakeMemberRepository(_snapshot(_initialMembers()));
    final managementRepository =
        _FakeManagementRepository(memberRepository, _management());
    await _pumpPage(
      tester,
      memberRepository: memberRepository,
      managementRepository: managementRepository,
    );

    await tester.tap(find.byKey(const ValueKey('team-manager-remove-a1')));
    await tester.pumpAndSettle();

    expect(
      find.text('Remove Aisha Patel\u2019s admin privileges?'),
      findsOneWidget,
    );
    expect(managementRepository.removedManagerCalls, isEmpty);

    await tester.tap(find.byKey(const ValueKey('team-manager-remove-cancel')));
    await tester.pumpAndSettle();
    expect(managementRepository.removedManagerCalls, isEmpty);
    expect(find.text('Aisha Patel'), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('team-manager-remove-a1')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-manager-remove-confirm')));
    await tester.pumpAndSettle();

    expect(managementRepository.removedManagerCalls, [
      ['a1'],
    ]);
    expect(find.text('Aisha Patel'), findsNothing);
  });

  testWidgets('non-owners see a read-only administrator list', (tester) async {
    final memberRepository =
        _FakeMemberRepository(_snapshot(_initialMembers()));
    final managementRepository = _FakeManagementRepository(
      memberRepository,
      _management(role: TeamMemberRole.admin),
    );
    await _pumpPage(
      tester,
      memberRepository: memberRepository,
      managementRepository: managementRepository,
    );

    expect(find.text('Add Administrator'), findsNothing);
    expect(find.byKey(const ValueKey('team-manager-remove-a1')), findsNothing);
    expect(find.text('Owner'), findsOneWidget);
    expect(find.text('Aisha Patel'), findsOneWidget);
  });

  testWidgets('existing administrators are greyed out and not selectable', (
    tester,
  ) async {
    final memberRepository =
        _FakeMemberRepository(_snapshot(_initialMembers()));
    final managementRepository =
        _FakeManagementRepository(memberRepository, _management());
    await _pumpPage(
      tester,
      memberRepository: memberRepository,
      managementRepository: managementRepository,
    );

    await tester.tap(find.byKey(const ValueKey('team-manager-add')));
    await tester.pumpAndSettle();
    expect(find.text('Select'), findsOneWidget);
    expect(find.text('A'), findsOneWidget);
    expect(find.text('B'), findsOneWidget);
    expect(find.byKey(const ValueKey('team-picker-member-me')), findsNothing);
    expect(find.byKey(const ValueKey('team-picker-member-a1')), findsOneWidget);
    expect(find.byKey(const ValueKey('team-picker-member-a2')), findsOneWidget);

    await tester.tap(find.byKey(const ValueKey('team-picker-member-a1')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('team-picker-done')));
    await tester.pumpAndSettle();
    expect(find.text('Select'), findsOneWidget);
    expect(managementRepository.addedManagerCalls, isEmpty);

    await tester.tap(find.byKey(const ValueKey('team-picker-member-a2')));
    await tester.pump();
    await tester.tap(find.byKey(const ValueKey('team-picker-done')));
    await tester.pumpAndSettle();

    expect(managementRepository.addedManagerCalls, [
      ['a2'],
    ]);
    expect(find.text('Add Administrator'), findsOneWidget);
    expect(find.text('Alice Turner'), findsOneWidget);
  });
}
