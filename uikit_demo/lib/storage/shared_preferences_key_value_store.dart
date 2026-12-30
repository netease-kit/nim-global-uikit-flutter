// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// SharedPreferences-backed adapter used by the sample app.
///
/// Customers can replace it with their own account-scoped storage adapter by
/// overriding [keyValueStoreProvider] in the root ProviderScope.
class SharedPreferencesKeyValueStore implements UIKitKeyValueStore {
  const SharedPreferencesKeyValueStore();

  @override
  Future<Object?> read(String key) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.get(key);
  }

  @override
  Future<void> write(String key, Object? value) async {
    final preferences = await SharedPreferences.getInstance();
    if (value == null) {
      await preferences.remove(key);
    } else if (value is String) {
      await preferences.setString(key, value);
    } else if (value is int) {
      await preferences.setInt(key, value);
    } else if (value is double) {
      await preferences.setDouble(key, value);
    } else if (value is bool) {
      await preferences.setBool(key, value);
    } else if (value is List<String>) {
      await preferences.setStringList(key, value);
    } else {
      throw ArgumentError.value(value, 'value', 'Unsupported preference type.');
    }
  }
}
