// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import '../storage.dart';

/// Stores the per-user mark ("备注") of a team.
///
/// The mark never leaves the device: it is a local preference, not part of the
/// team profile. [KeyValueTeamMarkStore] uses the host provided
/// [UIKitKeyValueStore] when available and falls back to an in-memory map so
/// the settings page keeps working before a host wires storage in.
abstract interface class TeamMarkStore {
  Future<String?> read(String teamId);
  Future<void> write(String teamId, String? mark);
}

class KeyValueTeamMarkStore implements TeamMarkStore {
  KeyValueTeamMarkStore(this._store);

  final UIKitKeyValueStore? _store;
  final Map<String, String> _memory = <String, String>{};

  static String _key(String teamId) => 'team.mark.$teamId';

  @override
  Future<String?> read(String teamId) async {
    final key = _key(teamId);
    final store = _store;
    if (store == null) return _memory[key];
    final value = await store.read(key);
    return value is String && value.isNotEmpty ? value : null;
  }

  @override
  Future<void> write(String teamId, String? mark) async {
    final key = _key(teamId);
    final normalised = mark?.trim() ?? '';
    final store = _store;
    if (store == null) {
      if (normalised.isEmpty) {
        _memory.remove(key);
      } else {
        _memory[key] = normalised;
      }
      return;
    }
    await store.write(key, normalised.isEmpty ? null : normalised);
  }
}
