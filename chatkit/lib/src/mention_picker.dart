// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'avatar.dart';
import 'chat_theme.dart';

/// One row of the @ picker.
class ChatMentionCandidate {
  const ChatMentionCandidate({
    required this.accountId,
    required this.name,
    required this.displayName,
    required this.avatarLabel,
    this.avatarUrl,
    this.isAll = false,
  });

  /// The account recorded in the `yxAitMsg` payload (`ait_all` for @all).
  final String accountId;

  /// The name inserted after `@`; it must match the mention text.
  final String name;

  /// The name rendered in the picker (friend remark when available).
  final String displayName;

  /// The source label for the avatar's initials fallback. Domestic uses the
  /// global account name, never the remark or group nickname.
  final String avatarLabel;

  final String? avatarUrl;
  final bool isAll;

  /// The token inserted into the composer, without the trailing space.
  String get token => '@$name';
}

/// The rows and capabilities needed by the @ picker.
class ChatMentionPickerData {
  const ChatMentionPickerData({
    this.members = const <ChatMentionCandidate>[],
    this.canMentionAll = false,
  });

  final List<ChatMentionCandidate> members;

  /// Whether the current account may @ every member.
  final bool canMentionAll;
}

/// Loads the group members that can be mentioned.
///
/// The roster carries the group nickname plus the global profile name/avatar;
/// the friend list only adds the remark used as the row label.
final chatMentionPickerProvider = FutureProvider.autoDispose
    .family<ChatMentionPickerData, String>((ref, teamId) async {
  final memberRepository = ref.read(chatTeamMemberRepositoryProvider);
  final accountId = ref.read(currentAccountIdProvider);

  final permissionFuture = memberRepository.canMentionAll(teamId, accountId);
  final members = await _loadMembers(memberRepository, teamId);
  var canMentionAll = false;
  try {
    canMentionAll = await permissionFuture;
  } catch (_) {
    // Keep @all hidden when the privilege cannot be resolved.
  }

  FriendRepository? friends;
  try {
    friends = ref.read(friendRepositoryProvider);
  } catch (_) {
    // Members still render without remarks or avatars.
  }
  final profiles = await _loadProfiles(friends, members);
  return ChatMentionPickerData(
    members: buildChatMentionCandidates(
      members: members,
      profiles: profiles,
      currentAccountId: accountId,
    ),
    canMentionAll: canMentionAll,
  );
});

/// Builds the picker rows with the domestic display priority.
///
/// Display name: friend remark > group nickname > account name > account id.
/// Mention token: group nickname > account name > account id.
/// Avatar: the global profile picture; initials fall back to the account name.
List<ChatMentionCandidate> buildChatMentionCandidates({
  required List<ChatTeamMember> members,
  required Map<String, FriendSummary> profiles,
  String? currentAccountId,
}) {
  final candidates = <ChatMentionCandidate>[];
  for (final member in members) {
    // Mentioning yourself is not a product case, and the domestic picker
    // hides the current account too.
    if (member.accountId == currentAccountId) {
      continue;
    }
    final profile = profiles[member.accountId];
    // Only the remark itself outranks the group nickname; `FriendSummary.title`
    // may already fall back to the account name.
    final alias = profile?.alias?.trim() ?? '';
    candidates.add(
      ChatMentionCandidate(
        accountId: member.accountId,
        name: member.mentionName,
        displayName: alias.isNotEmpty ? alias : member.mentionName,
        avatarLabel: member.avatarLabel,
        avatarUrl: member.avatarUrl ?? profile?.avatarUrl,
      ),
    );
  }
  return candidates;
}

Future<List<ChatTeamMember>> _loadMembers(
  ChatTeamMemberRepository repository,
  String teamId,
) async {
  try {
    return await repository.loadMembers(teamId);
  } catch (_) {
    return const <ChatTeamMember>[];
  }
}

Future<Map<String, FriendSummary>> _loadProfiles(
  FriendRepository? repository,
  List<ChatTeamMember> members,
) async {
  if (members.isEmpty || repository == null) {
    return const <String, FriendSummary>{};
  }
  try {
    final friends = await repository.loadFriends();
    final byId = <String, FriendSummary>{
      for (final friend in friends) friend.accountId: friend,
    };
    return <String, FriendSummary>{
      for (final member in members)
        if (byId.containsKey(member.accountId))
          member.accountId: byId[member.accountId]!,
    };
  } catch (_) {
    return const <String, FriendSummary>{};
  }
}

/// Opens the @ member picker and resolves to the chosen candidate.
Future<ChatMentionCandidate?> showChatMentionPicker(
  BuildContext context, {
  required String teamId,
}) {
  return showModalBottomSheet<ChatMentionCandidate>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: const Color(0x66000000),
    builder: (context) => _MentionPickerSheet(teamId: teamId),
  );
}

class _MentionPickerSheet extends ConsumerStatefulWidget {
  const _MentionPickerSheet({required this.teamId});

  final String teamId;

  @override
  ConsumerState<_MentionPickerSheet> createState() =>
      _MentionPickerSheetState();
}

