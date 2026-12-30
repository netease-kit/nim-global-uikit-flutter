// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_theme.dart';
import 'group_avatar.dart';
import 'widgets/contact_avatar.dart';
import 'widgets/glass_controls.dart';

/// The second step of the group creation flow: avatar, group name and members.
class GroupCreationInfoPage extends StatelessWidget {
  const GroupCreationInfoPage({
    super.key,
    required this.members,
    required this.nameController,
    required this.avatar,
    required this.onBack,
    required this.onPickAvatar,
    required this.onDone,
    this.owner,
    this.creating = false,
  });

  final List<ContactSelectionEntry> members;
  final ContactSelectionEntry? owner;
  final TextEditingController nameController;
  final GroupAvatarSelection? avatar;
  final VoidCallback onBack;
  final VoidCallback onPickAvatar;
  final Future<void> Function() onDone;
  final bool creating;

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    final displayedMembers = <ContactSelectionEntry>[
      if (owner != null) owner!,
      for (final member in members)
        if (owner == null || member.accountId != owner!.accountId) member,
    ];
    return Scaffold(
      key: const ValueKey('group-creation-info'),
      backgroundColor: ContactTheme.pageBackground,
      appBar: AppBar(
        backgroundColor: ContactTheme.pageBackground,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        scrolledUnderElevation: 0,
        toolbarHeight: 60,
        automaticallyImplyLeading: false,
        titleSpacing: 0,
        title: Row(
          children: [
            Padding(
              padding: const EdgeInsetsDirectional.only(start: 12),
              child: ContactGlassCircleButton(
                key: const ValueKey('group-creation-back'),
                icon: 'assets/icons/ic_profile_back.svg',
                semanticLabel:
                    MaterialLocalizations.of(context).backButtonTooltip,
                onPressed: onBack,
              ),
            ),
            Expanded(
              child: Center(
                child: Text(
                  localizations.createGroupChat,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 17,
                    fontWeight: FontWeight.w600,
                    height: 26 / 17,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: ContactGlassPillButton(
                key: const ValueKey('group-creation-done'),
                label: localizations.done,
                busy: creating,
                onPressed: creating ? null : () => unawaited(onDone()),
              ),
            ),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _SectionTitle(title: localizations.groupName),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: Row(
              children: [
                _buildAvatarButton(localizations),
                const SizedBox(width: 8),
                Expanded(child: _buildNameField(localizations)),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _SectionTitle(
              title: localizations.members,
              count: displayedMembers.length,
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 8),
            child: _MembersGrid(members: displayedMembers),
          ),
        ],
      ),
    );
  }

  Widget _buildAvatarButton(ContactKitLocalizations localizations) {
    final selection = avatar;
    return Semantics(
      button: true,
      label: localizations.changeAvatar,
      child: GestureDetector(
        key: const ValueKey('group-creation-avatar'),
        behavior: HitTestBehavior.opaque,
        onTap: onPickAvatar,
        child: Container(
          width: 40,
          height: 40,
          alignment: Alignment.center,
          clipBehavior: Clip.antiAlias,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: ContactTheme.searchBackground,
          ),
          child: selection == null
              ? SvgPicture.asset(
                  'assets/icons/ic_group_camera.svg',
                  package: 'contact_kit',
                  width: 24,
                  height: 24,
                  colorFilter: ColorFilter.mode(
                    ContactTheme.primaryText,
                    BlendMode.srcIn,
                  ),
                )
              : GroupAvatarImage(selection: selection, size: 40),
        ),
      ),
    );
  }

  Widget _buildNameField(ContactKitLocalizations localizations) {
    return SizedBox(
      height: 40,
      child: TextField(
        key: const ValueKey('group-creation-name'),
        controller: nameController,
        inputFormatters: [
          LengthLimitingTextInputFormatter(teamNameMaxLength),
        ],
        textInputAction: TextInputAction.done,
        textAlignVertical: TextAlignVertical.center,
        style: TextStyle(
          color: ContactTheme.primaryText,
          fontSize: 15,
          height: 1.5,
        ),
        decoration: InputDecoration(
          hintText: localizations.groupNameHint,
          hintStyle: TextStyle(
            color: ContactTheme.searchPlaceholder,
            fontSize: 15,
            height: 1.5,
          ),
          isDense: true,
          filled: true,
          fillColor: ContactTheme.searchBackground,
          contentPadding: const EdgeInsets.symmetric(horizontal: 16),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide.none,
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20),
            borderSide: BorderSide(color: UIKitPalette.brand, width: 1),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title, this.count});

  final String title;
  final int? count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(bottom: BorderSide(color: ContactTheme.divider)),
      ),
      child: Row(
        children: [
          Flexible(
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ContactTheme.primaryText,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                height: 26 / 17,
              ),
            ),
          ),
          if (count != null) ...[
            const SizedBox(width: 4),
            Text(
              '$count',
              style: TextStyle(
                color: ContactTheme.primaryText,
                fontSize: 15,
                fontWeight: FontWeight.w600,
                height: 22 / 15,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _MembersGrid extends StatelessWidget {
  const _MembersGrid({required this.members});

  final List<ContactSelectionEntry> members;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        const columns = 5;
        const spacing = 12.0;
        final itemWidth =
            ((constraints.maxWidth - spacing * (columns - 1)) / columns)
                .floorToDouble();
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final member in members)
              SizedBox(
                key: ValueKey('group-member-item-${member.accountId}'),
                width: itemWidth,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ContactAvatar(
                      accountId: member.accountId,
                      title: member.title,
                      avatarUrl: member.avatarUrl,
                      size: 44,
                    ),
                    const SizedBox(height: 4),
                    Text(
                      member.title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ContactTheme.primaryText,
                        fontSize: 13,
                        height: 16 / 13,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}
