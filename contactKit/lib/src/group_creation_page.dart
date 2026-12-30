// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_selector_page.dart';
import 'contact_theme.dart';
import 'group_avatar.dart';
import 'group_avatar_picker_page.dart';
import 'group_creation_info_page.dart';

/// Resolves the signed-in user for the group creation member grid.
///
/// NIM automatically adds the creator to the new team as its owner and member;
/// this entry is only for the confirmation UI so the creator sees themselves
/// in the member list before the group is created.
final currentUserSelectionProvider =
    FutureProvider.autoDispose<ContactSelectionEntry?>((ref) async {
  final accountId = ref.watch(currentAccountIdProvider);
  if (accountId == null || accountId.isEmpty) {
    return null;
  }
  try {
    final profile = await ref
        .read(userProfileRepositoryProvider)
        .loadUserProfile(accountId);
    return ContactSelectionEntry(
      accountId: accountId,
      title: profile.title,
      avatarUrl: profile.avatarUrl,
    );
  } catch (_) {
    return ContactSelectionEntry(accountId: accountId, title: accountId);
  }
});

/// Builds the fallback team name from the selected member names.
///
/// At most three names are concatenated. [fallback] is used when no selected
/// member has a non-empty name.
String defaultGroupNameFor(
  Iterable<String> names, {
  required String separator,
  required String fallback,
}) {
  final joined = names
      .map((name) => name.trim())
      .where((name) => name.isNotEmpty)
      .take(3)
      .join(separator);
  return joined.isEmpty ? fallback : joined;
}

enum _GroupCreationStep { select, info }

/// Creates a discussion or advanced group in two steps: selecting members and
/// then filling in the group avatar and optional name.
class GroupCreationPage extends ConsumerStatefulWidget {
  const GroupCreationPage({
    super.key,
    required this.kind,
    required this.maxMembers,
  });

  final GroupKind kind;
  final int maxMembers;

  @override
  ConsumerState<GroupCreationPage> createState() => _GroupCreationPageState();
}

class _GroupCreationPageState extends ConsumerState<GroupCreationPage> {
  final _nameController = TextEditingController();
  _GroupCreationStep _step = _GroupCreationStep.select;
  List<ContactSelectionEntry> _members = const <ContactSelectionEntry>[];
  GroupAvatarSelection? _avatar;
  bool _creating = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  void _handleSelectionConfirmed(ContactSelectionResult result) {
    if (result.accountIds.isEmpty && result.selectedContacts.isEmpty) {
      return;
    }
    final members = result.selectedContacts.isNotEmpty
        ? result.selectedContacts
        : result.accountIds
            .map(
              (accountId) => ContactSelectionEntry(
                accountId: accountId,
                title: accountId,
              ),
            )
            .toList(growable: false);
    setState(() {
      _members = members;
      _step = _GroupCreationStep.info;
    });
  }

  Future<void> _pickAvatar() async {
    final selection = await GroupAvatarPickerPage.open(
      context,
      initial: _avatar,
    );
    if (!mounted || selection == null) {
      return;
    }
    setState(() => _avatar = selection);
  }

  Future<void> _createGroup() async {
    if (_creating || _members.isEmpty) {
      return;
    }
    setState(() => _creating = true);
    final localizations = ContactKitLocalizations.of(context)!;
    final typedName = _nameController.text.trim();
    final fallbackName = widget.kind == GroupKind.discussion
        ? localizations.discussionGroup
        : localizations.advancedGroup;
    final groupName = typedName.isNotEmpty
        ? typedName
        : defaultGroupNameFor(
            _members.map((member) => member.title),
            separator: localizations.memberNameSeparator,
            fallback: fallbackName,
          );
    final avatar = _avatar ??
        GroupAvatarSelection.preset(
          randomGroupAvatarPreset(),
        );
    try {
      final avatarPath = avatar.presetAsset != null
          ? await ref.read(groupAvatarAssetResolverProvider)(
              avatar.presetAsset!,
            )
          : avatar.filePath!;
      final created = await ref.read(groupCreationServiceProvider).createGroup(
            kind: widget.kind,
            memberIds: _members
                .map((member) => member.accountId)
                .toList(growable: false),
            name: groupName,
            avatarFilePath: avatarPath,
          );
      if (!mounted) {
        return;
      }
      context.pushReplacementNamed(
        UIKitRouteNames.chat,
        queryParameters: {
          UIKitRouteParams.conversationId: created.conversationId,
          UIKitRouteParams.conversationType: 'team',
        },
      );
    } catch (error, stackTrace) {
      debugPrint('Failed to create the group: $error');
      debugPrintStack(stackTrace: stackTrace);
      if (!mounted) {
        return;
      }
      setState(() => _creating = false);
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text(localizations.operationFailed),
            backgroundColor: ContactTheme.unread,
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final owner = ref.watch(currentUserSelectionProvider).valueOrNull;
    final infoPage = _step == _GroupCreationStep.info
        ? GroupCreationInfoPage(
            members: _members,
            owner: owner,
            nameController: _nameController,
            avatar: _avatar,
            creating: _creating,
            onBack: () => setState(() => _step = _GroupCreationStep.select),
            onPickAvatar: _pickAvatar,
            onDone: _createGroup,
          )
        : const SizedBox.shrink();
    return PopScope(
      canPop: _step == _GroupCreationStep.select,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) {
          return;
        }
        if (_step == _GroupCreationStep.info) {
          setState(() => _step = _GroupCreationStep.select);
        }
      },
      child: IndexedStack(
        index: _step == _GroupCreationStep.select ? 0 : 1,
        children: [
          ContactSelectorPage(
            request: ContactSelectorRequest(
              mode: ContactSelectorMode.multiple,
              tabs: ContactSelectorTabs.friends,
              maxSelection: widget.maxMembers,
            ),
            presentation: ContactSelectorPresentation.groupMember,
            onConfirm: (result) async => _handleSelectionConfirmed(result),
          ),
          infoPage,
        ],
      ),
    );
  }
}
