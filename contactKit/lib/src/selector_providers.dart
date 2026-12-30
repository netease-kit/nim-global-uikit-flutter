// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Friends available in the contact selector.
final selectorFriendsProvider =
    FutureProvider.autoDispose<List<FriendSummary>>((ref) async {
  return ref.read(friendRepositoryProvider).loadFriends();
});

/// Joined teams available in the forward selector.
final selectorTeamsProvider =
    FutureProvider.autoDispose<List<TeamSummary>>((ref) async {
  return ref.read(teamRepositoryProvider).loadJoinedTeams();
});

/// Recent conversations available in the forward selector.
final selectorRecentProvider =
    FutureProvider.autoDispose<List<ConversationSummary>>((ref) async {
  final page = await ref
      .read(conversationRepositoryProvider)
      .loadPage(offset: 0, limit: 50);
  return page.items;
});
