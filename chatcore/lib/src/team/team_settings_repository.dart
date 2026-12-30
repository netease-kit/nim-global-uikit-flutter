// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';
import 'team_mapper.dart';
import 'team_mark_store.dart';

/// Reads and writes everything the group settings pages need.
///
/// `loadSettings` fans out to the NIM team service, the member list and the
/// local mark store, and folds the result into a single [TeamSettings] so the
/// home page renders from one object.
abstract interface class TeamSettingsRepository {
  Future<TeamSettings> loadSettings(String teamId);

  Stream<TeamSettingsEvent> watchEvents(String teamId);

  Future<String> uploadAvatar(String teamId, String filePath);

  Future<void> updateName(String teamId, String name);
  Future<void> updateAvatar(String teamId, String avatarUrl);
  Future<void> updateIntro(String teamId, String intro);
  Future<void> updateMyNickname(String teamId, String nickname);
  Future<void> setMark(String teamId, String? mark);

  Future<void> setMuteAll(String teamId, bool mute);
  Future<void> setInviteScope(String teamId, TeamInviteScope scope);
  Future<void> setUpdateInfoScope(String teamId, TeamUpdateScope scope);
  Future<void> setRequireInviteeConsent(String teamId, bool required);

  Future<List<TeamMemberBrief>> loadTopMembers(String teamId, {int limit});
  Future<void> inviteMembers(String teamId, List<String> accountIds);

  Future<void> leaveTeam(String teamId);
  Future<void> dismissTeam(String teamId);

  Future<void> dispose();
}

/// A [TeamSettingsRepository] backed by the NIM team service.
class NimTeamSettingsRepository implements TeamSettingsRepository {
  NimTeamSettingsRepository({TeamMarkStore? markStore})
      : _markStore = markStore ?? KeyValueTeamMarkStore(null);

  final TeamMarkStore _markStore;

  static final TeamService _teamService = NimCore.instance.teamService;

  @override
  Future<TeamSettings> loadSettings(String teamId) async {
    final team = await _loadTeam(teamId);
    final accountId = await _currentAccountId();
    final member =
        accountId == null ? null : await _loadMyMember(teamId, accountId);
    final mark = await _markStore.read(teamId);

    return TeamSettings(
      teamId: team.teamId,
      name: team.name,
      kind: parseTeamKind(team.serverExtension),
      myRole: mapTeamRole(member?.memberRole),
      memberCount: team.memberCount,
      inviteScope: mapInviteMode(team.inviteMode),
      updateInfoScope: mapUpdateInfoMode(team.updateInfoMode),
      requireInviteeConsent: mapRequireInviteeConsent(team.agreeMode),
      muteAllMembers: mapMuteAll(team.chatBannedMode),
      muteMode: mapTeamMuteMode(team.chatBannedMode),
      avatarUrl: _emptyToNull(team.avatar),
      intro: _emptyToNull(team.intro),
      myNickname: _emptyToNull(member?.teamNick),
      mark: mark,
    );
  }

  @override
  Stream<TeamSettingsEvent> watchEvents(String teamId) {
    final controller = StreamController<TeamSettingsEvent>.broadcast();
    final subscriptions = <StreamSubscription<dynamic>>[];

    void add(TeamSettingsEventType type, NIMTeam team) {
      if (team.teamId != teamId) return;
      controller.add(TeamSettingsEvent(type, teamId: team.teamId));
    }

    subscriptions.add(
      _teamService.onTeamInfoUpdated.listen(
        (team) => add(TeamSettingsEventType.updated, team),
      ),
    );
    subscriptions.add(
      _teamService.onTeamDismissed.listen(
        (team) => add(TeamSettingsEventType.dismissed, team),
      ),
    );
    subscriptions.add(
      _teamService.onTeamLeft.listen((result) {
        if (result.team.teamId != teamId) return;
        controller.add(
          TeamSettingsEvent(
            result.isKicked
                ? TeamSettingsEventType.selfRemoved
                : TeamSettingsEventType.dismissed,
            teamId: teamId,
          ),
        );
      }),
    );

    controller.onCancel = () {
      for (final subscription in subscriptions) {
        unawaited(subscription.cancel());
      }
      subscriptions.clear();
      return controller.close();
    };
    return controller.stream;
  }

