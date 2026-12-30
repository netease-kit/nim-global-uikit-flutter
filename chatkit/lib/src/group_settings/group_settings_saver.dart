// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/chatkit_localizations.dart';

/// Runs a team settings write, refreshes the cached settings and surfaces a
/// failure toast. Returns `true` when the write succeeded.
Future<bool> saveTeamSetting(
  BuildContext context,
  WidgetRef ref,
  String teamId,
  Future<void> Function(TeamSettingsRepository repository) action, {
  void Function(int code)? onTeamGone,
  bool invalidate = true,
}) async {
  final l10n = ChatKitLocalizations.of(context)!;
  final repository = ref.read(teamSettingsRepositoryProvider);
  try {
    await action(repository);
    if (invalidate) {
      ref.invalidate(teamSettingsProvider(teamId));
    }
    return true;
  } on TeamSettingsException catch (error) {
    // 803 / 804 mean the team is gone or the account was removed; the caller
    // closes the whole settings stack instead of showing a retry toast.
    if (onTeamGone != null &&
        (error.code == teamNotExistCode ||
            error.code == teamMemberNotExistCode)) {
      onTeamGone(error.code);
      return false;
    }
    if (context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationFailed)),
      );
    }
    return false;
  }
}
