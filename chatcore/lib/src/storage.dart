// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// A future-facing database seam for feature packages.
abstract interface class UIKitDatabase {
  /// Opens the database connection.
  Future<void> open();

  /// Closes the database connection.
  Future<void> close();
}

/// A future-facing key-value storage seam for feature packages.
abstract interface class UIKitKeyValueStore {
  /// Reads a value by key.
  Future<Object?> read(String key);

  /// Writes a value by key.
  Future<void> write(String key, Object? value);
}

/// Host-overridable database dependency. It is null until a feature provides it.
final databaseProvider = Provider<UIKitDatabase?>((_) => null);

/// Host-overridable key-value dependency. It is null until a feature provides it.
final keyValueStoreProvider = Provider<UIKitKeyValueStore?>((_) => null);
