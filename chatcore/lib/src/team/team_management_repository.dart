// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';
import 'team_management_models.dart';
import 'team_mapper.dart';

abstract interface class TeamMemberRepository {
  Future<TeamMemberPage> loadPage(
    String teamId, {
    required TeamMemberRole segment,
    String? nextToken,
    int limit,
  });

  Future<TeamMemberSnapshot> loadSnapshot(
    String teamId, {
    bool forceRefresh = false,
  });

  Future<List<TeamMember>> search(String teamId, String query);

  Stream<TeamManagementEvent> watchEvents(String teamId);

  void invalidate(String teamId);

  Future<void> dispose();
}

abstract interface class TeamManagementRepository {
  Future<TeamManagementSnapshot> load(String teamId,
      {bool forceRefresh = false});

  Future<List<TeamMember>> loadManagers(String teamId,
      {bool forceRefresh = false});

  Future<void> addManagers(String teamId, List<String> accountIds);

  Future<void> removeManagers(String teamId, List<String> accountIds);

  Future<void> removeMembers(String teamId, List<String> accountIds);

  Future<void> setInviteScope(String teamId, TeamInviteScope scope);

  Future<void> setUpdateInfoScope(String teamId, TeamUpdateScope scope);

  Future<void> setRequireInviteeConsent(String teamId, bool required);

  Future<void> setJoinMode(String teamId, TeamJoinMode mode);

  Stream<TeamManagementEvent> watchEvents(String teamId);

  Future<void> dispose();
}

class NimTeamMemberRepository implements TeamMemberRepository {
  NimTeamMemberRepository({
    TeamService? teamService,
    UserService? userService,
    FriendService? friendService,
  })  : _teamService = teamService ?? NimCore.instance.teamService,
        _userService = userService ?? NimCore.instance.userService,
        _friendService = friendService ?? NimCore.instance.friendService {
    _subscriptions.add(
      _teamService.onTeamMemberJoined
          .listen((members) => _invalidateMembers(members)),
    );
    _subscriptions.add(
      _teamService.onTeamMemberLeft
          .listen((members) => _invalidateMembers(members)),
    );
    _subscriptions.add(
      _teamService.onTeamMemberKicked.listen(
        (event) => _invalidateMembers(event.teamMembers),
      ),
    );
    _subscriptions.add(
      _teamService.onTeamMemberInfoUpdated.listen(
        (members) => _invalidateMembers(members),
      ),
    );
  }

  final TeamService _teamService;
  final UserService _userService;
  final FriendService _friendService;
  final Map<String, TeamMemberSnapshot> _snapshots =
      <String, TeamMemberSnapshot>{};
  final Map<String, Future<TeamMemberSnapshot>> _snapshotRequests =
      <String, Future<TeamMemberSnapshot>>{};
  final Map<String, StreamController<TeamManagementEvent>> _eventControllers =
      <String, StreamController<TeamManagementEvent>>{};
  final List<StreamSubscription<dynamic>> _subscriptions =
      <StreamSubscription<dynamic>>[];

  @override
  Future<TeamMemberPage> loadPage(
    String teamId, {
    required TeamMemberRole segment,
    String? nextToken,
    int limit = 50,
  }) async {
    final roleQueryType = switch (segment) {
      TeamMemberRole.owner ||
      TeamMemberRole.admin =>
        NIMTeamMemberRoleQueryType.memberRoleQueryTypeManager,
      TeamMemberRole.member =>
        NIMTeamMemberRoleQueryType.memberRoleQueryTypeNormal,
      TeamMemberRole.unknown =>
        NIMTeamMemberRoleQueryType.memberRoleQueryTypeAll,
    };
    final result = await _teamService.getTeamMemberList(
      teamId,
      NIMTeamType.typeNormal,
      NIMTeamMemberQueryOption(
        roleQueryType: roleQueryType,
        nextToken: nextToken,
        limit: limit.clamp(1, 100),
      ),
    );
    if (!result.isSuccess || result.data == null) {
      throw _exception(result, 'Failed to load team members');
    }
    final raw = result.data!.memberList ?? const <NIMTeamMember>[];
    final mapped = await _mapMembers(raw);
    final members = mapped.members;
    final filtered = segment == TeamMemberRole.unknown
        ? members
        : members
            .where((member) =>
                member.role == segment ||
                (segment == TeamMemberRole.admin &&
                    member.role == TeamMemberRole.owner))
            .toList();
    return TeamMemberPage(
      teamId: teamId,
      segment: segment,
      members: List<TeamMember>.unmodifiable(filtered),
      hasMore: !result.data!.finished,
      nextToken: result.data!.nextToken,
    );
  }

