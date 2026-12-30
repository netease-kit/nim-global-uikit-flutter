// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class AddFriendController extends AutoDisposeAsyncNotifier<FriendProfile?> {
  int _requestId = 0;

  @override
  Future<FriendProfile?> build() async => null;

  Future<FriendProfile?> search(String accountId) async {
    final value = accountId.trim();
    if (value.isEmpty) {
      _requestId++;
      state = const AsyncData<FriendProfile?>(null);
      return null;
    }
    final requestId = ++_requestId;
    state = const AsyncLoading<FriendProfile?>();
    final result = await AsyncValue.guard(
      () =>
          ref.read(userProfileRepositoryProvider).searchUserByAccountId(value),
    );
    if (requestId != _requestId) {
      return state.valueOrNull;
    }
    state = result;
    return result.valueOrNull;
  }

  void clear() {
    _requestId++;
    state = const AsyncData<FriendProfile?>(null);
  }
}

final addFriendControllerProvider =
    AsyncNotifierProvider.autoDispose<AddFriendController, FriendProfile?>(
  AddFriendController.new,
);
