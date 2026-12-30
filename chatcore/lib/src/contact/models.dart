// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

/// A friend row shown in the contacts list.
class FriendSummary {
  const FriendSummary({
    required this.accountId,
    required this.title,
    required this.avatarUrl,
    this.alias,
    this.online = false,
  });

  final String accountId;

  /// Display title: alias, then account name, then account id.
  final String title;

  /// The friend remark on its own, without the name fallback.
  ///
  /// Mention and picker surfaces need the remark separately because the group
  /// nickname still outranks the account name.
  final String? alias;

  final String? avatarUrl;
  final bool online;

  FriendSummary copyWith({
    String? title,
    String? avatarUrl,
    String? alias,
    bool? online,
  }) {
    return FriendSummary(
      accountId: accountId,
      title: title ?? this.title,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      alias: alias ?? this.alias,
      online: online ?? this.online,
    );
  }
}

/// The full profile of a friend or searched user.
class FriendProfile {
  const FriendProfile({
    required this.accountId,
    required this.alias,
    required this.name,
    required this.avatarUrl,
    required this.birthday,
    required this.mobile,
    required this.email,
    required this.signature,
    required this.isFriend,
    required this.isBlocked,
    this.online = false,
  });

  final String accountId;
  final String? alias;
  final String? name;
  final String? avatarUrl;
  final String? birthday;
  final String? mobile;
  final String? email;
  final String? signature;
  final bool isFriend;
  final bool isBlocked;
  final bool online;

  /// Remark first, then the account name, then the account id.
  ///
  /// An empty remark must fall through to [name]; `alias ?? name` alone would
  /// return the blank remark and skip the name entirely.
  String get title {
    for (final value in [alias, name]) {
      if (value != null && value.trim().isNotEmpty) {
        return value;
      }
    }
    return accountId;
  }

  FriendProfile copyWith({
    String? alias,
    String? name,
    String? avatarUrl,
    String? birthday,
    String? mobile,
    String? email,
    String? signature,
    bool? isFriend,
    bool? isBlocked,
    bool? online,
  }) {
    return FriendProfile(
      accountId: accountId,
      alias: alias ?? this.alias,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      birthday: birthday ?? this.birthday,
      mobile: mobile ?? this.mobile,
      email: email ?? this.email,
      signature: signature ?? this.signature,
      isFriend: isFriend ?? this.isFriend,
      isBlocked: isBlocked ?? this.isBlocked,
      online: online ?? this.online,
    );
  }
}

/// A team row shown in the joined team list or selector.
class TeamSummary {
  const TeamSummary({
    required this.teamId,
    required this.name,
    required this.avatarUrl,
  });

  final String teamId;
  final String name;
  final String? avatarUrl;
}

/// The full profile of a team.
class TeamProfile {
  const TeamProfile({
    required this.teamId,
    required this.name,
    required this.avatarUrl,
    required this.intro,
    required this.ownerAccountId,
    required this.memberCount,
    required this.isValid,
    required this.isJoined,
  });

  final String teamId;
  final String name;
  final String? avatarUrl;
  final String? intro;
  final String? ownerAccountId;
  final int memberCount;
  final bool isValid;
  final bool isJoined;
}

/// The two verification tabs.
enum VerificationTab { friend, team }

/// The status of one verification item.
enum VerificationStatus { pending, accepted, rejected, expired }

/// The originating action of a team verification item.
enum TeamVerificationAction {
  /// Someone applied to join the team.
  application,

  /// Someone invited the current account to join the team.
  invitation,

  /// A team admin rejected the current account's join application.
  rejectApplication,

  /// The invitee rejected the current account's invitation.
  rejectInvitation,
}

/// One row in the friend or team verification list.
class VerificationItem {
  const VerificationItem({
    required this.id,
    required this.tab,
    required this.targetId,
    required this.title,
    required this.avatarUrl,
    this.postscript,
    required this.status,
    required this.unread,
    required this.timestamp,
    this.teamAction,
  });

