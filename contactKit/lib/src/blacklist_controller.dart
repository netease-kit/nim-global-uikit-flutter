// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class BlacklistController extends AutoDisposeAsyncNotifier<List<BlockedUser>> {
  @override
  Future<List<BlockedUser>> build() async {
    final repository = ref.read(blacklistRepositoryProvider);
    final subscription = repository.changes.listen((_) {
      unawaited(_reload());
    });
    ref.onDispose(() {
      unawaited(subscription.cancel());
    });
    return repository.loadBlockedUsers();
  }

  Future<void> retry() async {
    state = const AsyncLoading<List<BlockedUser>>();
    state = await AsyncValue.guard(
      () => ref.read(blacklistRepositoryProvider).loadBlockedUsers(),
    );
  }

  Future<void> unblock(String accountId) async {
    await ref.read(blacklistRepositoryProvider).unblock(accountId);
    await _reload();
  }

  Future<void> block(List<String> accountIds) async {
    await ref.read(blacklistRepositoryProvider).blockUsers(accountIds);
    await _reload();
  }

  Future<void> _reload() async {
    final current = state.valueOrNull;
    try {
      final users =
          await ref.read(blacklistRepositoryProvider).loadBlockedUsers();
      state = AsyncData(users);
    } catch (_) {
      if (current != null) {
        state = AsyncData(current);
      }
    }
  }
}

final blacklistControllerProvider =
    AsyncNotifierProvider.autoDispose<BlacklistController, List<BlockedUser>>(
  BlacklistController.new,
);
