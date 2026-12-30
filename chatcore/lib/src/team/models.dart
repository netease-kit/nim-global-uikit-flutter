// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';

/// Whether a team is a discussion group or an advanced group.
enum TeamKind {
  discussion,
  advanced;

  bool get supportsIntro => this == TeamKind.advanced;
  bool get supportsNickname => this == TeamKind.advanced;
}

/// The `serverExtension` key the client writes on discussion groups.
///
/// NIM has no dedicated team type for a discussion group: both kinds are
/// created as `NIMTeamType.typeNormal`. The customer extension is therefore the
/// only reliable marker, and it matches the domestic client's convention so a
/// team created by either client is read the same way.
const String discussionGroupMarker = 'im_ui_kit_group';

/// Resolves the team kind from a team's `serverExtension`.
///
/// Unmarked or malformed extensions are treated as advanced groups so teams
/// created before the marker existed keep working.
TeamKind parseTeamKind(String? serverExtension) {
  final extension = serverExtension?.trim() ?? '';
  if (extension.isEmpty) return TeamKind.advanced;
  if (extension == discussionGroupMarker) return TeamKind.discussion;
  try {
    final decoded = jsonDecode(extension);
    if (decoded is Map && decoded[discussionGroupMarker] == true) {
      return TeamKind.discussion;
    }
  } catch (_) {
    // A malformed extension is not a discussion marker.
  }
  return TeamKind.advanced;
}

/// The current user's role inside a team.
enum TeamRole {
  owner,
  admin,
  member;

  bool get isOwner => this == TeamRole.owner;
  bool get isManager => this == TeamRole.owner || this == TeamRole.admin;
}

/// The group-wide mute mode reported by NIM.
enum TeamMuteMode {
  /// Nobody is muted.
  none,

  /// Normal members are muted; the owner and managers can still speak.
  normalMembers,

  /// Everyone, including the owner and managers, is muted.
  allMembers,
}

/// Who is allowed to invite new members.
enum TeamInviteScope { everyone, admins }

/// Who is allowed to edit the team profile.
enum TeamUpdateScope { admins, everyone }

/// The kind of team event the settings pages care about.
enum TeamSettingsEventType { updated, dismissed, selfRemoved }

/// A field that a sub page can hand back to the settings home page.
enum TeamField {
  name,
  avatar,
  intro,
  myNickname,
  mark,
  inviteScope,
  updateInfoScope,
  requireConsent,
  muteAll,
}

const int teamNameMaxLength = 30;
const int teamIntroMaxLength = 100;
const int teamNicknameMaxLength = 30;
const int teamMarkMaxLength = 30;

/// NIM `teamNotExist`: the team has been dismissed or the account lost access.
const int teamNotExistCode = 803;

/// NIM `teamMemberNotExist`: the current account is no longer in the team.
const int teamMemberNotExistCode = 804;

/// NIM `alreadyInTeam`: the account is already a member of the team.
const int teamAlreadyJoinedCode = 109311;

/// The outcome of asking to join a team.
enum TeamJoinOutcome {
  /// The account has become a member immediately (free join or already in the
  /// team), so the UI can open the group chat.
  joined,

  /// The request was submitted and is waiting for the group owner/manager to
  /// approve it.
  requested,
}

/// Maximum number of members a team may hold. Mirrors the contact selector cap
/// used by OMIM-74109 so the invite entry and the selector agree.
const int teamMemberLimit = 200;

/// Trims [value] and cuts it to at most [maxLength] runes.
///
/// NIM silently truncates over-long profile fields, so the repository clamps
/// first and lets the pages refresh from the value that was actually saved.
String clampTeamText(String value, int maxLength) {
  final trimmed = value.trim();
  final runes = trimmed.runes.toList(growable: false);
  if (runes.length <= maxLength) return trimmed;
  return String.fromCharCodes(runes.take(maxLength));
}