  final String id;
  final VerificationTab tab;
  final String targetId;
  final String title;
  final String? avatarUrl;
  final String? postscript;
  final VerificationStatus status;
  final bool unread;
  final int? timestamp;
  final TeamVerificationAction? teamAction;

  bool get isPending => status == VerificationStatus.pending;

  /// Whether the current account can accept or reject this pending item.
  bool get canRespond {
    if (!isPending) {
      return false;
    }
    if (tab == VerificationTab.friend) {
      return true;
    }
    return teamAction == TeamVerificationAction.application ||
        teamAction == TeamVerificationAction.invitation;
  }
}

/// One page of verification items.
class VerificationPageResult {
  const VerificationPageResult({
    required this.items,
    required this.offset,
    required this.finished,
  });

  final List<VerificationItem> items;
  final int offset;
  final bool finished;
}

/// A blocked user row.
class BlockedUser {
  const BlockedUser({
    required this.accountId,
    required this.title,
    required this.avatarUrl,
  });

  final String accountId;
  final String title;
  final String? avatarUrl;
}

/// The mode of a contact selector.
enum ContactSelectorMode { single, multiple, forward }

/// The tab set of a contact selector.
enum ContactSelectorTabs { friends, forward }

/// The visual presentation of a contact selector.
enum ContactSelectorPresentation {
  /// The original full-page selector and forward bottom sheet.
  standard,

  /// The Figma group-member picker used by the group creation flow.
  groupMember,

  /// The Figma group-member picker used by the group settings "Add Member"
  /// flow: the same picker with a different title and header confirmation
  /// action.
  groupMemberAdd,
}

/// The kind of team created from the conversation menu.
enum GroupKind { discussion, advanced }

/// The parameters for opening a contact selector.
class ContactSelectorRequest {
  const ContactSelectorRequest({
    required this.mode,
    required this.tabs,
    required this.maxSelection,
    this.excludedAccountIds = const <String>{},
  });

  final ContactSelectorMode mode;
  final ContactSelectorTabs tabs;
  final int maxSelection;
  final Set<String> excludedAccountIds;
}

/// One selected contact with the display data resolved by the selector.
class ContactSelectionEntry {
  const ContactSelectionEntry({
    required this.accountId,
    required this.title,
    this.avatarUrl,
  });

  final String accountId;

  /// The display name shown in the selector (remark or nickname).
  final String title;

  final String? avatarUrl;
}

/// The result returned by a contact selector.
class ContactSelectionResult {
  const ContactSelectionResult({
    this.accountIds = const <String>[],
    this.conversationIds = const <String>[],
    this.comment,
    this.selectedContacts = const <ContactSelectionEntry>[],
  });

  final List<String> accountIds;
  final List<String> conversationIds;

  /// Optional text to send together with a forwarded message.
  final String? comment;

  /// Selected contacts with display data, populated for friend selections.
  final List<ContactSelectionEntry> selectedContacts;
}

/// The result returned by the group creation service.
class GroupCreationResult {
  const GroupCreationResult({
    required this.teamId,
    required this.conversationId,
  });

  final String teamId;
  final String conversationId;
}

/// Group creation modes exposed without leaking NIM enums.
enum GroupJoinMode { free, apply, invite }

/// Group invitation agreement modes.
enum GroupAgreeMode { auth, noAuth }

/// Group invitation permission modes.
enum GroupInviteMode { manager, all }

/// Optional group creation settings.
class GroupCreationOptions {
  const GroupCreationOptions({
    this.name,
    this.memberLimit = 200,
    this.joinMode,
    this.agreeMode,
    this.inviteMode,
  });

  final String? name;
  final int memberLimit;
  final GroupJoinMode? joinMode;
  final GroupAgreeMode? agreeMode;
  final GroupInviteMode? inviteMode;
}

/// An error raised by the contacts data layer.
class ContactException implements Exception {
  const ContactException(this.code, this.message);

  final int code;
  final String message;

  @override
  String toString() => 'ContactException($code, $message)';
}
