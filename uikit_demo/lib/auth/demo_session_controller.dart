// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chat/demo_chat_capabilities.dart';
import 'demo_auth_client.dart';
import 'demo_nim_bootstrap.dart';
import 'demo_session.dart';

enum DemoSessionStage {
  initializing,
  unauthenticated,
  authenticating,
  authenticated,
}

class DemoSessionState {
  const DemoSessionState({
    this.stage = DemoSessionStage.initializing,
    this.session,
    this.error,
  });

  final DemoSessionStage stage;
  final DemoSession? session;
  final String? error;

  DemoSessionState copyWith({
    DemoSessionStage? stage,
    DemoSession? session,
    String? error,
    bool clearError = false,
    bool clearSession = false,
  }) {
    return DemoSessionState(
      stage: stage ?? this.stage,
      session: clearSession ? null : (session ?? this.session),
      error: clearError ? null : (error ?? this.error),
    );
  }
}

class DemoSessionController extends StateNotifier<DemoSessionState> {
  DemoSessionController(this._ref) : super(const DemoSessionState()) {
    _authClient = DemoAuthClient(store: _store, lang: 'en');
  }

  final Ref _ref;
  final _store = DemoSessionStore();
  late final DemoAuthClient _authClient;
  Timer? _watchdog;
  Timer? _logTimer;
  int _attempt = 0;

  DemoSessionStage get stage => state.stage;

  Future<void> restore() async {
    state = const DemoSessionState(stage: DemoSessionStage.initializing);
    try {
      await DemoNimBootstrap.ensureInitialized();
      final session = await _store.read();
      if (session == null) {
        state = const DemoSessionState(
          stage: DemoSessionStage.unauthenticated,
        );
        return;
      }
      await _authenticate(session, persist: false, silent: true);
    } catch (error) {
      await _fail(error, clearSession: true);
    }
  }

  Future<void> loginWithEmail(String email, String password) async {
    try {
      final session = await _authClient.login(
        email: email,
        password: password,
      );
      await _authenticate(session, persist: true, silent: false);
    } catch (error) {
      await _fail(error);
      rethrow;
    }
  }

  Future<void> loginWithPhone({
    required String phone,
    required String code,
    required String regionCode,
  }) async {
    try {
      final session = await _authClient.loginWithPhone(
        phone: phone,
        code: code,
        regionCode: regionCode,
      );
      await _authenticate(session, persist: true, silent: false);
    } catch (error) {
      await _fail(error);
      rethrow;
    }
  }

  Future<void> loginWithSession(DemoSession session) async {
    try {
      await _authenticate(session, persist: true, silent: false);
    } catch (error) {
      await _fail(error);
      rethrow;
    }
  }

  Future<void> loginWithAccountToken(
    String accountId,
    String token,
  ) async {
    final session = DemoSession(
      email: '',
      imAccid: accountId,
      imToken: token,
      accountId: accountId,
    );
    try {
      await _authenticate(session, persist: true, silent: false);
    } catch (error) {
      await _fail(error);
      rethrow;
    }
  }

  Future<void> silentLogin() async {
    final session = await _store.read();
    if (session == null) {
      state = const DemoSessionState(stage: DemoSessionStage.unauthenticated);
      return;
    }
    await _authenticate(session, persist: false, silent: true);
  }

  Future<void> _authenticate(
    DemoSession session, {
    required bool persist,
    required bool silent,
  }) async {
    final attempt = ++_attempt;
    _cancelTimers();
    state = DemoSessionState(
      stage: DemoSessionStage.authenticating,
      session: session,
    );
    _logTimer = Timer(const Duration(seconds: 5), () {
      if (attempt == _attempt) {
        debugPrint('[DemoAuth] login still running after 5s');
      }
    });
    _watchdog = Timer(const Duration(seconds: 65), () {
      if (attempt == _attempt &&
          state.stage == DemoSessionStage.authenticating) {
        unawaited(_fail(const DemoAuthException('Login timed out.')));
      }
    });
    try {
      await DemoNimBootstrap.login(
        session,
        offline: silent,
        timeout: const Duration(seconds: 60),
      );
      if (attempt != _attempt) {
        return;
      }
      await DemoCallBootstrap.login(session);
      await _ref
          .read(uikitSessionControllerProvider.notifier)
          .onLoginSuccess(session.imAccid);
      if (persist) {
        await _store.write(session);
      }
      _cancelTimers();
      if (attempt == _attempt) {
        state = DemoSessionState(
          stage: DemoSessionStage.authenticated,
          session: session,
        );
      }
    } catch (error) {
      if (attempt == _attempt) {
        await _fail(error, clearSession: true);
      }
      rethrow;
    }
  }

  Future<void> _fail(
    Object error, {
    bool clearSession = false,
  }) async {
    _cancelTimers();
    if (clearSession) {
      await _store.clear();
    }
    state = DemoSessionState(
      stage: DemoSessionStage.unauthenticated,
      error: error.toString(),
    );
  }

  Future<void> logout() async {
    _attempt++;
    _cancelTimers();
    await _ref.read(uikitSessionControllerProvider.notifier).onLogout();
    await DemoCallBootstrap.logout();
    await DemoNimBootstrap.logout();
    await _store.clear();
    state = const DemoSessionState(stage: DemoSessionStage.unauthenticated);
  }

  Future<void> handleKicked() => logout();

  void _cancelTimers() {
    _watchdog?.cancel();
    _logTimer?.cancel();
    _watchdog = null;
    _logTimer = null;
  }

  @override
  void dispose() {
    _cancelTimers();
    super.dispose();
  }
}

final demoSessionControllerProvider =
    StateNotifierProvider<DemoSessionController, DemoSessionState>((ref) {
  final controller = DemoSessionController(ref);
  ref.listen<UIKitSessionState>(uikitSessionControllerProvider, (_, next) {
    if ((next.status == UIKitSessionStatus.kicked ||
            next.status == UIKitSessionStatus.tokenExpired) &&
        controller.stage != DemoSessionStage.unauthenticated) {
      unawaited(controller.handleKicked());
    }
  });
  unawaited(controller.restore());
  return controller;
});
