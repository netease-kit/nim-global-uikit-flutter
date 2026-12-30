// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage.dart';
import 'blacklist_repository.dart';
import 'friend_repository.dart';
import 'group_creation_service.dart';
import 'team_repository.dart';
import 'user_profile_repository.dart';
import 'verification_repository.dart';

/// Provides the friend repository.
final friendRepositoryProvider = Provider<FriendRepository>((ref) {
  final repository = NimFriendRepository();
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

/// Provides the verification repository.
final verificationRepositoryProvider = Provider<VerificationRepository>((ref) {
  final repository = NimVerificationRepository(
    store: ref.watch(keyValueStoreProvider),
  );
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

/// Provides the team repository.
final teamRepositoryProvider = Provider<TeamRepository>((ref) {
  final repository = NimTeamRepository();
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

/// Provides the block-list repository.
final blacklistRepositoryProvider = Provider<BlacklistRepository>((ref) {
  final repository = NimBlacklistRepository();
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

/// Provides the user profile repository.
final userProfileRepositoryProvider = Provider<UserProfileRepository>((ref) {
  final repository = NimUserProfileRepository();
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

/// Provides the group creation service.
final groupCreationServiceProvider = Provider<GroupCreationService>(
  (_) => NimGroupCreationService(),
);
