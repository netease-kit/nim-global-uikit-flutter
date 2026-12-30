// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:uuid/uuid.dart';

/// A demo login session returned by the auth service.
class DemoSession {
  /// Creates a demo session.
  const DemoSession({
    required this.email,
    required this.imAccid,
    required this.imToken,
    this.accountId,
    this.accessToken,
    this.nickname,
    this.avatar,
  });

  /// The email used for login.
  final String email;

  /// The NIM account ID.
  final String imAccid;

  /// The NIM login token.
  final String imToken;

  /// The business account ID.
  final String? accountId;

  /// The auth access token.
  final String? accessToken;

  /// The user nickname.
  final String? nickname;

  /// The user avatar.
  final String? avatar;

  /// Creates a session from an auth response body.
  factory DemoSession.fromMap(String email, Map<String, dynamic> map) {
    final imAccid = map['imAccid'] as String?;
    final imToken = map['imToken'] as String?;
    if (imAccid == null ||
        imAccid.isEmpty ||
        imToken == null ||
        imToken.isEmpty) {
      throw const DemoAuthException(
          'The auth service did not return NIM credentials.');
    }
    return DemoSession(
      email: email,
      imAccid: imAccid,
      imToken: imToken,
      accountId: map['accountId'] as String?,
      accessToken: map['accessToken'] as String?,
      nickname: map['nickname'] as String?,
      avatar: map['avatar'] as String?,
    );
  }

  /// Serializes the session.
  Map<String, dynamic> toJson() => {
        'email': email,
        'imAccid': imAccid,
        'imToken': imToken,
        'accountId': accountId,
        'accessToken': accessToken,
        'nickname': nickname,
        'avatar': avatar,
      };

  /// Restores a session from a serialized map.
  factory DemoSession.fromJson(Map<String, dynamic> map) {
    return DemoSession(
      email: map['email'] as String? ?? '',
      imAccid: map['imAccid'] as String? ?? '',
      imToken: map['imToken'] as String? ?? '',
      accountId: map['accountId'] as String?,
      accessToken: map['accessToken'] as String?,
      nickname: map['nickname'] as String?,
      avatar: map['avatar'] as String?,
    );
  }
}

/// A demo auth failure.
class DemoAuthException implements Exception {
  /// Creates an auth failure with [message].
  const DemoAuthException(this.message);

  /// The failure message.
  final String message;

  @override
  String toString() => message;
}

/// Persists the demo session and device ID.
class DemoSessionStore {
  static const _sessionKey = 'uikit_demo.session';
  static const _deviceIdKey = 'uikit_demo.device_id';

  /// Reads the saved session, if any.
  Future<DemoSession?> read() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_sessionKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final map = jsonDecode(raw);
      if (map is! Map<String, dynamic>) {
        return null;
      }
      final session = DemoSession.fromJson(map);
      return session.imAccid.isEmpty || session.imToken.isEmpty
          ? null
          : session;
    } catch (_) {
      return null;
    }
  }

  /// Saves [session].
  Future<void> write(DemoSession session) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_sessionKey, jsonEncode(session.toJson()));
  }

  /// Clears the saved session.
  Future<void> clear() async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_sessionKey);
  }

  /// Returns a stable device ID for the auth service.
  Future<String> deviceId() async {
    final preferences = await SharedPreferences.getInstance();
    final existing = preferences.getString(_deviceIdKey);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }
    final generated = const Uuid().v4();
    await preferences.setString(_deviceIdKey, generated);
    return generated;
  }
}
