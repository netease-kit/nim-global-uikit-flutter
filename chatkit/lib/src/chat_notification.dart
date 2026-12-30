// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'chat_sender_identity.dart';

/// Whether the current account is muted in [teamId].
///
/// Mirrors the domestic client's group chat mute rule: normal members are
/// blocked when the owner sets "mute all", while the owner and managers keep
/// speaking; a server-side full mute blocks everyone. Failures fall back to
/// unmuted so the chat stays usable when team state is unavailable.
final chatMutedProvider =
    FutureProvider.autoDispose.family<bool, String>((ref, teamId) async {
  try {
    final settings = await ref.watch(teamSettingsProvider(teamId).future);
    return settings.isMutedForMe;
  } catch (_) {
    return false;
  }
});

/// Cache key for the sender/member names of one notification.
class ChatNotificationLookup {
  const ChatNotificationLookup({
    required this.teamId,
    required this.senderId,
    required this.notification,
  });

  final String teamId;
  final String senderId;
  final ChatNotification notification;

  @override
  bool operator ==(Object other) {
    return other is ChatNotificationLookup &&
        other.teamId == teamId &&
        other.senderId == senderId &&
        other.notification == notification;
  }

  @override
  int get hashCode => Object.hash(teamId, senderId, notification);
}

/// The names and group kind needed to render a notification sentence.
class ChatNotificationContent {
  const ChatNotificationContent({
    required this.names,
    required this.teamKind,
  });

  /// Account id to display name. Missing entries fall back to the account id.
  final Map<String, String> names;
  final TeamKind teamKind;
}

/// Resolves the sender and target display names for a notification.
final chatNotificationContentProvider = FutureProvider.autoDispose
    .family<ChatNotificationContent, ChatNotificationLookup>(
        (ref, lookup) async {
  // Watch every provider before the first await so Riverpod never sees a
  // dependency registered after the provider has started resolving.
  final settingsFuture = ref.watch(teamSettingsProvider(lookup.teamId).future);
  final accountIds = <String>{
    lookup.senderId,
    ...lookup.notification.targetIds,
  }.where((accountId) => accountId.isNotEmpty).toList(growable: false);
  final futures = <String, Future<String>>{
    for (final accountId in accountIds)
      accountId: ref
          .watch(
            chatSenderIdentityProvider(
              ChatSenderLookup(
                teamId: lookup.teamId,
                accountId: accountId,
              ),
            ).future,
          )
          .then(
            (identity) => identity.name,
            onError: (Object _) => accountId,
          ),
  };
  TeamKind teamKind = TeamKind.advanced;
  try {
    teamKind = (await settingsFuture).kind;
  } catch (_) {
    // A group-created notification still renders with the advanced wording.
  }
  final names = <String, String>{};
  for (final entry in futures.entries) {
    names[entry.key] = await entry.value;
  }
  return ChatNotificationContent(names: names, teamKind: teamKind);
});

