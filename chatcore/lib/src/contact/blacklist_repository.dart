// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import 'models.dart';

/// Reads and mutates the current account's block list.
abstract interface class BlacklistRepository {
  Future<List<BlockedUser>> loadBlockedUsers();
  Future<void> unblock(String accountId);
  Future<void> blockUsers(List<String> accountIds);
  Stream<void> get changes;
}

/// A [BlacklistRepository] backed by the NIM user service.
class NimBlacklistRepository implements BlacklistRepository {
  NimBlacklistRepository() {
    _subscriptions.add(
      NimCore.instance.userService.onBlockListAdded
          .listen((_) => _changes.add(null)),
    );
    _subscriptions.add(
      NimCore.instance.userService.onBlockListRemoved
          .listen((_) => _changes.add(null)),
    );
  }

  final _changes = StreamController<void>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<BlockedUser>> loadBlockedUsers() async {
    final blockedResult = await NimCore.instance.userService.getBlockList();
    if (!blockedResult.isSuccess || blockedResult.data == null) {
      throw ContactException(
        blockedResult.code,
        blockedResult.errorDetails ?? 'Failed to load blocked users',
      );
    }
    final accountIds = blockedResult.data!;
    if (accountIds.isEmpty) {
      return const <BlockedUser>[];
    }
    final usersResult =
        await NimCore.instance.userService.getUserList(accountIds);
    final users = <String, NIMUserInfo>{
      for (final user in usersResult.data ?? const <NIMUserInfo>[])
        if (user.accountId != null) user.accountId!: user,
    };
    return accountIds.map((accountId) {
      final user = users[accountId];
      final title =
          user?.name?.trim().isNotEmpty == true ? user!.name! : accountId;
      return BlockedUser(
        accountId: accountId,
        title: title,
        avatarUrl: user?.avatar?.isNotEmpty == true ? user!.avatar : null,
      );
    }).toList(growable: false);
  }

  @override
  Future<void> unblock(String accountId) async {
    final result = await NimCore.instance.userService.removeUserFromBlockList(
      accountId,
    );
    if (!result.isSuccess) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to unblock the user',
      );
    }
  }

  @override
  Future<void> blockUsers(List<String> accountIds) async {
    for (final accountId in accountIds) {
      final result = await NimCore.instance.userService.addUserToBlockList(
        accountId,
      );
      if (!result.isSuccess) {
        throw ContactException(
          result.code,
          result.errorDetails ?? 'Failed to block the user',
        );
      }
    }
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _changes.close();
  }
}
