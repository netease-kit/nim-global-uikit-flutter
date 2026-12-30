// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// Converts NIM contact models into UI Kit models.
abstract final class FriendMapper {
  /// Converts a NIM friend into a [FriendSummary].
  static FriendSummary summary(NIMFriend friend) {
    final profile = friend.userProfile;
    final alias = _emptyToNull(friend.alias);
    return FriendSummary(
      accountId: friend.accountId,
      title: _title(alias, profile?.name, friend.accountId),
      alias: alias,
      avatarUrl: _emptyToNull(profile?.avatar),
    );
  }

  /// Converts NIM friend and user data into a [FriendProfile].
  static FriendProfile profile({
    required String accountId,
    required NIMUserInfo? user,
    NIMFriend? friend,
    bool isBlocked = false,
  }) {
    return FriendProfile(
      accountId: accountId,
      alias: _emptyToNull(friend?.alias),
      name: _emptyToNull(user?.name),
      avatarUrl: _emptyToNull(user?.avatar),
      birthday: _emptyToNull(user?.birthday),
      mobile: _emptyToNull(user?.mobile),
      email: _emptyToNull(user?.email),
      signature: _emptyToNull(user?.sign),
      isFriend: friend != null,
      isBlocked: isBlocked,
    );
  }

  static String _title(String? alias, String? name, String accountId) {
    if (alias != null && alias.trim().isNotEmpty) {
      return alias;
    }
    if (name != null && name.trim().isNotEmpty) {
      return name;
    }
    return accountId;
  }

  static String? _emptyToNull(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }
}

/// Converts NIM team models into UI Kit models.
abstract final class TeamMapper {
  /// Converts a NIM team into a [TeamSummary].
  static TeamSummary summary(NIMTeam team) {
    return TeamSummary(
      teamId: team.teamId,
      name: team.name,
      avatarUrl: _emptyToNull(team.avatar),
    );
  }

  /// Converts a NIM team into a [TeamProfile].
  static TeamProfile profile(NIMTeam team, {required bool isJoined}) {
    return TeamProfile(
      teamId: team.teamId,
      name: team.name,
      avatarUrl: _emptyToNull(team.avatar),
      intro: _emptyToNull(team.intro),
      ownerAccountId: _emptyToNull(team.ownerAccountId),
      memberCount: team.memberCount,
      isValid: team.isTeamEffective,
      isJoined: isJoined,
    );
  }

  static String? _emptyToNull(String? value) {
    if (value == null || value.isEmpty) {
      return null;
    }
    return value;
  }
}

/// Converts NIM verification models into UI Kit models.
abstract final class VerificationMapper {
  /// Converts a friend application.
  static VerificationItem friendApplication(
      NIMFriendAddApplication application) {
    final status = switch (application.status) {
      NIMFriendAddApplicationStatus.nimFriendAddApplicationStatusInit =>
        VerificationStatus.pending,
      NIMFriendAddApplicationStatus.nimFriendAddApplicationStatusAgreed =>
        VerificationStatus.accepted,
      NIMFriendAddApplicationStatus.nimFriendAddApplicationStatusRejected =>
        VerificationStatus.rejected,
      NIMFriendAddApplicationStatus.nimFriendAddApplicationStatusExpired =>
        VerificationStatus.expired,
      NIMFriendAddApplicationStatus.nimFriendAddApplicationStatusDirectAdd =>
        VerificationStatus.accepted,
      null => VerificationStatus.pending,
    };
    final accountId = application.applicantAccountId ?? '';
    return VerificationItem(
      id: application.serverId ?? accountId,
      tab: VerificationTab.friend,
      targetId: accountId,
      title: accountId,
      avatarUrl: null,
      postscript: application.postscript,
      status: status,
      unread: application.read == false,
      timestamp: application.timestamp,
    );
  }

  /// Converts a team join application.
  static VerificationItem teamApplication(
    NIMTeamJoinActionInfo application, {
    String? teamName,
    String? teamAvatar,
  }) {
    final status = switch (application.actionStatus) {
      NIMTeamJoinActionStatus.joinActionStatusInit =>
        VerificationStatus.pending,
      NIMTeamJoinActionStatus.joinActionStatusAgreed =>
        VerificationStatus.accepted,
      NIMTeamJoinActionStatus.joinActionStatusRejected =>
        VerificationStatus.rejected,
      NIMTeamJoinActionStatus.joinActionStatusExpired =>
        VerificationStatus.expired,
    };
    final action = switch (application.actionType) {
      NIMTeamJoinActionType.joinActionTypeInvitation =>
        TeamVerificationAction.invitation,
      NIMTeamJoinActionType.joinActionTypeRejectApplication =>
        TeamVerificationAction.rejectApplication,
      NIMTeamJoinActionType.joinActionTypeRejectInvitation =>
        TeamVerificationAction.rejectInvitation,
      _ => TeamVerificationAction.application,
    };
    return VerificationItem(
      id: '${application.teamId}:${application.timestamp ?? application.serverId ?? ''}',
      tab: VerificationTab.team,
      targetId: application.teamId,
      title: teamName ?? application.teamId,
      avatarUrl: teamAvatar,
      postscript: application.postscript,
      status: status,
      unread: application.read == false,
      timestamp: application.timestamp,
      teamAction: action,
    );
  }
}