/// Renders a notification payload with the same sentences as the domestic
/// client's `NotifyHelper`.
String formatChatNotification({
  required ChatKitLocalizations l10n,
  required ChatMessage message,
  required ChatNotificationContent content,
  String? currentAccountId,
}) {
  final notification = message.notification;
  if (notification == null) {
    final text = message.text?.trim() ?? '';
    return text.isEmpty ? l10n.chatNotificationUnknown : text;
  }

  String displayName(String accountId) {
    if (currentAccountId != null &&
        currentAccountId.isNotEmpty &&
        accountId == currentAccountId) {
      return l10n.me;
    }
    final name = content.names[accountId]?.trim() ?? '';
    return name.isEmpty ? accountId : name;
  }

  String joinedTargetNames({String? excludeAccountId}) {
    final seen = <String>{};
    final names = <String>[];
    for (final accountId in notification.targetIds) {
      if (accountId.isEmpty || accountId == excludeAccountId) {
        continue;
      }
      if (!seen.add(accountId)) {
        continue;
      }
      names.add(displayName(accountId));
    }
    return names.join(l10n.chatNotificationSeparator);
  }

  final sender = displayName(message.senderId);
  final targets = joinedTargetNames();
  final permission = notification.all ? l10n.everyone : l10n.admins;

  switch (notification.kind) {
    case ChatNotificationKind.teamInvite:
      final members = joinedTargetNames(excludeAccountId: message.senderId);
      return content.teamKind == TeamKind.discussion
          ? l10n.chatNotificationDiscussionInvite(sender, members)
          : l10n.chatNotificationTeamInvite(sender, members);
    case ChatNotificationKind.teamKick:
      return content.teamKind == TeamKind.discussion
          ? l10n.chatNotificationDiscussionRemove(targets)
          : l10n.chatNotificationTeamRemove(targets);
    case ChatNotificationKind.teamLeave:
      return content.teamKind == TeamKind.discussion
          ? l10n.chatNotificationDiscussionLeave(sender)
          : l10n.chatNotificationTeamLeave(sender);
    case ChatNotificationKind.teamDismiss:
      return l10n.chatNotificationTeamDismiss(sender);
    case ChatNotificationKind.teamUpdateName:
      return l10n.chatNotificationNameUpdated(
          sender, notification.teamName ?? '');
    case ChatNotificationKind.teamUpdateIntro:
      return l10n.chatNotificationIntroUpdated(sender);
    case ChatNotificationKind.teamUpdateAnnouncement:
      return l10n.chatNotificationAnnouncementUpdated(
        notification.announcement ?? '',
      );
    case ChatNotificationKind.teamJoinModeApply:
      return l10n.chatNotificationJoinModeApply(sender);
    case ChatNotificationKind.teamJoinModeFree:
      return l10n.chatNotificationJoinModeFree(sender);
    case ChatNotificationKind.teamJoinModeInviteOnly:
      return l10n.chatNotificationJoinModeInviteOnly;
    case ChatNotificationKind.teamUpdateExtension:
      return l10n.chatNotificationExtensionUpdated(
        notification.serverExtension ?? '',
      );
    case ChatNotificationKind.teamUpdateAvatar:
      return l10n.chatNotificationAvatarUpdated(sender);
    case ChatNotificationKind.teamUpdateInviteScope:
      return l10n.chatNotificationInviteScopeUpdated(sender, permission);
    case ChatNotificationKind.teamUpdateInfoScope:
      return l10n.chatNotificationInfoScopeUpdated(sender, permission);
    case ChatNotificationKind.teamUpdateAgreeModeAuth:
      return l10n.chatNotificationInviteeApprovalOn(sender);
    case ChatNotificationKind.teamUpdateAgreeModeNoAuth:
      return l10n.chatNotificationInviteeApprovalOff(sender);
    case ChatNotificationKind.teamUpdateExtensionMode:
      return l10n.chatNotificationExtensionScopeUpdated(permission);
    case ChatNotificationKind.teamUpdateChatBanned:
      return l10n.chatNotificationMuteAll;
    case ChatNotificationKind.teamUpdateChatUnbanned:
      return l10n.chatNotificationUnmuteAll;
    case ChatNotificationKind.teamApplyPass:
      return l10n.chatNotificationJoinApproved(targets);
    case ChatNotificationKind.teamOwnerTransfer:
      return l10n.chatNotificationOwnerTransferred(sender, targets);
    case ChatNotificationKind.teamAddManager:
      return l10n.chatNotificationManagerAdded(targets);
    case ChatNotificationKind.teamRemoveManager:
      return l10n.chatNotificationManagerRemoved(targets);
    case ChatNotificationKind.teamInviteAccept:
      return l10n.chatNotificationInviteAccepted(sender, targets);
    case ChatNotificationKind.teamMemberBanned:
      return l10n.chatNotificationMuted(targets);
    case ChatNotificationKind.teamMemberUnbanned:
      return l10n.chatNotificationUnmuted(targets);
    case ChatNotificationKind.teamAitAllPrivilegeAll:
      return l10n.chatNotificationAitAllEveryone;
    case ChatNotificationKind.teamAitAllPrivilegeManagers:
      return l10n.chatNotificationAitAllManagers;
    case ChatNotificationKind.unknown:
      final text = message.text?.trim() ?? '';
      return text.isEmpty ? l10n.chatNotificationUnknown : text;
  }
}
