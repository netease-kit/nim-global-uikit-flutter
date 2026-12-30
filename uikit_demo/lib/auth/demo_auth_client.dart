// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import 'demo_config.dart';
import 'demo_session.dart';

/// A minimal client for the demo email auth service.
class DemoAuthClient {
  /// Creates an auth client.
  DemoAuthClient({
    required DemoSessionStore store,
    required String lang,
    String? baseUrl,
    bool enableLog = true,
  })  : _store = store,
        _enableLog = enableLog,
        _lang = lang,
        _dio = Dio(
          BaseOptions(
            baseUrl: baseUrl ?? DemoConfig.authBaseUrl,
            connectTimeout: const Duration(seconds: 10),
            receiveTimeout: const Duration(seconds: 15),
            contentType: Headers.jsonContentType,
          ),
        );

  final DemoSessionStore _store;
  final String _lang;
  final Dio _dio;
  final bool _enableLog;

  Future<Map<String, String>> _headers() async => {
        'appkey': DemoConfig.appKey,
        'parentScope': '${DemoConfig.parentScope}',
        'scope': '${DemoConfig.scope}',
        'lang': _lang,
        'deviceId': await _store.deviceId(),
        'clientType': '8',
      };

  /// Sends a phone verification code.
  Future<void> sendPhoneCode({
    required String phone,
    required String regionCode,
  }) async {
    await _post(
      'userCenter/v1/auth/phone/sendLoginPhoneCode',
      {'phone': phone, 'regionCode': regionCode},
    );
  }

  /// Signs in with a phone verification code.
  Future<DemoSession> loginWithPhone({
    required String phone,
    required String code,
    required String regionCode,
  }) async {
    final data = await _post(
      'userCenter/v1/auth/phone/login',
      {'phone': phone, 'code': code, 'regionCode': regionCode},
    );
    return DemoSession.fromMap(phone, data);
  }

  /// Signs in with email and password.
  Future<DemoSession> login({
    required String email,
    required String password,
  }) async {
    final data = await _post(
      'userCenter/v1/auth/email/login',
      {'email': email, 'password': password},
    );
    return DemoSession.fromMap(email, data);
  }

  /// Sends an email verification code.
  Future<bool> sendEmailCode(String email) async {
    final data = await _post(
      'userCenter/v1/auth/email/sendLoginEmailCode',
      {'email': email},
    );
    return data['isFirstRegister'] == true;
  }

  /// Resets an email password.
  Future<void> resetPassword({
    required String email,
    required String emailCode,
    required String password,
    required String confirmPassword,
  }) async {
    await _post(
      'userCenter/v1/auth/email/resetPassword',
      {
        'email': email,
        'emailCode': emailCode,
        'password': password,
        'checkPassword': confirmPassword,
      },
    );
  }

  /// Registers an email account.
  Future<void> register({
    required String email,
    required String password,
    required String confirmPassword,
    required String emailCode,
  }) async {
    await _post(
      'userCenter/v1/auth/email/register',
      {
        'email': email,
        'password': password,
        'checkPassword': confirmPassword,
        'emailCode': emailCode,
      },
    );
  }

  Future<Map<String, dynamic>> _post(
    String path,
    Map<String, dynamic> data,
  ) async {
    final headers = await _headers();
    final url = '${_dio.options.baseUrl}$path';
    _log('POST $url');
    _log('headers: ${_maskMap(headers)}');
    _log('body: ${_maskMap(data)}');
    try {
      final response = await _dio.post<Map<String, dynamic>>(
        path,
        data: data,
        options: Options(headers: headers),
      );
      _log('response status: ${response.statusCode}');
      _log('response body: ${_maskMap(response.data)}');
      final body = response.data;
      if (body == null) {
        throw const DemoAuthException('Empty auth response.');
      }
      final code = body['code'];
      if (code != 200 || body['data'] == null) {
        final message = (body['msg'] ?? 'Auth request failed.').toString();
        _log('business error: code=$code msg=$message');
        throw DemoAuthException(message);
      }
      final result = body['data'];
      if (result is! Map<String, dynamic>) {
        throw const DemoAuthException('Invalid auth response.');
      }
      return result;
    } on DemoAuthException catch (error) {
      _log('DemoAuthException: ${error.message}');
      rethrow;
    } on DioException catch (error) {
      _log('DioException: type=${error.type} message=${error.message}');
      _log('DioException uri: ${error.requestOptions.uri}');
      _log('DioException status: ${error.response?.statusCode}');
      _log('DioException response: ${_maskMap(error.response?.data)}');
      final body = error.response?.data;
      final serverMessage = body is Map ? body['msg'] : null;
      throw DemoAuthException(
        serverMessage?.toString() ?? error.message ?? 'Network error.',
      );
    }
  }

  void _log(String message) {
    if (_enableLog) {
      debugPrint('[DemoAuth] $message');
    }
  }

  Object? _maskMap(Object? value) {
    if (value is Map) {
      return {
        for (final entry in value.entries)
          entry.key: _maskValue(entry.key.toString(), entry.value),
      };
    }
    return value;
  }

  Object? _maskValue(String key, Object? value) {
    final lower = key.toLowerCase();
    if (lower.contains('password') ||
        lower.contains('token') ||
        lower.contains('authorization') ||
        lower.contains('emailcode') ||
        lower.contains('verificationcode') ||
        lower == 'checkcode') {
      return value == null || value == '' ? value : '***';
    }
    if (lower == 'email' && value is String) {
      final at = value.indexOf('@');
      return at <= 1
          ? '***'
          : '${value.substring(0, 1)}***${value.substring(at)}';
    }
    if (lower == 'deviceid' && value is String) {
      return value.length <= 6
          ? '***'
          : '${value.substring(0, 3)}***${value.substring(value.length - 3)}';
    }
    return _maskMap(value);
  }
}
