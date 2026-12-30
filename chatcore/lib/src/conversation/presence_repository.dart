// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

/// Subscribes to p2p peer online states.
abstract interface class PresenceRepository {
  /// Subscribes to [accountIds], ignoring IDs already subscribed.
  Future<void> subscribe(Set<String> accountIds);

  /// The latest known online states keyed by account ID.
  Map<String, bool> get cachedStatuses;

  /// Emits the latest status map when one or more peers change.
  Stream<Map<String, bool>> get changes;

  /// Clears cached statuses and subscription bookkeeping.
  Future<void> reset();

  /// Releases subscriptions and streams.
  Future<void> dispose();
}

/// A [PresenceRepository] backed by NIM user status subscription.
class NimPresenceRepository implements PresenceRepository {
  /// Creates a NIM presence repository.
  NimPresenceRepository() {
    _subscriptions.add(
      NimCore.instance.subscriptionService.onUserStatusChanged
          .listen((statuses) {
        _applyStatuses(statuses);
      }),
    );
  }

  static const _maxBatchSize = 100;
  static const _subscriptionDurationSeconds = 24 * 60 * 60;

  final _statuses = <String, bool>{};
  final _subscribed = <String>{};
  final _changes = StreamController<Map<String, bool>>.broadcast();
  final _subscriptions = <StreamSubscription<dynamic>>[];

  @override
  Map<String, bool> get cachedStatuses =>
      Map<String, bool>.unmodifiable(_statuses);

  @override
  Stream<Map<String, bool>> get changes => _changes.stream;

  @override
  Future<void> subscribe(Set<String> accountIds) async {
    final pending = accountIds
        .where((id) => id.isNotEmpty && !_subscribed.contains(id))
        .toList(growable: false);
    if (pending.isEmpty) {
      return;
    }
    for (var start = 0; start < pending.length; start += _maxBatchSize) {
      final end = (start + _maxBatchSize).clamp(0, pending.length);
      final batch = pending.sublist(start, end);
      final result =
          await NimCore.instance.subscriptionService.subscribeUserStatus(
        NIMSubscribeUserStatusOption(
          accountIds: batch,
          duration: _subscriptionDurationSeconds,
          immediateSync: true,
        ),
      );
      if (!result.isSuccess) {
        continue;
      }
      final failed = result.data?.toSet() ?? const <String>{};
      for (final accountId in batch) {
        if (!failed.contains(accountId)) {
          _subscribed.add(accountId);
        }
      }
    }
  }

  void _applyStatuses(List<NIMUserStatus> statuses) {
    if (statuses.isEmpty) {
      return;
    }
    for (final status in statuses) {
      _statuses[status.accountId] = status.statusType == 1;
    }
    _changes.add(Map<String, bool>.unmodifiable(_statuses));
  }

  @override
  Future<void> reset() async {
    _statuses.clear();
    _subscribed.clear();
    _changes.add(const <String, bool>{});
  }

  @override
  Future<void> dispose() async {
    for (final subscription in _subscriptions) {
      await subscription.cancel();
    }
    _subscriptions.clear();
    await _changes.close();
  }
}
