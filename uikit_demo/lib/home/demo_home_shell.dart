// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:conversation_kit/conversation_kit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/demo_localizations.dart';
import '../settings/demo_settings_controller.dart';
import '../theme/uikit_theme.dart';
import 'demo_notification_router.dart';
import 'my_page.dart';

/// Three-tab demo shell: messages, contacts and me.
class DemoHomeShell extends ConsumerStatefulWidget {
  const DemoHomeShell({super.key});

  @override
  ConsumerState<DemoHomeShell> createState() => _DemoHomeShellState();
}

class _DemoHomeShellState extends ConsumerState<DemoHomeShell> {
  int _index = 0;
  late final DemoNotificationHandler _notificationHandler;

  @override
  void initState() {
    super.initState();
    _index = ref.read(demoSettingsControllerProvider).value?.tabIndex ?? 0;
    _notificationHandler = _openChatFromNotification;
    DemoNotificationRouter.register(_notificationHandler);
  }

  @override
  void dispose() {
    DemoNotificationRouter.unregister(_notificationHandler);
    super.dispose();
  }

  void _openChatFromNotification(String conversationId, String type) {
    if (!mounted) {
      return;
    }
    setState(() => _index = 0);
    ref.read(demoSettingsControllerProvider.notifier).setTabIndex(0);
    context.pushNamed(
      UIKitRouteNames.chat,
      queryParameters: {
        UIKitRouteParams.conversationId: conversationId,
        UIKitRouteParams.conversationType: type,
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final localizations = DemoLocalizations.of(context)!;
    final unread = ref.watch(totalUnreadCountProvider);
    final contactUnread =
        ref.watch(contactHomeControllerProvider).value?.unreadCount ?? 0;
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [
          ConversationPage(),
          ContactHomePage(),
          MyPage(),
        ],
      ),
      bottomNavigationBar: _DemoTabBar(
        index: _index,
        unread: unread,
        contactUnread: contactUnread,
        labels: [
          ConversationKitLocalizations.of(context)!.conversations,
          ContactKitLocalizations.of(context)!.contacts,
          localizations.me,
        ],
        onTap: (index) {
          setState(() => _index = index);
          ref.read(demoSettingsControllerProvider.notifier).setTabIndex(index);
        },
      ),
    );
  }
}

/// Figma's floating pill tab bar: the selected tab gets a soft capsule, the
/// others are plain grey icons with a label underneath.
class _DemoTabBar extends StatelessWidget {
  const _DemoTabBar({
    required this.index,
    required this.unread,
    required this.contactUnread,
    required this.labels,
    required this.onTap,
  });

  final int index;
  final int unread;
  final int contactUnread;
  final List<String> labels;
  final ValueChanged<int> onTap;

  static const _icons = ['tab_chat', 'tab_contacts', 'tab_setting'];

  @override
  Widget build(BuildContext context) {
    final theme = UIKitTheme.of(context);
    final isDefaultLight = UIKitPalette.isDefaultLight;
    return SafeArea(
      top: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: Container(
          height: 76,
          decoration: BoxDecoration(
            color: isDefaultLight ? Colors.white : theme.card,
            borderRadius: BorderRadius.circular(38),
            border: Border.all(
              color: isDefaultLight ? const Color(0xFFEDEDED) : theme.divider,
            ),
            boxShadow: const [
              BoxShadow(
                color: Color(0x14000000),
                blurRadius: 16,
                offset: Offset(0, 4),
              ),
            ],
          ),
          child: Row(
            children: [
              for (var i = 0; i < _icons.length; i++)
                Expanded(
                  child: _TabItem(
                    icon: _icons[i],
                    label: labels[i],
                    selected: i == index,
                    badge: i == 0 ? unread : (i == 1 ? contactUnread : 0),
                    onTap: () => onTap(i),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TabItem extends StatelessWidget {
  const _TabItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.badge,
    required this.onTap,
  });

  final String icon;
  final String label;
  final bool selected;
  final int badge;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(end: selected ? 1 : 0),
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOut,
          builder: (context, t, _) {
            final theme = UIKitTheme.of(context);
            final isDefaultLight = UIKitPalette.isDefaultLight;
            final selectedColor =
                isDefaultLight ? const Color(0xFF111111) : theme.textPrimary;
            final unselectedColor =
                isDefaultLight ? const Color(0xFF9A9A9F) : theme.textSecondary;
            final capsuleColor =
                isDefaultLight ? const Color(0xFFE9EBF1) : theme.surface;
            final badgeColor =
                isDefaultLight ? const Color(0xFFF24957) : theme.danger;
            final color = Color.lerp(unselectedColor, selectedColor, t)!;
            final capsule = Color.lerp(
              capsuleColor.withValues(alpha: 0),
              capsuleColor,
              t,
            )!;
            return Container(
              decoration: BoxDecoration(
                color: capsule,
                borderRadius: BorderRadius.circular(30),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Stack(
                    clipBehavior: Clip.none,
                    children: [
                      SvgPicture.asset(
                        'assets/tabs/$icon.svg',
                        package: null,
                        width: 28,
                        height: 28,
                        colorFilter: ColorFilter.mode(color, BlendMode.srcIn),
                      ),
                      if (badge > 0)
                        Positioned(
                          right: -2,
                          top: -2,
                          child: Container(
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: badgeColor,
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: t > .5 ? FontWeight.w600 : FontWeight.w400,
                      color: color,
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