  @override
  Future<String> uploadAvatar(String teamId, String filePath) async {
    final storage = NimCore.instance.storageService;
    final taskResult = await storage.createUploadFileTask(
      NIMUploadFileParams(filePath: filePath),
    );
    final task = taskResult.data;
    if (!taskResult.isSuccess || task == null) {
      throw TeamSettingsException(
        taskResult.code,
        taskResult.errorDetails ?? 'Failed to create the team avatar task',
      );
    }
    final result = await storage.uploadFile(task);
    final url = result.data;
    if (!result.isSuccess || url == null || url.isEmpty) {
      throw TeamSettingsException(
        result.code,
        result.errorDetails ?? 'Failed to upload the team avatar',
      );
    }
    return url;
  }

  @override
  Future<void> updateName(String teamId, String name) async {
    final value = clampTeamText(name, teamNameMaxLength);
    if (value.isEmpty) {
      throw const TeamSettingsException(0, 'Team name cannot be empty');
    }
    await _updateTeamInfo(
      teamId,
      NIMUpdateTeamInfoParams(name: value),
    );
  }

  @override
  Future<void> updateAvatar(String teamId, String avatarUrl) async {
    await _updateTeamInfo(
      teamId,
      NIMUpdateTeamInfoParams(avatar: avatarUrl),
    );
  }

  @override
  Future<void> updateIntro(String teamId, String intro) async {
    final value = clampTeamText(intro, teamIntroMaxLength);
    await _updateTeamInfo(
      teamId,
      NIMUpdateTeamInfoParams(intro: value),
    );
  }

  @override
  Future<void> updateMyNickname(String teamId, String nickname) async {
    final value = clampTeamText(nickname, teamNicknameMaxLength);
    final accountId = await _currentAccountId();
    if (accountId == null) {
      throw const TeamSettingsException(0, 'No signed in account');
    }
    final result = await _teamService.updateTeamMemberNick(
      teamId,
      NIMTeamType.typeNormal,
      accountId,
      value,
    );
    _ensureSuccess(result, 'Failed to update the group nickname');
  }

  @override
  Future<void> setMark(String teamId, String? mark) async {
    final value = mark == null ? null : clampTeamText(mark, teamMarkMaxLength);
    await _markStore.write(teamId, value);
  }

  @override
  Future<void> setMuteAll(String teamId, bool mute) async {
    final result = await _teamService.setTeamChatBannedMode(
      teamId,
      NIMTeamType.typeNormal,
      muteAllToBannedMode(mute),
    );
    _ensureSuccess(result, 'Failed to update the group mute mode');
  }

  @override
  Future<void> setInviteScope(String teamId, TeamInviteScope scope) async {
    await _updateTeamInfo(
      teamId,
      NIMUpdateTeamInfoParams(inviteMode: inviteScopeToMode(scope)),
    );
  }

  @override
  Future<void> setUpdateInfoScope(String teamId, TeamUpdateScope scope) async {
    await _updateTeamInfo(
      teamId,
      NIMUpdateTeamInfoParams(updateInfoMode: updateInfoScopeToMode(scope)),
    );
  }

  @override
  Future<void> setRequireInviteeConsent(String teamId, bool required) async {
    await _updateTeamInfo(
      teamId,
      NIMUpdateTeamInfoParams(agreeMode: requireConsentToAgreeMode(required)),
    );
  }