  @override
  Future<TeamMemberSnapshot> loadSnapshot(
    String teamId, {
    bool forceRefresh = false,
  }) {
    if (!forceRefresh) {
      final cached = _snapshots[teamId];
      if (cached != null && cached.profileComplete) return Future.value(cached);
      final inFlight = _snapshotRequests[teamId];
      if (inFlight != null) return inFlight;
    }
    if (forceRefresh) _snapshots.remove(teamId);
    final request = _loadSnapshot(teamId);
    _snapshotRequests[teamId] = request;
    return request.whenComplete(() => _snapshotRequests.remove(teamId));
  }

  Future<TeamMemberSnapshot> _loadSnapshot(String teamId) async {
    const segments = <TeamMemberRole>[
      TeamMemberRole.owner,
      TeamMemberRole.admin,
      TeamMemberRole.member,
    ];
    final all = <TeamMember>[];
    for (final segment in segments) {
      String? nextToken;
      do {
        final page = await loadPage(
          teamId,
          segment: segment,
          nextToken: nextToken,
          limit: 100,
        );
        all.addAll(page.members);
        nextToken = page.hasMore ? page.nextToken : null;
      } while (nextToken != null && nextToken.isNotEmpty);
    }
    final unique = <String, TeamMember>{};
    for (final member in all) {
      unique[member.accountId] = member;
    }
    final uniqueMembers = unique.values.toList();
    final snapshot = TeamMemberSnapshot(
      teamId: teamId,
      members: List<TeamMember>.unmodifiable(_sort(uniqueMembers)),
      profileComplete: uniqueMembers.every((member) => member.profileResolved),
      generatedAt: DateTime.now(),
    );
    _snapshots[teamId] = snapshot;
    return snapshot;
  }

  @override
  Future<List<TeamMember>> search(String teamId, String query) async {
    final snapshot = await loadSnapshot(teamId);
    return List<TeamMember>.unmodifiable(
      snapshot.members.where((member) => member.matches(query)),
    );
  }

  @override
  Stream<TeamManagementEvent> watchEvents(String teamId) {
    return (_eventControllers[teamId] ??=
            StreamController<TeamManagementEvent>.broadcast(
      onCancel: () {},
    ))
        .stream;
  }

  @override
  void invalidate(String teamId) {
    _snapshots.remove(teamId);
    _eventControllers[teamId]?.add(const TeamManagementEvent(
      TeamManagementEventType.membersChanged,
    ));
  }

  void _invalidateMembers(List<NIMTeamMember> members) {
    final ids = members.map((member) => member.teamId).toSet();
    for (final teamId in ids) {
      invalidate(teamId);
    }
  }

