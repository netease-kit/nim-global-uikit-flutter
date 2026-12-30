// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';

import 'merged_forward.dart';

/// Shared limits and eligibility rules for chat multi-selection actions.
///
/// Keeping these rules separate from [ChatPage] makes the domestic-client
/// compatibility rules deterministic and directly testable without needing a
/// router or a live NIM repository.
class ChatSelectionRules {
  static const maxMergedMessages = 100;
  static const maxOneByOneMessages = 10;
  static const maxTargetConversations = 9;
  static const maxMergedDepth = 3;

  static List<ChatMessage> sortByTimestamp(Iterable<ChatMessage> messages) {
    final sorted = messages.toList(growable: false);
    return sorted.toList()..sort((a, b) => a.timestamp.compareTo(b.timestamp));
  }

  static bool canDelete(ChatMessage message) {
    return message.isOutgoing && !message.revoked;
  }

  static bool cannotForwardOneByOne(ChatMessage message) {
    return message.revoked ||
        message.status == ChatMessageStatus.sending ||
        message.status == ChatMessageStatus.failed ||
        message.type == ChatMessageType.audio ||
        message.type == ChatMessageType.call ||
        message.type == ChatMessageType.notification ||
        message.type == ChatMessageType.tip;
  }

  static bool cannotMergeForward(ChatMessage message) {
    return message.revoked ||
        message.status == ChatMessageStatus.sending ||
        message.status == ChatMessageStatus.failed ||
        message.type == ChatMessageType.call ||
        message.type == ChatMessageType.notification ||
        message.type == ChatMessageType.tip ||
        mergedForwardDepth(message) >= maxMergedDepth;
  }

  /// Returns the current merged-forward nesting depth.
  ///
  /// A malformed/empty merged-forward payload is treated as one level so it
  /// cannot bypass the domestic client's depth limit.
  static int mergedForwardDepth(ChatMessage message) {
    if (message.type != ChatMessageType.mergedForward) {
      return 0;
    }
    final parsed = ChatMergedForwardData.fromRaw(message.attachment?.raw);
    return parsed.depth > 0 ? parsed.depth : 1;
  }
}