/// The aggregated view model rendered by the group settings home page.
class TeamSettings {
  const TeamSettings({
    required this.teamId,
    required this.name,
    required this.kind,
    required this.myRole,
    required this.memberCount,
    required this.inviteScope,
    required this.updateInfoScope,
    required this.requireInviteeConsent,
    required this.muteAllMembers,
    TeamMuteMode? muteMode,
    this.avatarUrl,
    this.intro,
    this.myNickname,
    this.mark,
  }) : muteMode = muteMode ??
            (muteAllMembers ? TeamMuteMode.normalMembers : TeamMuteMode.none);

  final String teamId;
  final String name;
  final TeamKind kind;
  final TeamRole myRole;
  final int memberCount;
  final TeamInviteScope inviteScope;
  final TeamUpdateScope updateInfoScope;
  final bool requireInviteeConsent;
  final bool muteAllMembers;

  /// The exact mute mode. [muteAllMembers] is the switch state and the two
  /// muted modes share the same "on" rendering.
  final TeamMuteMode muteMode;
  final String? avatarUrl;
  final String? intro;
  final String? myNickname;
  final String? mark;

  bool get isOwner => myRole.isOwner;
  bool get isManager => myRole.isManager;
  bool get supportsIntro => kind.supportsIntro;
  bool get supportsNickname => kind.supportsNickname;

  /// Profile editing right, aligned with the platform `hasUpdatePrivilege`.
  bool get canUpdateInfo =>
      updateInfoScope == TeamUpdateScope.everyone || isManager;

  /// Invite right, aligned with the platform invite privilege.
  bool get canInvite => inviteScope == TeamInviteScope.everyone || isManager;

  /// Only the owner may open the permission page.
  bool get canManagePermission => isOwner;

  /// Only the owner may toggle the group-wide mute.
  bool get canMuteAll => isOwner;

  /// Whether the current account is blocked from sending to the group.
  ///
  /// Mirrors the domestic client: `bannedNormal` blocks normal members only,
  /// while `bannedAll` blocks everyone.
  bool get isMutedForMe {
    switch (muteMode) {
      case TeamMuteMode.none:
        return false;
      case TeamMuteMode.normalMembers:
        return myRole == TeamRole.member;
      case TeamMuteMode.allMembers:
        return true;
    }
  }

  /// `true` when the team still has room for at least one more member.
  bool get canAddMembers => memberCount < teamMemberLimit;

  TeamSettings copyWith({String? mark, TeamMuteMode? muteMode}) {
    return TeamSettings(
      teamId: teamId,
      name: name,
      kind: kind,
      myRole: myRole,
      memberCount: memberCount,
      inviteScope: inviteScope,
      updateInfoScope: updateInfoScope,
      requireInviteeConsent: requireInviteeConsent,
      muteAllMembers: muteAllMembers,
      muteMode: muteMode ?? this.muteMode,
      avatarUrl: avatarUrl,
      intro: intro,
      myNickname: myNickname,
      mark: mark,
    );
  }
}

/// A lightweight member used by the avatar strip.
class TeamMemberBrief {
  const TeamMemberBrief({
    required this.accountId,
    required this.name,
    this.avatarUrl,
  });

  final String accountId;
  final String name;
  final String? avatarUrl;
}

/// The result a sub page hands back to the page that pushed it.
class TeamSettingsChange {
  const TeamSettingsChange(this.field, this.value);

  final TeamField field;
  final Object? value;
}

/// A team-level event the settings pages listen to.
class TeamSettingsEvent {
  const TeamSettingsEvent(this.type, {this.teamId});

  final TeamSettingsEventType type;
  final String? teamId;
}

/// Raised when a team settings read or write fails.
class TeamSettingsException implements Exception {
  const TeamSettingsException(this.code, this.message);

  final int code;
  final String message;

  @override
  String toString() => 'TeamSettingsException($code): $message';
}