  Future<_MappedMembers> _mapMembers(List<NIMTeamMember> raw) async {
    if (raw.isEmpty) return const _MappedMembers();
    final ids =
        raw.map((member) => member.accountId).toSet().toList(growable: false);
    final users = <String, NIMUserInfo>{};
    final friends = <String, NIMFriend>{};
    try {
      final local = await _userService.getUserList(ids);
      if (local.isSuccess) {
        for (final user in local.data ?? const <NIMUserInfo>[]) {
          final id = user.accountId;
          if (id != null && id.isNotEmpty) users[id] = user;
        }
      }
      final missing =
          ids.where((id) => !users.containsKey(id)).toList(growable: false);
      if (missing.isNotEmpty) {
        final cloud = await _userService.getUserListFromCloud(missing);
        if (cloud.isSuccess) {
          for (final user in cloud.data ?? const <NIMUserInfo>[]) {
            final id = user.accountId;
            if (id != null && id.isNotEmpty) users[id] = user;
          }
        }
      }
    } catch (_) {
      // The member row remains usable with its account id when profiles fail.
    }
    try {
      final friendResult = await _friendService.getFriendByIds(ids);
      if (friendResult.isSuccess) {
        for (final friend in friendResult.data ?? const <NIMFriend>[]) {
          friends[friend.accountId] = friend;
        }
      }
    } catch (_) {
      // Friend remarks are optional search data.
    }
    final members = raw.map((member) {
      final user = users[member.accountId];
      final friend = friends[member.accountId];
      final teamNick = member.teamNick?.trim() ?? '';
      final name = user?.name?.trim();
      final alias = friend?.alias?.trim();
      final title = <String?>[alias, teamNick, name, member.accountId]
          .firstWhere((value) => value != null && value.isNotEmpty,
              orElse: () => member.accountId)!;
      return TeamMember(
        teamId: member.teamId,
        accountId: member.accountId,
        role: _mapRole(member.memberRole),
        teamNick: teamNick,
        title: title,
        alias: alias?.isEmpty == true ? null : alias,
        name: name?.isEmpty == true ? null : name,
        avatarUrl: user?.avatar,
        profileResolved: user != null,
        joinTime: member.joinTime,
      );
    }).toList(growable: false);
    return _MappedMembers(members: members);
  }

  static List<TeamMember> _sort(List<TeamMember> members) {
    members.sort((a, b) {
      final role = a.role.sortOrder.compareTo(b.role.sortOrder);
      if (role != 0) return role;
      final joined = a.joinTime.compareTo(b.joinTime);
      if (joined != 0) return joined;
      return a.accountId.compareTo(b.accountId);
    });
    return members;
  }

  static TeamMemberRole _mapRole(NIMTeamMemberRole role) => switch (role) {
        NIMTeamMemberRole.memberRoleOwner => TeamMemberRole.owner,
        NIMTeamMemberRole.memberRoleManager => TeamMemberRole.admin,
        NIMTeamMemberRole.memberRoleNormal => TeamMemberRole.member,
      };

  static TeamManagementException _exception(
    NIMResult<dynamic> result,
    String fallback,
  ) =>
      TeamManagementException(result.code, result.errorDetails ?? fallback);

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    for (final controller in _eventControllers.values) {
      await controller.close();
    }
    _eventControllers.clear();
    _snapshots.clear();
    _snapshotRequests.clear();
  }
}

class _MappedMembers {
  const _MappedMembers({this.members = const <TeamMember>[]});

  final List<TeamMember> members;
}

class NimTeamManagementRepository implements TeamManagementRepository {
  NimTeamManagementRepository({
    TeamService? teamService,
    TeamCapabilityConfig capabilityConfig = const TeamCapabilityConfig(),
    TeamMemberRepository? memberRepository,
  })  : _teamService = teamService ?? NimCore.instance.teamService,
        _capabilityConfig = capabilityConfig,
        _memberRepository = memberRepository ?? NimTeamMemberRepository(),
        _ownsMemberRepository = memberRepository == null {
    _subscriptions.add(
      _teamService.onTeamInfoUpdated.listen((team) {
        _invalidate(team.teamId, TeamManagementEventType.settingsChanged);
      }),
    );
    _subscriptions.add(
      _teamService.onTeamDismissed.listen((team) {
        _emit(team.teamId,
            const TeamManagementEvent(TeamManagementEventType.dismissed));
        _invalidate(team.teamId, TeamManagementEventType.settingsChanged);
      }),
    );
    _subscriptions.add(
      _teamService.onTeamLeft.listen((result) {
        final type = result.isKicked
            ? TeamManagementEventType.selfRemoved
            : TeamManagementEventType.dismissed;
        _emit(result.team.teamId, TeamManagementEvent(type));
        _invalidate(result.team.teamId, type);
      }),
    );
  }

