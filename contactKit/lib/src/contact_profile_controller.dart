// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Loads a friend profile and refreshes it from the cloud when possible.
final friendProfileProvider = FutureProvider.autoDispose
    .family<FriendProfile, String>((ref, accountId) async {
  final local = await ref.read(friendRepositoryProvider).loadProfile(accountId);
  try {
    final cloud = await ref
        .read(userProfileRepositoryProvider)
        .loadUserProfile(accountId, refresh: true);
    return local.copyWith(
      name: cloud.name,
      avatarUrl: cloud.avatarUrl,
      birthday: cloud.birthday,
      mobile: cloud.mobile,
      email: cloud.email,
      signature: cloud.signature,
      isFriend: local.isFriend,
      isBlocked: local.isBlocked,
    );
  } catch (_) {
    return local;
  }
});

/// The live online state of [accountId].
///
/// The presence repository is shared with the contacts list. The subscription
/// is created on the first read and released together with the provider.
final accountOnlineProvider =
    StreamProvider.autoDispose.family<bool, String>((ref, accountId) {
  final repository = ref.watch(presenceRepositoryProvider);
  final controller = StreamController<bool>();
  var online = repository.cachedStatuses[accountId] ?? false;

  void publish(bool next) {
    if (next == online) {
      return;
    }
    online = next;
    if (!controller.isClosed) {
      controller.add(next);
    }
  }

  final subscription = repository.changes.listen((statuses) {
    if (statuses.containsKey(accountId)) {
      publish(statuses[accountId] ?? false);
    }
  });
  unawaited(
    repository.subscribe({accountId}).then((_) {
      publish(repository.cachedStatuses[accountId] ?? false);
    }),
  );
  controller.add(online);
  ref.onDispose(() {
    unawaited(subscription.cancel());
    unawaited(controller.close());
  });
  return controller.stream;
});
