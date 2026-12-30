// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// Pure NIM to view-model mapping.
///
/// Kept separate from [NimTeamSettingsRepository] so the conservative
/// `unknown` handling can be unit tested without booting the SDK.
TeamRole mapTeamRole(NIMTeamMemberRole? role) {
  switch (role) {
    case NIMTeamMemberRole.memberRoleOwner:
      return TeamRole.owner;
    case NIMTeamMemberRole.memberRoleManager:
      return TeamRole.admin;
    case NIMTeamMemberRole.memberRoleNormal:
    case null:
      return TeamRole.member;
  }
}

/// Maps the team returned by `applyJoinTeam` to the join result.
///
/// Mirrors the domestic client: only a free-join team makes the account a
/// member immediately. Every other join mode (and a missing team payload) is
/// treated as a submitted application waiting for approval.
TeamJoinOutcome mapTeamJoinOutcome(NIMTeam? team) {
  if (team?.joinMode == NIMTeamJoinMode.joinModeFree) {
    return TeamJoinOutcome.joined;
  }
  return TeamJoinOutcome.requested;
}

TeamInviteScope mapInviteMode(NIMTeamInviteMode mode) {
  return mode == NIMTeamInviteMode.inviteModeAll
      ? TeamInviteScope.everyone
      : TeamInviteScope.admins;
}

TeamUpdateScope mapUpdateInfoMode(NIMTeamUpdateInfoMode mode) {
  return mode == NIMTeamUpdateInfoMode.updateInfoModeAll
      ? TeamUpdateScope.everyone
      : TeamUpdateScope.admins;
}

/// `unknown` (-1) is never an explicit opt-out, so the consent requirement
/// stays on unless NIM says otherwise.
bool mapRequireInviteeConsent(NIMTeamAgreeMode mode) {
  return mode != NIMTeamAgreeMode.agreeModeNoAuth;
}

/// Both muted modes render the switch as on. `chatBannedModeBannedAll` can only
/// be set through the server API, so the client never writes it back.
bool mapMuteAll(NIMTeamChatBannedMode mode) {
  return mode == NIMTeamChatBannedMode.chatBannedModeBannedNormal ||
      mode == NIMTeamChatBannedMode.chatBannedModeBannedAll;
}

/// Maps the exact NIM ban mode so the chat input can tell "normal members
/// only" from "everyone".
TeamMuteMode mapTeamMuteMode(NIMTeamChatBannedMode mode) {
  switch (mode) {
    case NIMTeamChatBannedMode.chatBannedModeBannedNormal:
      return TeamMuteMode.normalMembers;
    case NIMTeamChatBannedMode.chatBannedModeBannedAll:
      return TeamMuteMode.allMembers;
    case NIMTeamChatBannedMode.chatBannedModeNone:
    case NIMTeamChatBannedMode.unknown:
      return TeamMuteMode.none;
  }
}

/// The write side of [mapMuteAll]: the client can only mute normal members.
NIMTeamChatBannedMode muteAllToBannedMode(bool mute) {
  return mute
      ? NIMTeamChatBannedMode.chatBannedModeBannedNormal
      : NIMTeamChatBannedMode.chatBannedModeNone;
}

NIMTeamInviteMode inviteScopeToMode(TeamInviteScope scope) {
  return scope == TeamInviteScope.everyone
      ? NIMTeamInviteMode.inviteModeAll
      : NIMTeamInviteMode.inviteModeManager;
}

NIMTeamUpdateInfoMode updateInfoScopeToMode(TeamUpdateScope scope) {
  return scope == TeamUpdateScope.everyone
      ? NIMTeamUpdateInfoMode.updateInfoModeAll
      : NIMTeamUpdateInfoMode.updateInfoModeManager;
}

NIMTeamAgreeMode requireConsentToAgreeMode(bool required) {
  return required
      ? NIMTeamAgreeMode.agreeModeAuth
      : NIMTeamAgreeMode.agreeModeNoAuth;
}
