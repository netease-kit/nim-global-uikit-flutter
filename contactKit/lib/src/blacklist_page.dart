// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'blacklist_controller.dart';
import 'contact_config.dart';
import 'contact_theme.dart';
import 'widgets/contact_avatar.dart';
import 'widgets/glass_controls.dart';

/// The blacklist management page.
class BlacklistPage extends ConsumerWidget {
  const BlacklistPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = ContactKitLocalizations.of(context)!;
    final asyncState = ref.watch(blacklistControllerProvider);
    return Scaffold(
      backgroundColor: ContactTheme.pageBackground,
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            _BlacklistHeader(
              title: localizations.blacklistTitle,
              addLabel: localizations.addToBlacklist,
              onBack: () => _goBack(context),
              onAdd: () => _add(context, ref),
            ),
            Expanded(
              child: asyncState.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (error, stackTrace) => Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(localizations.loadFailed),
                      const SizedBox(height: 12),
                      FilledButton(
                        onPressed: () => ref
                            .read(blacklistControllerProvider.notifier)
                            .retry(),
                        child: Text(localizations.retry),
                      ),
                    ],
                  ),
                ),
                data: (users) {
                  if (users.isEmpty) {
                    return Center(
                      child: Text(
                        localizations.emptyBlacklist,
                        style: TextStyle(color: ContactTheme.secondaryText),
                      ),
                    );
                  }
                  return ListView.builder(
                    padding: EdgeInsets.only(
                      top: 4,
                      bottom: MediaQuery.paddingOf(context).bottom,
                    ),
                    itemCount: users.length,
                    itemBuilder: (context, index) {
                      final user = users[index];
                      return _BlacklistRow(
                        user: user,
                        unblockLabel: localizations.unblock,
                        onUnblock: () => _unblock(context, ref, user),
                      );
                    },
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _goBack(BuildContext context) {
    if (context.canPop()) {
      context.pop();
      return;
    }
    Navigator.of(context).maybePop();
  }

  Future<void> _add(BuildContext context, WidgetRef ref) async {
    final connected = ref.read(connectionStatusProvider);
    if (!connected) {
      _showNetwork(context);
      return;
    }
    final config = ref.read(contactKitConfigProvider);
    final result = await context.pushNamed<ContactSelectionResult>(
      UIKitRouteNames.contactSelector,
      queryParameters: {
        UIKitRouteParams.mode: ContactSelectorMode.multiple.name,
        UIKitRouteParams.tabs: ContactSelectorTabs.friends.name,
        UIKitRouteParams.maxSelection: '${config.selectorDefaultLimit}',
      },
    );
    if (result == null || result.accountIds.isEmpty || !context.mounted) {
      return;
    }
    try {
      await ref
          .read(blacklistControllerProvider.notifier)
          .block(result.accountIds);
    } catch (_) {
      if (context.mounted) {
        _showError(context);
      }
    }
  }

  Future<void> _unblock(
    BuildContext context,
    WidgetRef ref,
    BlockedUser user,
  ) async {
    try {
      await ref
          .read(blacklistControllerProvider.notifier)
          .unblock(user.accountId);
    } catch (_) {
      if (context.mounted) {
        _showError(context);
      }
    }
  }

  void _showError(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ContactKitLocalizations.of(context)!.operationFailed,
          ),
        ),
      );
  }

  void _showNetwork(BuildContext context) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            ContactKitLocalizations.of(context)!.networkUnavailable,
          ),
        ),
      );
  }
}

/// The 60pt glass navigation header shared by the contacts secondary pages.
///
/// It keeps the title centered while exposing the add-to-blacklist action on
/// the trailing side, matching the notifications and group list headers.
class _BlacklistHeader extends StatelessWidget {
  const _BlacklistHeader({
    required this.title,
    required this.addLabel,
    required this.onBack,
    required this.onAdd,
  });

  final String title;
  final String addLabel;
  final VoidCallback onBack;
  final VoidCallback onAdd;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 60,
      width: double.infinity,
      child: Stack(
        alignment: Alignment.center,
        children: [
          Padding(
            padding: const EdgeInsetsDirectional.symmetric(horizontal: 56),
            child: Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: ContactTheme.primaryText,
                fontSize: 17,
                fontWeight: FontWeight.w600,
                height: 1.5,
              ),
            ),
          ),
          PositionedDirectional(
            start: 12,
            child: ContactGlassCircleButton(
              key: const ValueKey('blacklist-back'),
              icon: 'assets/icons/ic_profile_back.svg',
              onPressed: onBack,
              semanticLabel:
                  MaterialLocalizations.of(context).backButtonTooltip,
            ),
          ),
          PositionedDirectional(
            end: 12,
            child: ContactGlassCircleButton(
              key: const ValueKey('blacklist-add'),
              icon: 'assets/icons/ic_members_add.svg',
              onPressed: onAdd,
              semanticLabel: addLabel,
            ),
          ),
        ],
      ),
    );
  }
}

/// A 64pt blocked user row with the shared avatar, title and unblock pill.
class _BlacklistRow extends StatelessWidget {
  const _BlacklistRow({
    required this.user,
    required this.unblockLabel,
    required this.onUnblock,
  });

  final BlockedUser user;
  final String unblockLabel;
  final VoidCallback onUnblock;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      key: ValueKey('blacklist-item-${user.accountId}'),
      height: 64,
      child: Padding(
        padding: const EdgeInsetsDirectional.symmetric(horizontal: 20),
        child: Row(
          children: [
            ContactAvatar(
              accountId: user.accountId,
              title: user.title,
              avatarUrl: user.avatarUrl,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Container(
                height: 64,
                alignment: AlignmentDirectional.centerStart,
                decoration: BoxDecoration(
                  border: Border(
                    bottom: BorderSide(color: ContactTheme.divider),
                  ),
                ),
                child: Text(
                  user.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: ContactTheme.primaryText,
                    fontSize: 15,
                    height: 22 / 15,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 8),
            _UnblockPillButton(
              key: ValueKey('blacklist-unblock-${user.accountId}'),
              label: unblockLabel,
              onTap: onUnblock,
            ),
          ],
        ),
      ),
    );
  }
}

/// The pill shaped action used for secondary list rows, e.g. `Unblock`.
class _UnblockPillButton extends StatelessWidget {
  const _UnblockPillButton({
    super.key,
    required this.label,
    required this.onTap,
  });

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: ContactTheme.requestPillBackground,
      borderRadius: BorderRadius.circular(9999),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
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
              color: ContactTheme.brand,
              fontSize: 15,
              height: 1.5,
            ),
          ),
        ),
      ),
    );
  }
}
