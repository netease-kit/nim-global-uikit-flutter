// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

import 'mappers.dart';
import 'models.dart';

/// Reads and mutates the current account's friends.
abstract interface class FriendRepository {
  Future<List<FriendSummary>> loadFriends();
  Future<FriendProfile> loadProfile(String accountId);
  Future<void> updateAlias(String accountId, String alias);

  /// Adds or removes the account from the block list.
  Future<void> setBlocked(String accountId, bool blocked);
  Future<void> deleteFriend(String accountId);
  Future<void> addFriend(String accountId, {String? postscript});
  Stream<void> get changes;
}

/// A [FriendRepository] backed by the NIM friend and user services.
class NimFriendRepository implements FriendRepository {
  NimFriendRepository() {
    _subscriptions.add(
      NimCore.instance.friendService.onFriendAdded
          .listen((_) => _changes.add(null)),
    );
    _subscriptions.add(
      NimCore.instance.friendService.onFriendDeleted
          .listen((_) => _changes.add(null)),
    );
    _subscriptions.add(
      NimCore.instance.friendService.onFriendInfoChanged
          .listen((_) => _changes.add(null)),
    );
  }

  final _changes = StreamController<void>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];

  @override
  Stream<void> get changes => _changes.stream;

  @override
  Future<List<FriendSummary>> loadFriends() async {
    final result = await NimCore.instance.friendService.getFriendList();
    if (!result.isSuccess || result.data == null) {
      throw ContactException(
        result.code,
        result.errorDetails ?? 'Failed to load friends',
      );
    }
    return result.data!.map(FriendMapper.summary).toList(growable: false);
  }

  @override
  Future<FriendProfile> loadProfile(String accountId) async {
    final friendResult = await NimCore.instance.friendService.getFriendByIds(
      [accountId],
    );
    final friend =
        friendResult.data?.isNotEmpty == true ? friendResult.data!.first : null;
    final user = await _loadUser(accountId);
    final blocked = await _isBlocked(accountId);
    return FriendMapper.profile(
      accountId: accountId,
      user: user,
      friend: friend,
      isBlocked: blocked,
    );
  }

  @override
  Future<void> updateAlias(String accountId, String alias) async {
    final result = await NimCore.instance.friendService.setFriendInfo(
      accountId,
      NIMFriendSetParams(alias: alias),
    );
    _ensureSuccess(result, 'Failed to update the friend alias');
    _changes.add(null);
  }

  @override
  Future<void> setBlocked(String accountId, bool blocked) async {
    final result = blocked
        ? await NimCore.instance.userService.addUserToBlockList(accountId)
        : await NimCore.instance.userService.removeUserFromBlockList(accountId);
    _ensureSuccess(result, 'Failed to update the block list');
    _changes.add(null);
  }

  @override
  Future<void> deleteFriend(String accountId) async {
    final result = await NimCore.instance.friendService.deleteFriend(
      accountId,
      NIMFriendDeleteParams(deleteAlias: true),
    );
    _ensureSuccess(result, 'Failed to delete the friend');
    _changes.add(null);
  }

  @override
  Future<void> addFriend(String accountId, {String? postscript}) async {
    final result = await NimCore.instance.friendService.addFriend(
      accountId,
      NIMFriendAddParams(
        addMode: NIMFriendAddMode.nimFriendModeTypeApply,
        postscript: postscript,
      ),
    );
    _ensureSuccess(result, 'Failed to add the friend');
  }

  Future<NIMUserInfo?> _loadUser(String accountId) async {
    final local = await NimCore.instance.userService.getUserList([accountId]);
    if (local.isSuccess && local.data?.isNotEmpty == true) {
      return local.data!.first;
    }
    final cloud = await NimCore.instance.userService.getUserListFromCloud(
      [accountId],
    );
    if (cloud.isSuccess && cloud.data?.isNotEmpty == true) {
      return cloud.data!.first;
    }
    return null;
  }

  Future<bool> _isBlocked(String accountId) async {
    final result = await NimCore.instance.userService.getBlockList();
    return result.isSuccess && (result.data?.contains(accountId) ?? false);
  }

  void _ensureSuccess(NIMResult<void> result, String message) {
    if (!result.isSuccess) {
      throw ContactException(result.code, result.errorDetails ?? message);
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
