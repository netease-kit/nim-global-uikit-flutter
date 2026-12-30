// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// A group member available for @ mentions.
class ChatTeamMember {
  const ChatTeamMember({
    required this.accountId,
    required this.name,
    this.accountName,
    this.avatarUrl,
  });

  final String accountId;

  /// The group nickname, or the account id when the member has none.
  final String name;

  /// The global account name from the user profile, when it was loaded.
  final String? accountName;

  /// The global profile avatar URL, when it was loaded.
  final String? avatarUrl;

  /// The name inserted after `@`.
  ///
  /// Domestic priority for a mention: group nickname > account name > account
  /// id. A friend remark is intentionally not used here (the picker shows it,
  /// the message token does not).
  String get mentionName {
    final nick = name.trim();
    if (nick.isNotEmpty && nick != accountId) {
      return nick;
    }
    final account = accountName?.trim() ?? '';
    if (account.isNotEmpty) {
      return account;
    }
    return accountId;
  }

  /// The label used for the avatar's initials fallback.
  ///
  /// Domestic `getAvatarName`: account name first, then the account id.
  String get avatarLabel {
    final account = accountName?.trim() ?? '';
    return account.isNotEmpty ? account : accountId;
  }
}

/// The current user's role in a group.
enum ChatTeamRole { owner, manager, member, unknown }

/// Loads group members for chat mentions.
abstract interface class ChatTeamMemberRepository {
  Future<List<ChatTeamMember>> loadMembers(String teamId);

  /// Loads one member's group nickname, used to label quoted messages.
  Future<ChatTeamMember?> loadMember(String teamId, String accountId);

  Future<ChatTeamRole> loadMyRole(String teamId, String accountId);

  /// Whether the current account may @ every member in [teamId].
  ///
  /// Mirrors the domestic client: owners and managers always can; otherwise a
  /// group whose `yxAllowAt` extension is `manager` restricts it to them.
  Future<bool> canMentionAll(String teamId, String? accountId);
}

/// NIM-backed [ChatTeamMemberRepository].
class NimChatTeamMemberRepository implements ChatTeamMemberRepository {
  NimChatTeamMemberRepository({
    TeamService? teamService,
    UserService? userService,
  })  : _service = teamService ?? NimCore.instance.teamService,
        _userService = userService ?? NimCore.instance.userService;

  final TeamService _service;
  final UserService _userService;

  @override
  Future<ChatTeamRole> loadMyRole(String teamId, String accountId) async {
    final result = await _service.getTeamMemberListByIds(
      teamId,
      NIMTeamType.typeNormal,
      [accountId],
    );
    if (!result.isSuccess || result.data == null) {
      return ChatTeamRole.unknown;
    }
    if (result.data!.isEmpty) {
      return ChatTeamRole.unknown;
    }
    switch (result.data!.first.memberRole) {
      case NIMTeamMemberRole.memberRoleOwner:
        return ChatTeamRole.owner;
      case NIMTeamMemberRole.memberRoleManager:
        return ChatTeamRole.manager;
      case NIMTeamMemberRole.memberRoleNormal:
        return ChatTeamRole.member;
    }
  }

  @override
  Future<bool> canMentionAll(String teamId, String? accountId) async {
    if (accountId == null || accountId.isEmpty) {
      return false;
    }
    try {
      final role = await loadMyRole(teamId, accountId);
      if (role == ChatTeamRole.owner || role == ChatTeamRole.manager) {
        return true;
      }
    } catch (_) {
      // A role lookup failure falls through to the group setting.
    }
    try {
      final result = await _service.getTeamInfo(teamId, NIMTeamType.typeNormal);
      final extension = result.data?.serverExtension;
      if (extension == null || extension.isEmpty) {
        return true;
      }
      final decoded = jsonDecode(extension);
      if (decoded is Map && decoded['yxAllowAt'] == 'manager') {
        return false;
      }
    } catch (_) {
      // Keep the domestic default (all members may @all).
    }
    return true;
  }

