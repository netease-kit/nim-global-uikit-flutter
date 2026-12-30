// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../l10n/generated/demo_localizations.dart';
import '../settings/settings_pages.dart';
import '../theme/uikit_theme.dart';

/// The "Me" tab.
class MyPage extends ConsumerWidget {
  const MyPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = DemoLocalizations.of(context)!;
    final theme = UIKitTheme.of(context);
    final accountId = ref.watch(currentAccountIdProvider) ?? '';
    return ListView(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 24, 20, 16),
          child: Row(
            children: [
              CircleAvatar(
                radius: 30,
                backgroundColor: theme.brand.withValues(alpha: 0.15),
                child: Text(
                  accountId.isEmpty ? '?' : accountId.substring(0, 1),
                  style: TextStyle(
                    color: theme.brand,
                    fontSize: 24,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      accountId.isEmpty ? '-' : accountId,
                      style: TextStyle(
                        color: theme.textPrimary,
                        fontSize: 20,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '${localizations.accountId}: $accountId',
                      style: TextStyle(color: theme.textSecondary),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        _Entry(
          icon: Icons.person_outline,
          label: localizations.myProfile,
          onTap: () => context.pushNamed(UIKitRouteNames.myProfile),
        ),
        _Entry(
          icon: Icons.star_border,
          label: localizations.favorites,
          onTap: () => context.pushNamed(UIKitRouteNames.chatFavorites),
        ),
        _Entry(
          icon: Icons.info_outline,
          label: localizations.about,
          onTap: () => showAboutDialog(
            context: context,
            applicationName: localizations.appTitle,
            applicationVersion: '0.1.0',
          ),
        ),
        _Entry(
          icon: Icons.settings_outlined,
          label: localizations.settings,
          onTap: () => Navigator.of(context).push(
            MaterialPageRoute<void>(builder: (_) => const SettingPage()),
          ),
        ),
      ],
    );
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UIKitTheme.of(context);
    return ListTile(
      leading: Icon(icon, color: theme.brand),
      title: Text(label, style: TextStyle(color: theme.textPrimary)),
      trailing: Icon(Icons.chevron_right, color: theme.textSecondary),
      onTap: onTap,
    );
  }
}
