// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../storage.dart';
import 'models.dart';
import 'team_mark_store.dart';
import 'team_settings_repository.dart';

/// Provides the team settings repository.
final teamSettingsRepositoryProvider = Provider<TeamSettingsRepository>((ref) {
  final repository = NimTeamSettingsRepository(
    markStore: KeyValueTeamMarkStore(ref.watch(keyValueStoreProvider)),
  );
  ref.onDispose(() {
    unawaited(repository.dispose());
  });
  return repository;
});

/// Loads the aggregated settings for [teamId].
final teamSettingsProvider =
    FutureProvider.autoDispose.family<TeamSettings, String>((ref, teamId) {
  return ref.watch(teamSettingsRepositoryProvider).loadSettings(teamId);
});

/// Emits the team events the settings pages react to.
final teamSettingsEventsProvider =
    StreamProvider.autoDispose.family<TeamSettingsEvent, String>((ref, teamId) {
  return ref.watch(teamSettingsRepositoryProvider).watchEvents(teamId);
});
