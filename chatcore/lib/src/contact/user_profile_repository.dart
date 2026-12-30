// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import 'mappers.dart';
import 'models.dart';

/// Reads user profiles and searches users by account ID.
abstract interface class UserProfileRepository {
  Future<FriendProfile> loadUserProfile(String accountId,
      {bool refresh = false});
  Future<FriendProfile?> searchUserByAccountId(String accountId);
  Stream<void> get changes;
}

/// A [UserProfileRepository] backed by the NIM user service.
class NimUserProfileRepository implements UserProfileRepository {
  NimUserProfileRepository() {
    _subscriptions.add(
      NimCore.instance.userService.onUserProfileChanged.listen(
        (_) => _changes.add(null),
      ),
    );
  }

  final _changes = StreamController<void>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<FriendProfile> loadUserProfile(
    String accountId, {
    bool refresh = false,
  }) async {
    final user = await _loadUser(accountId, refresh: refresh);
    final isFriend = await _isFriend(accountId);
    final isBlocked = await _isBlocked(accountId);
    return FriendMapper.profile(
      accountId: accountId,
      user: user,
      friend: null,
      isBlocked: isBlocked,
    ).copyWith(isFriend: isFriend);
  }

  @override
  Future<FriendProfile?> searchUserByAccountId(String accountId) async {
    final value = accountId.trim();
    if (value.isEmpty) {
      return null;
    }
    // Search People looks up an exact account ID. The keyword search API is
    // scoped to searchable/local users and does not reliably return
    // non-friends, so fetch the account profile directly from the cloud.
    final user = await _loadUser(value, refresh: true);
    if (user == null || user.accountId != value) {
      return null;
    }
    return FriendMapper.profile(
      accountId: value,
      user: user,
      isBlocked: await _isBlocked(value),
    ).copyWith(isFriend: await _isFriend(value));
  }

  Future<NIMUserInfo?> _loadUser(String accountId,
      {required bool refresh}) async {
    final result = refresh
        ? await NimCore.instance.userService.getUserListFromCloud([accountId])
        : await NimCore.instance.userService.getUserList([accountId]);
    if (result.isSuccess && result.data?.isNotEmpty == true) {
      return result.data!.first;
    }
    final fallback = refresh
        ? await NimCore.instance.userService.getUserList([accountId])
        : await NimCore.instance.userService.getUserListFromCloud([accountId]);
    if (fallback.isSuccess && fallback.data?.isNotEmpty == true) {
      return fallback.data!.first;
    }
    return null;
  }

  Future<bool> _isFriend(String accountId) async {
    final result =
        await NimCore.instance.friendService.checkFriend([accountId]);
    return result.isSuccess && (result.data?[accountId] ?? false);
  }

  Future<bool> _isBlocked(String accountId) async {
    final result = await NimCore.instance.userService.getBlockList();
    return result.isSuccess && (result.data?.contains(accountId) ?? false);
  }

  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _changes.close();
  }
}
