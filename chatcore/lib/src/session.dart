// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:nim_core_v2/nim_core.dart';

import 'conversation/providers.dart';

/// The lifecycle state exposed by the UI Kit to its host application.
///
/// The host still owns NIM initialization and login. After a successful NIM
/// login it calls [UIKitSessionController.onLoginSuccess], and calls one of the
/// terminal methods when the host logs out or receives a kick/token-expired
/// event. The controller then starts or stops the shared UI Kit services and
/// keeps the UI state consistent.
enum UIKitSessionStatus {
  signedOut,
  starting,
  ready,
  kicked,
  tokenExpired,
  failed,
}

/// Observable host session state consumed by Kit pages and host applications.
class UIKitSessionState {
  const UIKitSessionState({
    this.status = UIKitSessionStatus.signedOut,
    this.accountId,
    this.message,
  });

  final UIKitSessionStatus status;
  final String? accountId;
  final String? message;

  bool get isSignedIn => status == UIKitSessionStatus.ready;

  UIKitSessionState copyWith({
    UIKitSessionStatus? status,
    String? accountId,
    String? message,
    bool clearAccountId = false,
    bool clearMessage = false,
  }) {
    return UIKitSessionState(
      status: status ?? this.status,
      accountId: clearAccountId ? null : (accountId ?? this.accountId),
      message: clearMessage ? null : (message ?? this.message),
    );
  }
}

/// Bridges a host-owned NIM login lifecycle to the shared UI Kit services.
///
/// This controller never initializes NIM or calls NIM login/logout. That is a
/// deliberate host responsibility. It only starts/stops the Kit bootstrap,
/// listens for an unexpected kick, and exposes a stable state provider for UI.
class UIKitSessionController extends Notifier<UIKitSessionState> {
  StreamSubscription<NIMKickedOfflineDetail>? _kickedSubscription;

  @override
  UIKitSessionState build() {
    ref.onDispose(() {
      unawaited(_dispose());
    });
    return const UIKitSessionState();
  }

  /// Notifies the Kit that the host has completed NIM login for [accountId].
  Future<void> onLoginSuccess(String accountId) async {
    final normalized = accountId.trim();
    if (normalized.isEmpty) {
      throw ArgumentError.value(accountId, 'accountId', 'Cannot be empty.');
    }

    final current = state.accountId;
    if (state.isSignedIn && current == normalized) {
      return;
    }

    state = UIKitSessionState(
      status: UIKitSessionStatus.starting,
      accountId: normalized,
    );
    await _cancelKickSubscription();
    try {
      if (current != null && current != normalized) {
        await ref.read(chatCoreBootstrapProvider).stop();
      }
      await ref.read(chatCoreBootstrapProvider).start(normalized);
      _kickedSubscription =
          NimCore.instance.loginService.onKickedOffline.listen(
        (_) => unawaited(onKicked()),
      );
      state = UIKitSessionState(
        status: UIKitSessionStatus.ready,
        accountId: normalized,
      );
    } catch (error) {
      state = UIKitSessionState(
        status: UIKitSessionStatus.failed,
        accountId: normalized,
        message: error.toString(),
      );
      rethrow;
    }
  }

  /// Notifies the Kit that the host has logged out or switched accounts.
  Future<void> onLogout() async {
    await _stopCore();
    state = const UIKitSessionState(status: UIKitSessionStatus.signedOut);
  }

  /// Notifies the Kit that NIM kicked the current account offline.
  Future<void> onKicked({String? message}) async {
    final accountId = state.accountId;
    await _stopCore();
    state = UIKitSessionState(
      status: UIKitSessionStatus.kicked,
      accountId: accountId,
      message: message ?? 'The account was signed out by another device.',
    );
  }

  /// Notifies the Kit that the host can no longer refresh the current token.
  Future<void> onTokenExpired({String? message}) async {
    final accountId = state.accountId;
    await _stopCore();
    state = UIKitSessionState(
      status: UIKitSessionStatus.tokenExpired,
      accountId: accountId,
      message: message ?? 'The NIM token has expired.',
    );
  }

  Future<void> _stopCore() async {
    await _cancelKickSubscription();
    await ref.read(chatCoreBootstrapProvider).stop();
  }

  Future<void> _cancelKickSubscription() async {
    await _kickedSubscription?.cancel();
    _kickedSubscription = null;
  }

  Future<void> _dispose() async {
    await _stopCore();
  }
}

final uikitSessionControllerProvider =
    NotifierProvider<UIKitSessionController, UIKitSessionState>(
  UIKitSessionController.new,
);
