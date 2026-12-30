// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../chat_theme.dart';
import '../../../l10n/generated/chatkit_localizations.dart';
import 'group_edit_nav_bar.dart';

/// Renders [builder] once [teamSettingsProvider] resolves, with a shared
/// loading and failure surface for every group settings page.
class GroupSettingsGate extends ConsumerWidget {
  const GroupSettingsGate({
    super.key,
    required this.teamId,
    required this.builder,
    this.title,
    this.editStyle = false,
  });

  final String teamId;
  final Widget Function(TeamSettings settings) builder;
  final String? title;

  /// Uses the white text-editor surface and glass navigation while the
  /// settings are loading or failed.
  final bool editStyle;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final async = ref.watch(teamSettingsProvider(teamId));
    return async.when(
      data: builder,
      loading: () => _StatusScaffold(
        title: title,
        editStyle: editStyle,
        child: const _Loading(),
      ),
      error: (error, _) => _StatusScaffold(
        title: title,
        editStyle: editStyle,
        child: _ErrorBody(
          onRetry: () => ref.invalidate(teamSettingsProvider(teamId)),
        ),
      ),
    );
  }
}

class _StatusScaffold extends StatelessWidget {
  const _StatusScaffold({
    this.title,
    this.editStyle = false,
    required this.child,
  });

  final String? title;
  final bool editStyle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (editStyle) {
      return Scaffold(
        backgroundColor: ChatTheme.background,
        body: AnnotatedRegion<SystemUiOverlayStyle>(
          value: SystemUiOverlayStyle.dark,
          child: SafeArea(
            child: Column(
              children: [
                GroupEditNavBar(title: title ?? ''),
                Expanded(child: child),
              ],
            ),
          ),
        ),
      );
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
        title: title == null
            ? null
            : Text(
                title!,
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w600,
                  color: ChatTheme.incomingText,
                ),
              ),
      ),
      body: child,
    );
  }
}

class _Loading extends StatelessWidget {
  const _Loading();

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}

class _ErrorBody extends StatelessWidget {
  const _ErrorBody({required this.onRetry});

  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l10n = ChatKitLocalizations.of(context)!;
    return Center(
      child: TextButton(
        onPressed: onRetry,
        child: Text(
          l10n.operationFailed,
          textAlign: TextAlign.center,
          style: TextStyle(fontSize: 14, color: ChatTheme.secondaryText),
        ),
      ),
    );
  }
}
