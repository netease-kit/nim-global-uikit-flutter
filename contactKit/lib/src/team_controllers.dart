// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Streams the current account's joined teams.
final teamListProvider =
    StreamProvider.autoDispose<List<TeamSummary>>((ref) async* {
  final repository = ref.read(teamRepositoryProvider);
  yield await repository.loadJoinedTeams();
  await for (final _ in repository.changes) {
    yield await repository.loadJoinedTeams();
  }
});

/// Loads one team profile.
final teamProfileProvider =
    FutureProvider.autoDispose.family<TeamProfile, String>((ref, teamId) async {
  return ref.read(teamRepositoryProvider).loadTeamProfile(teamId);
});

/// Loads the group owner profile shown on the group profile page.
///
/// The owner is usually not a friend, so the same cloud-backed exact account
/// lookup used by Search People resolves the display name and avatar. Errors
/// are tolerated by the page, which falls back to the owner account ID.
final teamOwnerProvider =
    FutureProvider.autoDispose.family<FriendProfile?, String>(
  (ref, accountId) async {
    final value = accountId.trim();
    if (value.isEmpty) {
      return null;
    }
    return ref.read(userProfileRepositoryProvider).searchUserByAccountId(value);
  },
);
