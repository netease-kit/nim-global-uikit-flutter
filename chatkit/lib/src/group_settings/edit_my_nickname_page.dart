// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../conversation_id.dart';
import '../../l10n/generated/chatkit_localizations.dart';
import 'group_settings_saver.dart';
import 'widgets/group_edit_scaffold.dart';
import 'widgets/group_settings_gate.dart';

class EditMyNicknamePage extends ConsumerWidget {
  const EditMyNicknamePage({
    super.key,
    required this.conversationId,
  });

  final String conversationId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ChatKitLocalizations.of(context)!;
    final teamId = conversationTargetId(conversationId);
    return GroupSettingsGate(
      teamId: teamId,
      title: l10n.myNicknameInGroup,
      editStyle: true,
      builder: (settings) {
        return GroupEditScaffold(
          title: l10n.myNicknameInGroup,
          initialValue: settings.myNickname ?? '',
          maxLength: teamNicknameMaxLength,
          multiline: false,
          // A member always edits their own nickname; the group's
          // "Edit group info" permission only governs the team profile.
          enabled: settings.supportsNickname,
          disableSaveWhenEmpty: false,
          hint: null,
          onSubmit: (value) => saveTeamSetting(
            context,
            ref,
            teamId,
            (repository) => repository.updateMyNickname(teamId, value),
          ),
        );
      },
    );
  }
}