  final TeamService _teamService;
  final TeamCapabilityConfig _capabilityConfig;
  final TeamMemberRepository _memberRepository;
  final bool _ownsMemberRepository;
  final Map<String, StreamSubscription<TeamManagementEvent>>
      _memberSubscriptions =
      <String, StreamSubscription<TeamManagementEvent>>{};
  final Map<String, TeamManagementSnapshot> _cache =
      <String, TeamManagementSnapshot>{};
  final Map<String, StreamController<TeamManagementEvent>> _events =
      <String, StreamController<TeamManagementEvent>>{};
  final List<StreamSubscription<dynamic>> _subscriptions =
      <StreamSubscription<dynamic>>[];

  @override
  Future<TeamManagementSnapshot> load(
    String teamId, {
    bool forceRefresh = false,
  }) async {
    _watchMemberEvents(teamId);
    if (!forceRefresh && _cache[teamId] != null) return _cache[teamId]!;
    final teamResult =
        await _teamService.getTeamInfo(teamId, NIMTeamType.typeNormal);
    if (!teamResult.isSuccess || teamResult.data == null) {
      throw _exception(teamResult, 'Failed to load team management settings');
    }
    final team = teamResult.data!;
    final members = await _memberRepository.loadSnapshot(teamId,
        forceRefresh: forceRefresh);
    final role = await _currentRole(teamId, members.members);
    final managers = members.members
        .where((member) => member.role == TeamMemberRole.admin)
        .map((member) => member.accountId)
        .toList(growable: false);
    final capabilities = EffectiveTeamCapabilities(
      canMentionAll: _capabilityConfig.enableAtMessage,
      canUseTopMessage: _capabilityConfig.enableTopMessage,
      canConfigureJoinApproval: _capabilityConfig.enableTeamJoinAgreeModelAuth,
      canConfigureJoinMode: _capabilityConfig.enableJoinMode,
      joinMode: _mapJoinMode(team.joinMode),
    );
    final snapshot = TeamManagementSnapshot(
      teamId: teamId,
      kind: parseTeamKind(team.serverExtension),
      myRole: role,
      memberCount: team.memberCount,
      managerAccountIds: managers,
      managerLimit: _capabilityConfig.maxTeamManagers,
      inviteScope: mapInviteMode(team.inviteMode),
      updateInfoScope: mapUpdateInfoMode(team.updateInfoMode),
      requireInviteeConsent: mapRequireInviteeConsent(team.agreeMode),
      capabilities: capabilities,
    );
    _cache[teamId] = snapshot;
    return snapshot;
  }

  @override
  Future<List<TeamMember>> loadManagers(
    String teamId, {
    bool forceRefresh = false,
  }) async {
    final snapshot = await _memberRepository.loadSnapshot(
      teamId,
      forceRefresh: forceRefresh,
    );
    return List<TeamMember>.unmodifiable(
      snapshot.members.where((member) => member.role == TeamMemberRole.admin),
    );
  }

  @override
  Future<void> addManagers(String teamId, List<String> accountIds) async {
    if (accountIds.isEmpty) return;
    final current = await load(teamId);
    final newIds = accountIds
        .toSet()
        .difference(current.managerAccountIds.toSet())
        .toList();
    if (current.myRole != TeamMemberRole.owner) {
      throw const TeamManagementException(
          403, 'Only the owner can manage administrators');
    }
    if (current.managerAccountIds.length + newIds.length >
        current.managerLimit) {
      throw TeamManagementException(
          400, 'The number of managers cannot exceed ${current.managerLimit}');
    }
    await _updateRole(teamId, newIds, NIMTeamMemberRole.memberRoleManager);
  }

