// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'conversation_id.dart';

/// The member count of a group, used to decide whether read receipts are
/// shown. Mirrors the domestic limit of groups under 100 members.
final chatTeamMemberCountProvider =
    FutureProvider.autoDispose.family<int?, String>((ref, teamId) async {
  try {
    final profile =
        await ref.read(teamRepositoryProvider).loadTeamProfile(teamId);
    return profile.memberCount;
  } catch (_) {
    // An unavailable profile must not hide the whole message list.
    return null;
  }
});

/// Identity of one group message sender as rendered in the message list.
///
/// Equality is value-based so Riverpod keeps one cached lookup per member.
class ChatSenderLookup {
  const ChatSenderLookup({required this.teamId, required this.accountId});

  final String teamId;
  final String accountId;

  @override
  bool operator ==(Object other) {
    return other is ChatSenderLookup &&
        other.teamId == teamId &&
        other.accountId == accountId;
  }

  @override
  int get hashCode => Object.hash(teamId, accountId);
}

/// The sender name and avatar shown above a group message.
class ChatSenderIdentity {
  const ChatSenderIdentity({
    required this.name,
    required this.avatarLabel,
    this.avatarUrl,
  });

  /// Display name. Domestic priority: friend remark > group nickname >
  /// account name > account id.
  final String name;

  /// Source for the initials fallback. Domestic uses the account name (without
  /// the remark or group nickname), falling back to the account id.
  final String avatarLabel;

  final String? avatarUrl;
}

/// Resolves a group member's display name and avatar.
///
/// The domestic `nim_chatkit_ui` resolves a message sender with
/// `getUserNickInTeam`/`getUserAvatarInfoInTeam`: the friend remark wins, then
/// the group nickname, then the global account name, and finally the account
/// id. The avatar always comes from the global user profile.
final chatSenderIdentityProvider = FutureProvider.autoDispose
    .family<ChatSenderIdentity, ChatSenderLookup>((ref, lookup) async {
  // Read the providers before the first await; the provider may be disposed
  // while the NIM calls are in flight. A repository may itself be unavailable
  // (for example before NIM is initialised), so guard the reads too.
  FriendRepository? friends;
  ChatTeamMemberRepository? members;
  try {
    friends = ref.read(friendRepositoryProvider);
  } catch (_) {
    // Fall back to the group member nickname.
  }
  try {
    members = ref.read(chatTeamMemberRepositoryProvider);
  } catch (_) {
    // Fall back to the account name.
  }

  FriendProfile? profile;
  if (friends != null) {
    try {
      profile = await friends.loadProfile(lookup.accountId);
    } catch (_) {
      // A missing profile still allows the group nickname to resolve.
    }
  }

  String? teamNick;
  if (members != null) {
    try {
      final member = await members.loadMember(lookup.teamId, lookup.accountId);
      final nick = member?.name.trim() ?? '';
      if (nick.isNotEmpty && nick != lookup.accountId) {
        teamNick = nick;
      }
    } catch (_) {
      // Keep the account name when the member query fails.
    }
  }

  final alias = profile?.alias?.trim() ?? '';
  final name = profile?.name?.trim() ?? '';
  return ChatSenderIdentity(
    name: alias.isNotEmpty
        ? alias
        : teamNick ?? (name.isNotEmpty ? name : lookup.accountId),
    avatarLabel: name.isNotEmpty ? name : lookup.accountId,
    avatarUrl: profile?.avatarUrl,
  );
});

/// Identity lookup for a message row in search and pinned-list pages.
class ChatMessageSenderLookup {
  const ChatMessageSenderLookup({
    required this.conversationId,
    required this.accountId,
  });

  final String conversationId;
  final String accountId;

  @override
  bool operator ==(Object other) {
    return other is ChatMessageSenderLookup &&
        other.conversationId == conversationId &&
        other.accountId == accountId;
  }

  @override
  int get hashCode => Object.hash(conversationId, accountId);
}

/// Resolves the display name and avatar for any message sender.
///
/// Group chats reuse [chatSenderIdentityProvider]. Direct chats resolve the
/// peer (or the current user) from the friend/user profile cache.
final chatMessageSenderProvider = FutureProvider.autoDispose
    .family<ChatSenderIdentity, ChatMessageSenderLookup>((ref, lookup) async {
  if (conversationIsTeam(lookup.conversationId, null)) {
    return ref.watch(
      chatSenderIdentityProvider(
        ChatSenderLookup(
          teamId: conversationTargetId(lookup.conversationId),
          accountId: lookup.accountId,
        ),
      ).future,
    );
  }

  final current = ref.read(currentAccountIdProvider);
  final isSelf = current != null && current == lookup.accountId;
  FriendProfile? profile;
  if (isSelf) {
    try {
      profile = await ref
          .read(userProfileRepositoryProvider)
          .loadUserProfile(lookup.accountId);
    } catch (_) {
      // Fall back to the account id.
    }
  } else {
    try {
      profile = await ref
          .read(friendRepositoryProvider)
          .loadProfile(lookup.accountId);
    } catch (_) {
      try {
        profile = await ref
            .read(userProfileRepositoryProvider)
            .loadUserProfile(lookup.accountId);
      } catch (_) {
        // Fall back to the account id.
      }
    }
  }

  final alias = profile?.alias?.trim() ?? '';
  final name = profile?.name?.trim() ?? '';
  final display = alias.isNotEmpty
      ? alias
      : name.isNotEmpty
          ? name
          : lookup.accountId;
  return ChatSenderIdentity(
    name: display,
    avatarLabel: name.isNotEmpty ? name : lookup.accountId,
    avatarUrl: profile?.avatarUrl,
  );
});
