// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'contact_config.dart';

class VerificationState {
  const VerificationState({
    required this.friendItems,
    required this.teamItems,
    required this.unreadCount,
    required this.friendOffset,
    required this.teamOffset,
    required this.friendFinished,
    required this.teamFinished,
    required this.loadingFriend,
    required this.loadingTeam,
  });

  final List<VerificationItem> friendItems;
  final List<VerificationItem> teamItems;
  final int unreadCount;
  final int friendOffset;
  final int teamOffset;
  final bool friendFinished;
  final bool teamFinished;
  final bool loadingFriend;
  final bool loadingTeam;

  List<VerificationItem> itemsFor(VerificationTab tab) =>
      tab == VerificationTab.friend ? friendItems : teamItems;

  bool finishedFor(VerificationTab tab) =>
      tab == VerificationTab.friend ? friendFinished : teamFinished;

  bool loadingFor(VerificationTab tab) =>
      tab == VerificationTab.friend ? loadingFriend : loadingTeam;
}

class VerificationController extends AsyncNotifier<VerificationState> {
  static const _pageSize = 50;

  VerificationRepository get _repository =>
      ref.read(verificationRepositoryProvider);

  @override
  Future<VerificationState> build() async {
    final config = ref.watch(contactKitConfigProvider);
    final repository = _repository;
    final subscription = repository.changes.listen((_) {
      unawaited(_reload());
    });
    ref.onDispose(() {
      unawaited(subscription.cancel());
    });

    final friendPage = await repository.loadFriendApplications(
      offset: 0,
      limit: _pageSize,
    );
    final teamPage = config.enableTeam && config.groupJoinApprovalEnabled
        ? await repository.loadTeamApplications(offset: 0, limit: _pageSize)
        : const VerificationPageResult(items: [], offset: 0, finished: true);
    final unread = await repository.loadUnreadCount();
    return VerificationState(
      friendItems: friendPage.items,
      teamItems: teamPage.items,
      unreadCount: unread,
      friendOffset: friendPage.offset,
      teamOffset: teamPage.offset,
      friendFinished: friendPage.finished,
      teamFinished: teamPage.finished,
      loadingFriend: false,
      loadingTeam: false,
    );
  }

  Future<void> retry() async {
    state = const AsyncLoading<VerificationState>();
    state = await AsyncValue.guard(_loadInitial);
  }

  Future<void> loadMore(VerificationTab tab) async {
    final current = state.valueOrNull;
    if (current == null ||
        current.loadingFor(tab) ||
        current.finishedFor(tab)) {
      return;
    }
    state = AsyncData(_withLoading(current, tab, true));
    try {
      if (tab == VerificationTab.friend) {
        final page = await _repository.loadFriendApplications(
          offset: current.friendOffset,
          limit: _pageSize,
        );
        state = AsyncData(
          VerificationState(
            friendItems: _merge(current.friendItems, page.items),
            teamItems: current.teamItems,
            unreadCount: current.unreadCount,
            friendOffset: page.offset,
            teamOffset: current.teamOffset,
            friendFinished: page.finished,
            teamFinished: current.teamFinished,
            loadingFriend: false,
            loadingTeam: false,
          ),
        );
      } else {
        final page = await _repository.loadTeamApplications(
          offset: current.teamOffset,
          limit: _pageSize,
        );
        state = AsyncData(
          VerificationState(
            friendItems: current.friendItems,
            teamItems: _merge(current.teamItems, page.items),
            unreadCount: current.unreadCount,
            friendOffset: current.friendOffset,
            teamOffset: page.offset,
            friendFinished: current.friendFinished,
            teamFinished: page.finished,
            loadingFriend: false,
            loadingTeam: false,
          ),
        );
      }
    } catch (_) {
      state = AsyncData(_withLoading(current, tab, false));
    }
  }

  Future<void> accept(VerificationItem item, {required String greeting}) async {
    if (item.tab == VerificationTab.friend) {
      await _repository.acceptFriendApplication(item.id, greeting: greeting);
    } else {
      await _repository.acceptTeamApplication(item.id);
    }
    await _reload();
  }

  Future<void> reject(VerificationItem item) async {
    if (item.tab == VerificationTab.friend) {
      await _repository.rejectFriendApplication(item.id);
    } else {
      await _repository.rejectTeamApplication(item.id);
    }
    await _reload();
  }

  Future<void> clear(VerificationTab tab) async {
    if (tab == VerificationTab.friend) {
      await _repository.clearFriendApplications();
    } else {
      await _repository.clearTeamApplications();
    }
    await _reload();
  }

  Future<void> markRead() async {
    await _repository.markFriendApplicationsRead();
    await _repository.markTeamApplicationsRead();
  }

  Future<VerificationState> _loadInitial() async {
    final config = ref.read(contactKitConfigProvider);
    final friendPage = await _repository.loadFriendApplications(
      offset: 0,
      limit: _pageSize,
    );
    final teamPage = config.enableTeam && config.groupJoinApprovalEnabled
        ? await _repository.loadTeamApplications(offset: 0, limit: _pageSize)
        : const VerificationPageResult(items: [], offset: 0, finished: true);
    final unread = await _repository.loadUnreadCount();
    return VerificationState(
      friendItems: friendPage.items,
      teamItems: teamPage.items,
      unreadCount: unread,
      friendOffset: friendPage.offset,
      teamOffset: teamPage.offset,
      friendFinished: friendPage.finished,
      teamFinished: teamPage.finished,
      loadingFriend: false,
      loadingTeam: false,
    );
  }

  Future<void> _reload() async {
    final current = state.valueOrNull;
    if (current == null) {
      return;
    }
    try {
      final next = await _loadInitial();
      state = AsyncData(next);
    } catch (_) {
      // Keep the current list on refresh failure.
    }
  }

  VerificationState _withLoading(
    VerificationState state,
    VerificationTab tab,
    bool loading,
  ) {
    return VerificationState(
      friendItems: state.friendItems,
      teamItems: state.teamItems,
      unreadCount: state.unreadCount,
      friendOffset: state.friendOffset,
      teamOffset: state.teamOffset,
      friendFinished: state.friendFinished,
      teamFinished: state.teamFinished,
      loadingFriend:
          tab == VerificationTab.friend ? loading : state.loadingFriend,
      loadingTeam: tab == VerificationTab.team ? loading : state.loadingTeam,
    );
  }

  List<VerificationItem> _merge(
    List<VerificationItem> current,
    List<VerificationItem> next,
  ) {
    final byId = {for (final item in current) item.id: item};
    for (final item in next) {
      byId[item.id] = item;
    }
    return byId.values.toList(growable: false);
  }
}

final verificationControllerProvider =
    AsyncNotifierProvider<VerificationController, VerificationState>(
  VerificationController.new,
);
