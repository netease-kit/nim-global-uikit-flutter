// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'add_friend_controller.dart';
import 'contact_theme.dart';
import 'widgets/contact_avatar.dart';
import 'widgets/search_controls.dart';

/// Searches people by account ID and leads to the friend profile page.
///
/// The page follows Figma node `24087-15376` (empty state) and
/// `24087-15505` (non-friend result). The search itself is an account ID
/// lookup; the name shown in the design board is only sample data.
class AddFriendPage extends ConsumerStatefulWidget {
  const AddFriendPage({super.key});

  @override
  ConsumerState<AddFriendPage> createState() => _AddFriendPageState();
}

class _AddFriendPageState extends ConsumerState<AddFriendPage> {
  final _controller = TextEditingController();
  String _query = '';
  bool _searched = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    final asyncState = ref.watch(addFriendControllerProvider);
    final profile = asyncState.valueOrNull;
    final loading = asyncState.isLoading;
    final failed = _searched && asyncState.hasError;
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      body: SafeArea(
        child: Column(
          children: [
            ContactSearchHeader(
              title: localizations.searchPeopleTitle,
              onBack: _goBack,
              backButtonKey: const ValueKey('people-search-back'),
            ),
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 20, 0),
              child: ContactSearchField(
                controller: _controller,
                hint: localizations.searchPeopleHint,
                showClear: _query.isNotEmpty,
                onChanged: _onChanged,
                onSubmitted: _onSubmitted,
                onClear: _clear,
                fieldKey: const ValueKey('people-search-field'),
                clearKey: const ValueKey('people-search-clear'),
              ),
            ),
            const SizedBox(height: 8),
            if (loading)
              const LinearProgressIndicator(minHeight: 2)
            else
              const SizedBox(height: 2),
            Expanded(
              child: _buildBody(
                localizations,
                profile: profile,
                loading: loading,
                failed: failed,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBody(
    ContactKitLocalizations localizations, {
    required FriendProfile? profile,
    required bool loading,
    required bool failed,
  }) {
    if (_query.trim().isEmpty) {
      return const SizedBox.shrink();
    }
    if (loading) {
      return const SizedBox.shrink();
    }
    if (failed) {
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Align(
          alignment: Alignment.topCenter,
          child: Text(
            localizations.searchFailed,
            style: TextStyle(color: ContactTheme.unread),
          ),
        ),
      );
    }
    if (profile == null) {
      if (!_searched) {
        return const SizedBox.shrink();
      }
      return Padding(
        padding: const EdgeInsets.all(32),
        child: Align(
          alignment: Alignment.topCenter,
          child: Text(
            localizations.userNotFound,
            style: TextStyle(color: ContactTheme.secondaryText),
          ),
        ),
      );
    }
    if (profile.isFriend) {
      return const SizedBox.shrink();
    }
    final isSelf = ref.read(currentAccountIdProvider) == profile.accountId;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 8),
      children: [
        _PeopleResultRow(
          profile: profile,
          localizations: localizations,
          showAddFriend: !profile.isFriend && !isSelf,
          onTap: () => _openProfile(profile),
          onAddFriend: () => _openProfile(profile),
        ),
      ],
    );
  }

  void _goBack() {
    if (context.canPop()) {
      context.pop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  void _onChanged(String value) {
    setState(() {
      _query = value;
      _searched = false;
    });
    ref.read(addFriendControllerProvider.notifier).clear();
  }

  void _onSubmitted(String value) {
    _search(value);
  }

  void _clear() {
    _controller.clear();
    ref.read(addFriendControllerProvider.notifier).clear();
    setState(() {
      _query = '';
      _searched = false;
    });
  }

  Future<void> _search(String value) async {
    final query = value.trim();
    if (query.isEmpty) {
      return;
    }
    if (!mounted) {
      return;
    }
    setState(() => _searched = true);
    final notifier = ref.read(addFriendControllerProvider.notifier);
    final profile = await notifier.search(query);
    if (!mounted || profile == null || !profile.isFriend) {
      return;
    }
    notifier.clear();
    setState(() => _searched = false);
    _openProfile(profile);
  }

  void _openProfile(FriendProfile profile) {
    final myAccountId = ref.read(currentAccountIdProvider);
    if (myAccountId != null && myAccountId == profile.accountId) {
      context.pushNamed(UIKitRouteNames.myProfile);
      return;
    }
    context.pushNamed(
      UIKitRouteNames.contactProfile,
      queryParameters: {UIKitRouteParams.accountId: profile.accountId},
    );
  }
}

class _PeopleResultRow extends StatelessWidget {
  const _PeopleResultRow({
    required this.profile,
    required this.localizations,
    required this.showAddFriend,
    required this.onTap,
    required this.onAddFriend,
  });

  final FriendProfile profile;
  final ContactKitLocalizations localizations;
  final bool showAddFriend;
  final VoidCallback onTap;
  final VoidCallback onAddFriend;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      key: ValueKey('people-search-result-${profile.accountId}'),
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
        child: Row(
          children: [
            ContactAvatar(
              accountId: profile.accountId,
              title: profile.title,
              avatarUrl: profile.avatarUrl,
              size: 40,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                padding: const EdgeInsetsDirectional.symmetric(vertical: 12),
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: ContactTheme.divider),
                  ),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ContactTheme.primaryText,
                              fontSize: 15,
                              height: 1.5,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${localizations.accountIdPrefix}${profile.accountId}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              color: ContactTheme.profileValueText,
                              fontSize: 13,
                              height: 15.6 / 13,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (showAddFriend) ...[
                      const SizedBox(width: 8),
                      _AddFriendPillButton(
                        label: localizations.addFriend,
                        onTap: onAddFriend,
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AddFriendPillButton extends StatelessWidget {
  const _AddFriendPillButton({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: UIKitPalette.brand,
      borderRadius: BorderRadius.circular(9999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        key: const ValueKey('people-search-add-friend'),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.symmetric(
            horizontal: 12,
            vertical: 4,
          ),
          child: Text(
            label,
            maxLines: 1,
            style: TextStyle(
              color: ContactTheme.brandForeground,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