  @override
  Future<List<TeamMemberBrief>> loadTopMembers(
    String teamId, {
    int limit = 4,
  }) async {
    final result = await _teamService.getTeamMemberList(
      teamId,
      NIMTeamType.typeNormal,
      NIMTeamMemberQueryOption(
        roleQueryType: NIMTeamMemberRoleQueryType.memberRoleQueryTypeAll,
        limit: 100,
      ),
    );
    if (!result.isSuccess || result.data == null) {
      throw TeamSettingsException(
        result.code,
        result.errorDetails ?? 'Failed to load the team members',
      );
    }
    final members = <NIMTeamMember>[
      ...?result.data!.memberList,
    ]..sort(_compareMembers);
    final briefs = <TeamMemberBrief>[];
    for (final member in members) {
      if (briefs.length >= limit) break;
      briefs.add(
        TeamMemberBrief(
          accountId: member.accountId,
          name: _displayName(member),
        ),
      );
    }
    return List<TeamMemberBrief>.unmodifiable(briefs);
  }

  @override
  Future<void> inviteMembers(String teamId, List<String> accountIds) async {
    if (accountIds.isEmpty) return;
    final result = await _teamService.inviteMember(
      teamId,
      NIMTeamType.typeNormal,
      accountIds,
      null,
    );
    _ensureSuccess(result, 'Failed to invite the selected members');
  }

  @override
  Future<void> leaveTeam(String teamId) async {
    final result = await _teamService.leaveTeam(teamId, NIMTeamType.typeNormal);
    _ensureSuccess(result, 'Failed to leave the team');
  }

  @override
  Future<void> dismissTeam(String teamId) async {
    final result =
        await _teamService.dismissTeam(teamId, NIMTeamType.typeNormal);
    _ensureSuccess(result, 'Failed to dismiss the team');
  }

  @override
  Future<void> dispose() async {
    // Every event stream cancels its own subscriptions when its listener goes
    // away, so there is nothing left to release here.
  }

  Future<NIMTeam> _loadTeam(String teamId) async {
    final result = await _teamService.getTeamInfo(
      teamId,
      NIMTeamType.typeNormal,
    );
    if (!result.isSuccess || result.data == null) {
      throw TeamSettingsException(
        result.code,
        result.errorDetails ?? 'Failed to load the team profile',
      );
    }
    return result.data!;
  }

  Future<NIMTeamMember?> _loadMyMember(
    String teamId,
    String accountId,
  ) async {
    final result = await _teamService.getTeamMemberListByIds(
      teamId,
      NIMTeamType.typeNormal,
      <String>[accountId],
    );
    if (!result.isSuccess || result.data == null) {
      throw TeamSettingsException(
        result.code,
        result.errorDetails ?? 'Failed to load the current team member',
      );
    }
    for (final member in result.data!) {
      if (member.accountId == accountId) return member;
    }
    return null;
  }

  Future<void> _updateTeamInfo(
    String teamId,
    NIMUpdateTeamInfoParams params,
  ) async {
    final result = await _teamService.updateTeamInfo(
      teamId,
      NIMTeamType.typeNormal,
      params,
      null,
    );
    _ensureSuccess(result, 'Failed to update the team profile');
  }

  Future<String?> _currentAccountId() async {
    final result = await NimCore.instance.loginService.getLoginUser();
    if (!result.isSuccess || result.data == null) return null;
    final accountId = result.data!;
    return accountId.isEmpty ? null : accountId;
  }

  static int _compareMembers(NIMTeamMember a, NIMTeamMember b) {
    final aOwner = a.memberRole == NIMTeamMemberRole.memberRoleOwner;
    final bOwner = b.memberRole == NIMTeamMemberRole.memberRoleOwner;
    if (aOwner != bOwner) return aOwner ? -1 : 1;
    return a.joinTime.compareTo(b.joinTime);
  }

  static String _displayName(NIMTeamMember member) {
    final nick = member.teamNick?.trim() ?? '';
    return nick.isEmpty ? member.accountId : nick;
  }

  static String? _emptyToNull(String? value) {
    final trimmed = value?.trim() ?? '';
    return trimmed.isEmpty ? null : trimmed;
  }

  static void _ensureSuccess(NIMResult<dynamic> result, String message) {
    if (!result.isSuccess) {
      throw TeamSettingsException(
        result.code,
        result.errorDetails ?? message,
      );
    }
  }
}
