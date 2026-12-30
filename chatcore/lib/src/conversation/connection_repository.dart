// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:nim_core_v2/nim_core.dart';

/// Exposes whether NIM can currently reach the server.
abstract interface class ConnectionRepository {
  /// Reads the current connection state.
  Future<bool> isConnected();

  /// Emits connection state changes.
  Stream<bool> get changes;

  /// Releases the NIM event subscription.
  Future<void> dispose();
}

/// A [ConnectionRepository] backed by the NIM login service.
class NimConnectionRepository implements ConnectionRepository {
  /// Creates a NIM connection repository.
  NimConnectionRepository() {
    _subscription = NimCore.instance.loginService.onConnectStatus.listen(
      (status) =>
          _changes.add(status == NIMConnectStatus.nimConnectStatusConnected),
    );
  }

  final _changes = StreamController<bool>.broadcast();
  late final StreamSubscription<NIMConnectStatus> _subscription;

  @override
  Stream<bool> get changes => _changes.stream;

  @override
  Future<bool> isConnected() async {
    final result = await NimCore.instance.loginService.getConnectStatus();
    return result.isSuccess &&
        result.data == NIMConnectStatus.nimConnectStatusConnected;
  }

  @override
  Future<void> dispose() async {
    await _subscription.cancel();
    await _changes.close();
  }
}
