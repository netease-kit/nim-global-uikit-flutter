// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'support/fakes.dart';

const _teamId = 'team-1';

TeamSettings _settings({int memberCount = 3}) {
  return TeamSettings(
    teamId: _teamId,
    name: 'Skyward Navigator',
    kind: TeamKind.advanced,
    myRole: TeamRole.owner,
    memberCount: memberCount,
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

TeamManagementSnapshot _management(
    {TeamMemberRole role = TeamMemberRole.owner}) {
  return TeamManagementSnapshot(
    teamId: _teamId,
    kind: TeamKind.advanced,
    myRole: role,
    memberCount: 3,
    managerAccountIds: const <String>[],
    managerLimit: 10,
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
  final List<List<String>> removedCalls = <List<String>>[];

  @override
  Future<TeamManagementSnapshot> load(
    String teamId, {
    bool forceRefresh = false,
  }) async {
    return snapshot;
  }

  @override
  Future<void> removeMembers(String teamId, List<String> accountIds) async {
    removedCalls.add(List<String>.of(accountIds));
    _memberRepository.snapshot = _snapshot(
      _memberRepository.snapshot.members
          .where((member) => !accountIds.contains(member.accountId))
          .toList(growable: false),
    );
    snapshot = TeamManagementSnapshot(
      teamId: snapshot.teamId,
      kind: snapshot.kind,
      myRole: snapshot.myRole,
      memberCount: _memberRepository.snapshot.members.length,
      managerAccountIds: snapshot.managerAccountIds,
      managerLimit: snapshot.managerLimit,
      inviteScope: snapshot.inviteScope,
      updateInfoScope: snapshot.updateInfoScope,
      requireInviteeConsent: snapshot.requireInviteeConsent,
      capabilities: snapshot.capabilities,
    );
    _memberRepository.invalidate(teamId);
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

List<TeamMember> _initialMembers() => <TeamMember>[
      _member('me', TeamMemberRole.owner, title: 'Emma Carter'),
      _member('a1', TeamMemberRole.admin, title: 'Aisha Patel'),
      _member('a2', TeamMemberRole.member, title: 'Aaron Nelson'),
    ];

Future<void> _pumpPage(
  WidgetTester tester, {
  required _FakeMemberRepository memberRepository,
  required _FakeManagementRepository managementRepository,
  bool nestedCapabilityScope = false,
}) async {
  tester.view.physicalSize = const Size(402, 874);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);

  final overrides = <Override>[
    teamMemberRepositoryProvider.overrideWithValue(memberRepository),
    teamManagementRepositoryProvider.overrideWith((ref) {
      // Mirror the app wiring: creating the manager repository reads the host
      // capability config, which the demo overrides in a nested ProviderScope.
      ref.watch(teamCapabilityConfigProvider);
      return managementRepository;
    }),
    teamSettingsProvider.overrideWith((ref, teamId) async => _settings()),
  ];

  final page = wrapContactPage(const TeamMembersPage(teamId: _teamId));
  await tester.pumpWidget(
    ProviderScope(
      overrides: overrides,
      child: nestedCapabilityScope
          ? ProviderScope(
              overrides: [
                teamCapabilityConfigProvider
                    .overrideWithValue(const TeamCapabilityConfig()),
              ],
              child: page,
            )
          : page,
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('reads member providers under the nested demo capability scope', (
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
      nestedCapabilityScope: true,
    );

    expect(tester.takeException(), isNull);
    expect(find.text('Members'), findsOneWidget);
    expect(find.text('Emma Carter'), findsOneWidget);
    expect(find.text('Aisha Patel'), findsOneWidget);
    expect(find.text('Aaron Nelson'), findsOneWidget);
    expect(find.text('Owner'), findsOneWidget);
    expect(find.text('Admin'), findsOneWidget);
  });

  testWidgets('swiping a member reveals delete and confirmation removes them', (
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

    final row = find.byKey(const ValueKey('team-member-a2'));
    expect(row, findsOneWidget);

    // The owner can be swiped, but removing the member needs confirmation.
    await tester.drag(row, const Offset(-80, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-member-delete-a2')));
    await tester.pumpAndSettle();
    expect(find.text('Remove Aaron Nelson'), findsOneWidget);
    expect(managementRepository.removedCalls, isEmpty);

    await tester.tap(find.byKey(const ValueKey('team-member-remove-cancel')));
    await tester.pumpAndSettle();
    expect(managementRepository.removedCalls, isEmpty);
    expect(find.text('Aaron Nelson'), findsOneWidget);

    await tester.drag(row, const Offset(-80, 0));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-member-delete-a2')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const ValueKey('team-member-remove-confirm')));
    await tester.pumpAndSettle();

    expect(managementRepository.removedCalls, [
      ['a2'],
    ]);
    expect(find.text('Aaron Nelson'), findsNothing);
    expect(find.text('Emma Carter'), findsOneWidget);
    expect(find.text('Aisha Patel'), findsOneWidget);
  });

  testWidgets('the owner row is not removable', (tester) async {
    final memberRepository =
        _FakeMemberRepository(_snapshot(_initialMembers()));
    final managementRepository =
        _FakeManagementRepository(memberRepository, _management());
    await _pumpPage(
      tester,
      memberRepository: memberRepository,
      managementRepository: managementRepository,
    );

    expect(
      find.byKey(const ValueKey('team-member-delete-me')),
      findsNothing,
    );
    await tester.drag(
      find.byKey(const ValueKey('team-member-me')),
      const Offset(-80, 0),
    );
    await tester.pumpAndSettle();
    expect(find.text('Remove Emma Carter'), findsNothing);
  });
}