class _MentionPickerSheetState extends ConsumerState<_MentionPickerSheet> {
  final _searchController = TextEditingController();
  final _searchFocusNode = FocusNode();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    _searchFocusNode.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    final data = ref.watch(chatMentionPickerProvider(widget.teamId));
    // The search field takes focus as soon as the sheet opens so the user can
    // keep typing the name after "@". Lift the sheet above the keyboard.
    final keyboard = MediaQuery.viewInsetsOf(context).bottom;
    final availableHeight = MediaQuery.sizeOf(context).height - keyboard;
    return AnimatedPadding(
      duration: const Duration(milliseconds: 200),
      curve: Curves.easeOut,
      padding: EdgeInsets.only(bottom: keyboard),
      child: Container(
        constraints: BoxConstraints(maxHeight: availableHeight * 0.78),
        decoration: BoxDecoration(
          color: ChatTheme.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.only(top: 12, bottom: 12),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _searchField(localizations),
                Flexible(
                  child: data.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: SizedBox.square(
                          dimension: 24,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    error: (error, _) => _empty(localizations.noSearchResults),
                    data: (value) => _list(context, localizations, value),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _searchField(ChatKitLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: SizedBox(
        height: 40,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: ChatTheme.inputBackground,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 15),
            child: Row(
              children: [
                SvgPicture.asset(
                  'assets/icons/chat_search.svg',
                  package: 'chatkit',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    ChatTheme.secondaryText,
                    BlendMode.srcIn,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    key: const ValueKey('chat-mention-search'),
                    controller: _searchController,
                    focusNode: _searchFocusNode,
                    autofocus: true,
                    onChanged: (value) => setState(() => _query = value),
                    textAlignVertical: TextAlignVertical.center,
                    style: TextStyle(
                      fontSize: 13,
                      color: ChatTheme.incomingText,
                    ),
                    decoration: InputDecoration(
                      hintText: localizations.searchHint,
                      hintStyle: TextStyle(
                        fontSize: 13,
                        color: ChatTheme.secondaryText,
                      ),
                      border: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _list(
    BuildContext context,
    ChatKitLocalizations localizations,
    ChatMentionPickerData data,
  ) {
    final query = _query.trim().toLowerCase();
    final matching = data.members
        .where(
          (member) =>
              query.isEmpty ||
              member.displayName.toLowerCase().contains(query) ||
              member.name.toLowerCase().contains(query) ||
              member.accountId.toLowerCase().contains(query),
        )
        .toList(growable: false);
    final showAll = data.canMentionAll && query.isEmpty;
    final children = <Widget>[];
    if (showAll) {
      children.add(
        _MentionMemberRow(
          key: const ValueKey('chat-mention-all'),
          title: localizations.mentionAll,
          leading: SvgPicture.asset(
            'assets/icons/chat_mention_all.svg',
            package: 'chatkit',
            width: 40,
            height: 40,
          ),
          showDivider: false,
          onTap: () => Navigator.of(context).pop(
            ChatMentionCandidate(
              accountId: mentionAllAccountId,
              name: localizations.mentionAll,
              displayName: localizations.mentionAll,
              avatarLabel: localizations.mentionAll,
              isAll: true,
            ),
          ),
        ),
      );
    }
    if (matching.isEmpty) {
      if (children.isEmpty) {
        return _empty(localizations.noSearchResults);
      }
      return ListView(children: children);
    }
    final groups = <String, List<ChatMentionCandidate>>{};
    for (final member in matching) {
      final key = _sectionOf(member.displayName);
      groups.putIfAbsent(key, () => <ChatMentionCandidate>[]).add(member);
    }
    final keys = groups.keys.toList()..sort();
    for (final key in keys) {
      children.add(_sectionHeader(key));
      for (final member in groups[key]!) {
        children.add(
          _MentionMemberRow(
            key: ValueKey('chat-mention-${member.accountId}'),
            title: member.displayName,
            leading: ChatAvatar(
              title: member.avatarLabel,
              avatarUrl: member.avatarUrl,
              size: 40,
            ),
            showDivider: true,
            onTap: () => Navigator.of(context).pop(member),
          ),
        );
      }
    }
    return ListView(
      padding: EdgeInsets.zero,
      children: children,
    );
  }

  Widget _empty(String message) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 48),
      child: Center(
        child: Text(
          message,
          style: TextStyle(fontSize: 14, color: ChatTheme.secondaryText),
        ),
      ),
    );
  }

  Widget _sectionHeader(String letter) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 20),
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: BorderSide(color: ChatTheme.divider, width: 1),
        ),
      ),
      child: Text(
        letter,
        style: TextStyle(
          fontSize: 12,
          height: 1.5,
          color: ChatTheme.incomingText.withValues(alpha: .6),
        ),
      ),
    );
  }

  static String _sectionOf(String name) {
    final trimmed = name.trim();
    if (trimmed.isEmpty) {
      return '#';
    }
    final rune = trimmed.runes.first;
    // Chinese, Japanese and Korean names get their own first-character index
    // instead of collapsing into a single "#" bucket.
    if (rune >= 0x2E80) {
      return String.fromCharCode(rune).toUpperCase();
    }
    final first = String.fromCharCode(rune).toUpperCase();
    return RegExp(r'[A-Z]').hasMatch(first) ? first : '#';
  }
}

class _MentionMemberRow extends StatelessWidget {
  const _MentionMemberRow({
    super.key,
    required this.title,
    required this.leading,
    required this.showDivider,
    required this.onTap,
  });

  final String title;
  final Widget leading;
  final bool showDivider;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 64,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Row(
            children: [
              SizedBox.square(dimension: 40, child: leading),
              const SizedBox(width: 12),
              Expanded(
                child: SizedBox(
                  height: 64,
                  child: Column(
                    children: [
                      Expanded(
                        child: Align(
                          alignment: Alignment.centerLeft,
                          child: Text(
                            title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 17,
                              color: ChatTheme.incomingText,
                            ),
                          ),
                        ),
                      ),
                      if (showDivider)
                        Container(
                          height: 1,
                          color: ChatTheme.divider,
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
