// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'models.dart';

/// A role in an advanced group.
enum TeamMemberRole {
  owner,
  admin,
  member,
  unknown,
}

extension TeamMemberRoleX on TeamMemberRole {
  bool get isManager =>
      this == TeamMemberRole.owner || this == TeamMemberRole.admin;

  int get sortOrder => switch (this) {
        TeamMemberRole.owner => 0,
        TeamMemberRole.admin => 1,
        TeamMemberRole.member => 2,
        TeamMemberRole.unknown => 3,
      };
}

/// The server-provided join policy.
enum TeamJoinMode {
  free,
  approval,
  forbidden,
  unknown,
}

/// A host capability gate. The server group configuration is applied on top of
/// this value by [TeamManagementRepository].
class TeamCapabilityConfig {
  const TeamCapabilityConfig({
    this.enableAtMessage = true,
    this.enableTopMessage = true,
    this.enableTeamJoinAgreeModelAuth = true,
    this.enableJoinMode = true,
    this.maxTeamManagers = 10,
  });

  final bool enableAtMessage;
  final bool enableTopMessage;
  final bool enableTeamJoinAgreeModelAuth;
  final bool enableJoinMode;
  final int maxTeamManagers;
}

/// Effective feature visibility after host and server gates are combined.
class EffectiveTeamCapabilities {
  const EffectiveTeamCapabilities({
    required this.canMentionAll,
    required this.canUseTopMessage,
    required this.canConfigureJoinApproval,
    required this.canConfigureJoinMode,
    required this.joinMode,
  });

  final bool canMentionAll;
  final bool canUseTopMessage;
  final bool canConfigureJoinApproval;
  final bool canConfigureJoinMode;
  final TeamJoinMode joinMode;
}

/// A stable member model exposed to UI packages.
class TeamMember {
  const TeamMember({
    required this.teamId,
    required this.accountId,
    required this.role,
    required this.teamNick,
    required this.title,
    this.alias,
    this.name,
    this.avatarUrl,
    this.profileResolved = false,
    this.joinTime = 0,
  });

  final String teamId;
  final String accountId;
  final TeamMemberRole role;
  final String teamNick;
  final String title;
  final String? alias;
  final String? name;
  final String? avatarUrl;
  final bool profileResolved;
  final int joinTime;

  String get searchText => <String?>[
        alias,
        teamNick,
        name,
        accountId,
      ]
          .whereType<String>()
          .where((value) => value.trim().isNotEmpty)
          .join('\u0000');

  bool matches(String query) {
    final needle = query.trim().toLowerCase();
    if (needle.isEmpty) return true;
    return searchText.toLowerCase().contains(needle);
  }
}

/// One paged role segment. The repository loads owner, admins and members
/// separately so the display order remains stable across pages.
class TeamMemberPage {
  const TeamMemberPage({
    required this.teamId,
    required this.segment,
    required this.members,
    required this.hasMore,
    this.nextToken,
  });

  final String teamId;
  final TeamMemberRole segment;
  final List<TeamMember> members;
  final bool hasMore;
  final String? nextToken;
}

/// A complete in-memory member snapshot used by search and pickers.
class TeamMemberSnapshot {
  const TeamMemberSnapshot({
    required this.teamId,
    required this.members,
    required this.profileComplete,
    required this.generatedAt,
  });

  final String teamId;
  final List<TeamMember> members;
  final bool profileComplete;
  final DateTime generatedAt;
}

/// The aggregate used by the group-management page.
class TeamManagementSnapshot {
  const TeamManagementSnapshot({
    required this.teamId,
    required this.kind,
    required this.myRole,
    required this.memberCount,
    required this.managerAccountIds,
    required this.managerLimit,
    required this.inviteScope,
    required this.updateInfoScope,
    required this.requireInviteeConsent,
    required this.capabilities,
  });

  final String teamId;
  final TeamKind kind;
  final TeamMemberRole myRole;
  final int memberCount;
  final List<String> managerAccountIds;
  final int managerLimit;
  final TeamInviteScope inviteScope;
  final TeamUpdateScope updateInfoScope;
  final bool requireInviteeConsent;
  final EffectiveTeamCapabilities capabilities;

  bool get isOwner => myRole == TeamMemberRole.owner;
  bool get isManager => myRole.isManager;
  bool get canEditInviteScope => isManager;
  bool get canEditUpdateInfoScope => isManager;
  bool get canEditJoinSettings => isOwner;
  bool get canManageManagers => isOwner;

  TeamManagementSnapshot copyWith({
    TeamMemberRole? myRole,
    int? memberCount,
    List<String>? managerAccountIds,
    int? managerLimit,
    TeamInviteScope? inviteScope,
    TeamUpdateScope? updateInfoScope,
    bool? requireInviteeConsent,
    EffectiveTeamCapabilities? capabilities,
  }) {
    return TeamManagementSnapshot(
      teamId: teamId,
      kind: kind,
      myRole: myRole ?? this.myRole,
      memberCount: memberCount ?? this.memberCount,
      managerAccountIds: managerAccountIds ?? this.managerAccountIds,
      managerLimit: managerLimit ?? this.managerLimit,
      inviteScope: inviteScope ?? this.inviteScope,
      updateInfoScope: updateInfoScope ?? this.updateInfoScope,
      requireInviteeConsent:
          requireInviteeConsent ?? this.requireInviteeConsent,
      capabilities: capabilities ?? this.capabilities,
    );
  }
}

enum TeamManagementEventType {
  membersChanged,
  settingsChanged,
  dismissed,
  selfRemoved,
}

class TeamManagementEvent {
  const TeamManagementEvent(this.type, {this.accountIds = const <String>[]});

  final TeamManagementEventType type;
  final List<String> accountIds;
}

class TeamManagementException implements Exception {
  const TeamManagementException(this.code, this.message);

  final int code;
  final String message;

  @override
  String toString() => 'TeamManagementException($code): $message';
}