  @override
  Future<void> removeManagers(String teamId, List<String> accountIds) async {
    if (accountIds.isEmpty) return;
    final current = await load(teamId);
    if (current.myRole != TeamMemberRole.owner) {
      throw const TeamManagementException(
          403, 'Only the owner can manage administrators');
    }
    await _updateRole(teamId, accountIds, NIMTeamMemberRole.memberRoleNormal);
  }

  @override
  Future<void> removeMembers(String teamId, List<String> accountIds) async {
    if (accountIds.isEmpty) return;
    final current = await load(teamId);
    final members = await _memberRepository.loadSnapshot(teamId);
    final targets = members.members
        .where((member) => accountIds.contains(member.accountId));
    if (current.myRole == TeamMemberRole.member) {
      throw const TeamManagementException(
          403, 'You do not have permission to remove members');
    }
    if (targets.any((member) => member.role == TeamMemberRole.owner) ||
        (current.myRole == TeamMemberRole.admin &&
            targets.any((member) => member.role == TeamMemberRole.admin))) {
      throw const TeamManagementException(
          403, 'You do not have permission to remove this member');
    }
    final result = await _teamService.kickMember(
      teamId,
      NIMTeamType.typeNormal,
      accountIds,
    );
    _ensureSuccess(result, 'Failed to remove team members');
    _afterWrite(teamId);
  }

  @override
  Future<void> setInviteScope(String teamId, TeamInviteScope scope) async {
    final current = await load(teamId);
    _ensureManager(current);
    await _updateTeam(
        teamId, NIMUpdateTeamInfoParams(inviteMode: inviteScopeToMode(scope)));
  }

  @override
  Future<void> setUpdateInfoScope(String teamId, TeamUpdateScope scope) async {
    final current = await load(teamId);
    _ensureManager(current);
    await _updateTeam(teamId,
        NIMUpdateTeamInfoParams(updateInfoMode: updateInfoScopeToMode(scope)));
  }

  @override
  Future<void> setRequireInviteeConsent(String teamId, bool required) async {
    final current = await load(teamId);
    if (!current.isOwner || !current.capabilities.canConfigureJoinApproval) {
      throw const TeamManagementException(
          403, 'You do not have permission to update this setting');
    }
    await _updateTeam(
        teamId,
        NIMUpdateTeamInfoParams(
            agreeMode: requireConsentToAgreeMode(required)));
  }

  @override
  Future<void> setJoinMode(String teamId, TeamJoinMode mode) async {
    final current = await load(teamId);
    if (!current.isOwner || !current.capabilities.canConfigureJoinMode) {
      throw const TeamManagementException(
          403, 'You do not have permission to update this setting');
    }
    final joinMode = switch (mode) {
      TeamJoinMode.free => NIMTeamJoinMode.joinModeFree,
      TeamJoinMode.approval => NIMTeamJoinMode.joinModeApply,
      TeamJoinMode.forbidden => NIMTeamJoinMode.joinModeInvite,
      TeamJoinMode.unknown => NIMTeamJoinMode.unknown,
    };
    await _updateTeam(teamId, NIMUpdateTeamInfoParams(joinMode: joinMode));
  }

  @override
  Stream<TeamManagementEvent> watchEvents(String teamId) {
    return (_events[teamId] ??=
            StreamController<TeamManagementEvent>.broadcast())
        .stream;
  }

  void _emit(String teamId, TeamManagementEvent event) =>
      _events[teamId]?.add(event);

