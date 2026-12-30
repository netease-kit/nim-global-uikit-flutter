// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';

import 'package:nim_core_v2/nim_core.dart';

import '../team/models.dart';
import 'models.dart';

/// Creates discussion and advanced groups.
abstract interface class GroupCreationService {
  Future<GroupCreationResult> createGroup({
    required GroupKind kind,
    required List<String> memberIds,
    String? name,
    String? avatarFilePath,
    GroupCreationOptions options = const GroupCreationOptions(),
  });
}

/// A [GroupCreationService] backed by the NIM team service.
class NimGroupCreationService implements GroupCreationService {
  NimGroupCreationService({
    TeamService? teamService,
    StorageService? storageService,
    ConversationIdUtil? conversationIdUtil,
  })  : _teamService = teamService ?? NimCore.instance.teamService,
        _storageService = storageService ?? NimCore.instance.storageService,
        _conversationIdUtil =
            conversationIdUtil ?? NimCore.instance.conversationIdUtil;

  final TeamService _teamService;
  final StorageService _storageService;
  final ConversationIdUtil _conversationIdUtil;

  @override
  Future<GroupCreationResult> createGroup({
    required GroupKind kind,
    required List<String> memberIds,
    String? name,
    String? avatarFilePath,
    GroupCreationOptions options = const GroupCreationOptions(),
  }) async {
    final defaults = _defaultsFor(kind);
    final avatarUrl = await _uploadAvatar(avatarFilePath);
    final result = await _teamService.createTeam(
      NIMCreateTeamParams(
        name: clampTeamText(name ?? options.name ?? 'Group', teamNameMaxLength),
        teamType: NIMTeamType.typeNormal,
        memberLimit: options.memberLimit,
        avatar: avatarUrl,
        // NIM has no discussion-group team type, so the extension carries the
        // marker the settings pages use to decide which rows to show.
        serverExtension: kind == GroupKind.discussion
            ? jsonEncode(<String, bool>{discussionGroupMarker: true})
            : null,
        joinMode: _joinMode(options.joinMode ?? defaults.$1),
        agreeMode: _agreeMode(options.agreeMode ?? defaults.$2),
        inviteMode: _inviteMode(options.inviteMode ?? defaults.$3),
      ),
      // NIM adds the creator to the new team as the owner; the invitee list
      // only contains the other selected members.
      memberIds,
      null,
      null,
    );
    if (!result.isSuccess || result.data?.team?.teamId == null) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to create the group',
      );
    }
    final teamId = result.data!.team!.teamId;
    final conversation = await _conversationIdUtil.teamConversationId(teamId);
    final conversationId = conversation.data;
    if (conversationId == null || conversationId.isEmpty) {
      throw ContactException(
        conversation.code,
        conversation.errorDetails ?? 'Failed to resolve the team conversation',
      );
    }
    return GroupCreationResult(
      teamId: teamId,
      conversationId: conversationId,
    );
  }

  Future<String?> _uploadAvatar(String? filePath) async {
    if (filePath == null || filePath.isEmpty) {
      return null;
    }
    final storage = _storageService;
    final taskResult = await storage.createUploadFileTask(
      NIMUploadFileParams(filePath: filePath),
    );
    final task = taskResult.data;
    if (!taskResult.isSuccess || task == null) {
      throw ContactException(
        taskResult.code,
        taskResult.errorDetails ?? 'Failed to create the group avatar task',
      );
    }
    final result = await storage.uploadFile(task);
    final url = result.data;
    if (!result.isSuccess || url == null || url.isEmpty) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to upload the group avatar',
      );
    }
    return url;
  }

  (GroupJoinMode, GroupAgreeMode, GroupInviteMode) _defaultsFor(
      GroupKind kind) {
    return switch (kind) {
      GroupKind.discussion => (
          GroupJoinMode.free,
          GroupAgreeMode.noAuth,
          GroupInviteMode.all,
        ),
      // The members picked while creating a group should join immediately.
      // With `agreeModeAuth` NIM only sends invitations, so a freshly created
      // advanced group would contain just the creator.
      GroupKind.advanced => (
          GroupJoinMode.apply,
          GroupAgreeMode.noAuth,
          GroupInviteMode.all,
        ),
    };
  }

  NIMTeamJoinMode _joinMode(GroupJoinMode mode) {
    return switch (mode) {
      GroupJoinMode.free => NIMTeamJoinMode.joinModeFree,
      GroupJoinMode.apply => NIMTeamJoinMode.joinModeApply,
      GroupJoinMode.invite => NIMTeamJoinMode.joinModeInvite,
    };
  }

  NIMTeamAgreeMode _agreeMode(GroupAgreeMode mode) {
    return switch (mode) {
      GroupAgreeMode.auth => NIMTeamAgreeMode.agreeModeAuth,
      GroupAgreeMode.noAuth => NIMTeamAgreeMode.agreeModeNoAuth,
    };
  }

  NIMTeamInviteMode _inviteMode(GroupInviteMode mode) {
    return switch (mode) {
      GroupInviteMode.manager => NIMTeamInviteMode.inviteModeManager,
      GroupInviteMode.all => NIMTeamInviteMode.inviteModeAll,
    };
  }
}
