// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nim_core_v2/nim_core.dart';

/// Resolves conversation IDs without exposing NIM types to UI packages.
abstract interface class ConversationIdService {
  Future<String?> p2pConversationId(String accountId);

  Future<String?> teamConversationId(String teamId);
}

/// A [ConversationIdService] backed by NIM.
class NimConversationIdService implements ConversationIdService {
  @override
  Future<String?> teamConversationId(String teamId) async {
    final result = await NimCore.instance.conversationIdUtil.teamConversationId(
      teamId,
    );
    return result.isSuccess ? result.data : null;
  }

  @override
  Future<String?> p2pConversationId(String accountId) async {
    final result = await NimCore.instance.conversationIdUtil.p2pConversationId(
      accountId,
    );
    return result.isSuccess ? result.data : null;
  }
}

/// Provides the conversation ID service.
final conversationIdServiceProvider = Provider<ConversationIdService>(
  (_) => NimConversationIdService(),
);
