// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'team_management_models.dart';
import 'team_management_repository.dart';

final teamCapabilityConfigProvider = Provider<TeamCapabilityConfig>(
  (_) => const TeamCapabilityConfig(),
);

final teamMemberRepositoryProvider = Provider<TeamMemberRepository>((ref) {
  final repository = NimTeamMemberRepository();
  ref.onDispose(() => unawaited(repository.dispose()));
  return repository;
});

final teamManagementRepositoryProvider =
    Provider<TeamManagementRepository>((ref) {
  final repository = NimTeamManagementRepository(
    capabilityConfig: ref.watch(teamCapabilityConfigProvider),
    memberRepository: ref.watch(teamMemberRepositoryProvider),
  );
  ref.onDispose(() => unawaited(repository.dispose()));
  return repository;
}, dependencies: [teamCapabilityConfigProvider, teamMemberRepositoryProvider]);

final teamMemberSnapshotProvider = FutureProvider.autoDispose
    .family<TeamMemberSnapshot, String>((ref, teamId) {
  return ref.watch(teamMemberRepositoryProvider).loadSnapshot(teamId);
}, dependencies: [teamMemberRepositoryProvider]);

final teamManagementSnapshotProvider = FutureProvider.autoDispose
    .family<TeamManagementSnapshot, String>((ref, teamId) {
  return ref.watch(teamManagementRepositoryProvider).load(teamId);
}, dependencies: [teamManagementRepositoryProvider]);

final teamManagementEventsProvider = StreamProvider.autoDispose
    .family<TeamManagementEvent, String>((ref, teamId) {
  return ref.watch(teamManagementRepositoryProvider).watchEvents(teamId);
}, dependencies: [teamManagementRepositoryProvider]);
