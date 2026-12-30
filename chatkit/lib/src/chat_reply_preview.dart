// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'conversation_id.dart';

/// Identity of one quoted message as rendered in a chat bubble.
///
/// Equality is value-based so Riverpod keeps a single cached lookup while the
/// same reply stays on screen.
class ChatReplyLookup {
  const ChatReplyLookup({
    required this.conversationId,
    required this.messageId,
    required this.senderId,
    required this.isGroup,
  });

  final String conversationId;
  final String messageId;
  final String senderId;
  final bool isGroup;

  @override
  bool operator ==(Object other) {
    return other is ChatReplyLookup &&
        other.conversationId == conversationId &&
        other.messageId == messageId &&
        other.senderId == senderId &&
        other.isGroup == isGroup;
  }

  @override
  int get hashCode => Object.hash(conversationId, messageId, senderId, isGroup);
}

/// Everything the quote block needs besides the localized message brief.
class ChatReplyPreview {
  const ChatReplyPreview({
    this.quoted,
    this.displayName = '',
    this.isSelf = false,
  });

  /// The quoted message, or null when it was deleted or cannot be loaded.
  final ChatMessage? quoted;

  /// Sender display name: group nickname, friend remark, or nickname.
  final String displayName;

  /// Whether the quoted message was sent by the current account.
  final bool isSelf;
}

/// Loads the quoted message and resolves its sender display name.
///
/// NIM replies only carry identifiers, so the chat page has to fetch the
/// original message and turn the account id into a readable name. The result is
/// cached per quoted message while the bubble is mounted.
final chatReplyPreviewProvider = FutureProvider.autoDispose
    .family<ChatReplyPreview, ChatReplyLookup>((ref, lookup) async {
  // Read providers before the first await; the provider may be disposed while
  // the NIM calls are in flight, and `ref` must not be used afterwards.
  final messages = ref.read(chatMessageRepositoryProvider);
  final accountId = ref.read(currentAccountIdProvider);

  ChatMessage? quoted;
  if (lookup.messageId.isNotEmpty) {
    try {
      quoted = await messages.loadMessage(lookup.messageId);
    } catch (_) {
      quoted = null;
    }
  }

  final senderId = (quoted?.senderId.isNotEmpty ?? false)
      ? quoted!.senderId
      : lookup.senderId;
  final isSelf = quoted?.isOutgoing == true ||
      (accountId != null && accountId.isNotEmpty && senderId == accountId);

  var displayName = quoted?.senderName?.trim() ?? '';
  if (!isSelf && displayName.isEmpty && senderId.isNotEmpty) {
    displayName = await _resolveDisplayName(ref, lookup, senderId);
  }

  return ChatReplyPreview(
    quoted: quoted,
    displayName: displayName,
    isSelf: isSelf,
  );
});

Future<String> _resolveDisplayName(
  Ref ref,
  ChatReplyLookup lookup,
  String senderId,
) async {
  // Read providers before the first await so disposal cannot invalidate them.
  // A repository may itself be unavailable (for example before NIM is
  // initialised), so guard the reads too.
  FriendRepository? friends;
  ChatTeamMemberRepository? members;
  try {
    friends = ref.read(friendRepositoryProvider);
  } catch (_) {
    // Fall back to the group nickname.
  }
  if (lookup.isGroup) {
    try {
      members = ref.read(chatTeamMemberRepositoryProvider);
    } catch (_) {
      // Fall back to the account name.
    }
  }

  FriendProfile? profile;
  if (friends != null) {
    try {
      profile = await friends.loadProfile(senderId);
    } catch (_) {
      // A missing profile still allows the group nickname to resolve.
    }
  }

  // Domestic priority: friend remark > group nickname > account name > id.
  final alias = profile?.alias?.trim() ?? '';
  if (alias.isNotEmpty) {
    return alias;
  }
  if (members != null) {
    try {
      final member = await members.loadMember(
        conversationTargetId(lookup.conversationId),
        senderId,
      );
      final nick = member?.name.trim() ?? '';
      if (nick.isNotEmpty && nick != senderId) {
        return nick;
      }
    } catch (_) {
      // Fall through to the account name.
    }
  }
  final name = profile?.name?.trim() ?? '';
  if (name.isNotEmpty) {
    return name;
  }
  return senderId;
}