  @override
  Future<List<ChatTeamMember>> loadMembers(String teamId) async {
    // The @ picker needs the whole roster, not just the first page. NIM caps a
    // page at 100 and returns a nextToken for the rest; stop after a sane
    // number of pages so a huge team cannot stall the sheet.
    const maxPages = 10;
    final members = <NIMTeamMember>[];
    String? nextToken;
    for (var page = 0; page < maxPages; page++) {
      final result = await _service.getTeamMemberList(
        teamId,
        NIMTeamType.typeNormal,
        NIMTeamMemberQueryOption(
          roleQueryType: NIMTeamMemberRoleQueryType.memberRoleQueryTypeAll,
          limit: 100,
          nextToken: nextToken,
        ),
      );
      if (!result.isSuccess || result.data == null) {
        if (page == 0) {
          throw ChatException(result.code, result.errorDetails ?? 'NIM error');
        }
        break;
      }
      final pageMembers = result.data!.memberList;
      if (pageMembers != null) {
        members.addAll(pageMembers);
      }
      final token = result.data!.nextToken;
      if (result.data!.finished || token == null || token.isEmpty) {
        break;
      }
      nextToken = token;
    }
    final seen = <String>{};
    final unique = <NIMTeamMember>[];
    for (final member in members) {
      if (seen.add(member.accountId)) {
        unique.add(member);
      }
    }
    // Profile names and avatars are not part of the team member payload, so
    // the roster would otherwise fall back to account ids. Domestic hydrates
    // the same data from the user cache/cloud in batches of 150.
    final profiles = await _loadUserInfos(
      unique.map((member) => member.accountId).toList(growable: false),
    );
    final result = <ChatTeamMember>[];
    for (final member in unique) {
      final profile = profiles[member.accountId];
      result.add(
        ChatTeamMember(
          accountId: member.accountId,
          name: member.teamNick?.trim() ?? '',
          accountName: profile?.name,
          avatarUrl: profile?.avatar,
        ),
      );
    }
    return List<ChatTeamMember>.unmodifiable(result);
  }

  Future<Map<String, NIMUserInfo>> _loadUserInfos(
    List<String> accountIds,
  ) async {
    final result = <String, NIMUserInfo>{};
    if (accountIds.isEmpty) {
      return result;
    }
    void collect(List<NIMUserInfo>? users) {
      for (final user in users ?? const <NIMUserInfo>[]) {
        final accountId = user.accountId;
        if (accountId != null && accountId.isNotEmpty) {
          result[accountId] = user;
        }
      }
    }

    const localChunkSize = 500;
    for (var start = 0; start < accountIds.length; start += localChunkSize) {
      final end = start + localChunkSize < accountIds.length
          ? start + localChunkSize
          : accountIds.length;
      try {
        final local = await _userService.getUserList(
          accountIds.sublist(start, end),
        );
        if (local.isSuccess) {
          collect(local.data);
        }
      } catch (_) {
        // Fall through to the cloud lookup for this chunk.
      }
    }
    // A cached row without a name would still render the account id, so treat
    // it as unresolved and ask the cloud for the profile name.
    final missing = accountIds.where((accountId) {
      final user = result[accountId];
      return user == null || (user.name?.trim().isEmpty ?? true);
    }).toList(growable: false);
    const chunkSize = 150;
    for (var start = 0; start < missing.length; start += chunkSize) {
      final end = start + chunkSize < missing.length
          ? start + chunkSize
          : missing.length;
      try {
        final cloud = await _userService.getUserListFromCloud(
          missing.sublist(start, end),
        );
        if (cloud.isSuccess) {
          collect(cloud.data);
        }
      } catch (_) {
        // A failed chunk keeps the remaining members on their account id.
      }
    }
    return result;
  }

  @override
  Future<ChatTeamMember?> loadMember(String teamId, String accountId) async {
    final result = await _service.getTeamMemberListByIds(
      teamId,
      NIMTeamType.typeNormal,
      [accountId],
    );
    if (!result.isSuccess || result.data == null || result.data!.isEmpty) {
      return null;
    }
    final member = result.data!.first;
    return ChatTeamMember(
      accountId: member.accountId,
      name: member.teamNick?.isNotEmpty == true
          ? member.teamNick!
          : member.accountId,
    );
  }
}