  void _watchMemberEvents(String teamId) {
    if (_memberSubscriptions.containsKey(teamId)) return;
    _memberSubscriptions[teamId] =
        _memberRepository.watchEvents(teamId).listen((event) {
      if (event.type != TeamManagementEventType.membersChanged) return;
      _cache.remove(teamId);
      _emit(teamId,
          const TeamManagementEvent(TeamManagementEventType.settingsChanged));
    });
  }

  void _invalidate(String teamId, TeamManagementEventType type) {
    _cache.remove(teamId);
    _memberRepository.invalidate(teamId);
    if (type != TeamManagementEventType.settingsChanged) {
      _emit(teamId, TeamManagementEvent(type));
    }
  }

  Future<void> _updateRole(
    String teamId,
    List<String> accountIds,
    NIMTeamMemberRole role,
  ) async {
    final result = await _teamService.updateTeamMemberRole(
      teamId,
      NIMTeamType.typeNormal,
      accountIds,
      role,
    );
    _ensureSuccess(result, 'Failed to update team member roles');
    _afterWrite(teamId);
  }

  Future<void> _updateTeam(
      String teamId, NIMUpdateTeamInfoParams params) async {
    final result = await _teamService.updateTeamInfo(
      teamId,
      NIMTeamType.typeNormal,
      params,
      null,
    );
    _ensureSuccess(result, 'Failed to update team settings');
    _afterWrite(teamId);
  }

  void _afterWrite(String teamId) {
    _cache.remove(teamId);
    _memberRepository.invalidate(teamId);
    if (!_memberSubscriptions.containsKey(teamId)) {
      _emit(teamId,
          const TeamManagementEvent(TeamManagementEventType.settingsChanged));
    }
  }

  Future<TeamMemberRole> _currentRole(
      String teamId, List<TeamMember> members) async {
    final login = await NimCore.instance.loginService.getLoginUser();
    final accountId = login.data;
    if (accountId == null) return TeamMemberRole.unknown;
    for (final member in members) {
      if (member.accountId == accountId) return member.role;
    }
    final result = await _teamService.getTeamMemberListByIds(
      teamId,
      NIMTeamType.typeNormal,
      <String>[accountId],
    );
    if (!result.isSuccess || result.data == null || result.data!.isEmpty) {
      return TeamMemberRole.unknown;
    }
    return _mapRole(result.data!.first.memberRole);
  }

  static TeamMemberRole _mapRole(NIMTeamMemberRole role) => switch (role) {
        NIMTeamMemberRole.memberRoleOwner => TeamMemberRole.owner,
        NIMTeamMemberRole.memberRoleManager => TeamMemberRole.admin,
        NIMTeamMemberRole.memberRoleNormal => TeamMemberRole.member,
      };

  static TeamJoinMode _mapJoinMode(NIMTeamJoinMode mode) => switch (mode) {
        NIMTeamJoinMode.joinModeFree => TeamJoinMode.free,
        NIMTeamJoinMode.joinModeApply => TeamJoinMode.approval,
        NIMTeamJoinMode.joinModeInvite => TeamJoinMode.forbidden,
        NIMTeamJoinMode.unknown => TeamJoinMode.unknown,
      };

  static TeamManagementException _exception(
          NIMResult<dynamic> result, String fallback) =>
      TeamManagementException(result.code, result.errorDetails ?? fallback);

  static void _ensureSuccess(NIMResult<dynamic> result, String fallback) {
    if (!result.isSuccess) {
      throw TeamManagementException(
          result.code, result.errorDetails ?? fallback);
    }
  }

  static void _ensureManager(TeamManagementSnapshot snapshot) {
    if (!snapshot.isManager) {
      throw const TeamManagementException(
          403, 'You do not have permission to update this setting');
    }
  }

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    for (final subscription in _memberSubscriptions.values) {
      await subscription.cancel();
    }
    _memberSubscriptions.clear();
    if (_ownsMemberRepository) {
      await _memberRepository.dispose();
    }
    for (final controller in _events.values) {
      await controller.close();
    }
    _events.clear();
    _cache.clear();
  }
}
