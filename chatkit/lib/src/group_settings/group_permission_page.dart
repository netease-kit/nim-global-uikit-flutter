// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../chat_theme.dart';
import '../conversation_id.dart';
import '../../l10n/generated/chatkit_localizations.dart';
import '../settings/settings_row.dart';
import 'group_settings_saver.dart';
import 'widgets/group_settings_gate.dart';
import 'widgets/settings_card.dart';

enum GroupPermissionScope { invite, updateInfo }

/// Opens the two-option permission picker as a bottom sheet.
///
/// The group settings page uses this instead of pushing [GroupPermissionPage]
/// so changing `Invite others` or `Edit group info` stays on the same page.
/// Selecting an option writes immediately and closes the sheet; the caller
/// refreshes the row from the invalidated [teamSettingsProvider].
Future<void> showGroupPermissionSheet({
  required BuildContext context,
  required WidgetRef ref,
  required String conversationId,
  required GroupPermissionScope scope,
  required TeamSettings settings,
  void Function(int code)? onTeamGone,
}) async {
  if (!settings.canManagePermission) return;
  final l10n = ChatKitLocalizations.of(context)!;
  final teamId = conversationTargetId(conversationId);
  final title = scope == GroupPermissionScope.invite
      ? l10n.inviteOthers
      : l10n.editGroupInfo;
  final everyoneSelected = scope == GroupPermissionScope.invite
      ? settings.inviteScope == TeamInviteScope.everyone
      : settings.updateInfoScope == TeamUpdateScope.everyone;

  final selected = await showModalBottomSheet<bool>(
    context: context,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x66000000),
    isScrollControlled: true,
    builder: (sheetContext) => _GroupPermissionSheet(
      title: title,
      everyoneLabel: l10n.everyone,
      adminsLabel: l10n.admins,
      everyoneSelected: everyoneSelected,
    ),
  );
  if (selected == null || selected == everyoneSelected || !context.mounted) {
    return;
  }

  await saveTeamSetting(
    context,
    ref,
    teamId,
    (repository) => scope == GroupPermissionScope.invite
        ? repository.setInviteScope(
            teamId,
            selected ? TeamInviteScope.everyone : TeamInviteScope.admins,
          )
        : repository.setUpdateInfoScope(
            teamId,
            selected ? TeamUpdateScope.everyone : TeamUpdateScope.admins,
          ),
    onTeamGone: onTeamGone,
  );
}

class _GroupPermissionSheet extends StatelessWidget {
  const _GroupPermissionSheet({
    required this.title,
    required this.everyoneLabel,
    required this.adminsLabel,
    required this.everyoneSelected,
  });

  final String title;
  final String everyoneLabel;
  final String adminsLabel;
  final bool everyoneSelected;

  @override
  Widget build(BuildContext context) {
    Widget option({
      required Key key,
      required String label,
      required bool selected,
      required bool everyone,
    }) {
      return SettingsRow(
        key: key,
        title: label,
        height: 56,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        onTap: () => Navigator.of(context).pop(everyone),
        titleStyle: TextStyle(
          fontSize: 15,
          height: 1.5,
          color: ChatTheme.incomingText,
        ),
        trailing: selected
            ? Icon(Icons.check, size: 18, color: ChatTheme.primary)
            : null,
      );
    }

    return SafeArea(
      top: false,
      child: Container(
        decoration: BoxDecoration(
          color: ChatTheme.cardBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: ChatTheme.groupDivider,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: Text(
                title,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: ChatTheme.incomingText,
                ),
              ),
            ),
            Material(
              type: MaterialType.transparency,
              child: Column(
                children: [
                  option(
                    key: const ValueKey('group-permission-everyone'),
                    label: everyoneLabel,
                    selected: everyoneSelected,
                    everyone: true,
                  ),
                  Container(height: .5, color: ChatTheme.groupDivider),
                  option(
                    key: const ValueKey('group-permission-admins'),
                    label: adminsLabel,
                    selected: !everyoneSelected,
                    everyone: false,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Single-choice page for the two configurable group permissions.
class GroupPermissionPage extends ConsumerWidget {
  const GroupPermissionPage({
    super.key,
    required this.conversationId,
    required this.scope,
  });

  final String conversationId;
  final GroupPermissionScope scope;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = ChatKitLocalizations.of(context)!;
    final teamId = conversationTargetId(conversationId);
    final title = scope == GroupPermissionScope.invite
        ? l10n.inviteOthers
        : l10n.editGroupInfo;

    return GroupSettingsGate(
      teamId: teamId,
      title: title,
      builder: (settings) {
        final everyoneSelected = scope == GroupPermissionScope.invite
            ? settings.inviteScope == TeamInviteScope.everyone
            : settings.updateInfoScope == TeamUpdateScope.everyone;

        Future<void> select(bool everyone) async {
          final ok = await saveTeamSetting(
            context,
            ref,
            teamId,
            (repository) => scope == GroupPermissionScope.invite
                ? repository.setInviteScope(
                    teamId,
                    everyone
                        ? TeamInviteScope.everyone
                        : TeamInviteScope.admins,
                  )
                : repository.setUpdateInfoScope(
                    teamId,
                    everyone
                        ? TeamUpdateScope.everyone
                        : TeamUpdateScope.admins,
                  ),
          );
          if (ok && context.mounted) Navigator.of(context).maybePop();
        }

        return Scaffold(
          backgroundColor: ChatTheme.groupPageBackground,
          appBar: AppBar(
            backgroundColor: ChatTheme.groupPageBackground,
            surfaceTintColor: Colors.transparent,
            elevation: 0,
            centerTitle: true,
            leading: IconButton(
              onPressed: () => Navigator.of(context).maybePop(),
              icon: const Icon(Icons.chevron_left, size: 26),
              color: ChatTheme.incomingText,
            ),
            title: Text(
              title,
              style: TextStyle(
                fontSize: 17,
                fontWeight: FontWeight.w600,
                color: ChatTheme.incomingText,
              ),
            ),
          ),
          body: SafeArea(
            child: ListView(
              padding: const EdgeInsets.all(12),
              children: [
                SettingsCard(
                  title: title,
                  children: [
                    SettingsRow(
                      title: l10n.everyone,
                      height: 52,
                      onTap: () => select(true),
                      titleStyle: TextStyle(
                        fontSize: 15,
                        color: ChatTheme.incomingText,
                      ),
                      trailing: everyoneSelected
                          ? Icon(Icons.check,
                              size: 18, color: ChatTheme.primary)
                          : null,
                    ),
                    SettingsRow(
                      title: l10n.admins,
                      height: 52,
                      onTap: () => select(false),
                      titleStyle: TextStyle(
                        fontSize: 15,
                        color: ChatTheme.incomingText,
                      ),
                      trailing: everyoneSelected
                          ? null
                          : Icon(
                              Icons.check,
                              size: 18,
                              color: ChatTheme.primary,
                            ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
