// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/demo_localizations.dart';
import '../demo_session.dart';
import '../demo_session_controller.dart';

/// Manual account ID + token login page.
class AccountLoginPage extends ConsumerStatefulWidget {
  const AccountLoginPage({super.key});

  @override
  ConsumerState<AccountLoginPage> createState() => _AccountLoginPageState();
}

class _AccountLoginPageState extends ConsumerState<AccountLoginPage> {
  final _account = TextEditingController();
  final _token = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _account.dispose();
    _token.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = DemoLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.accountLogin)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          TextField(
            controller: _account,
            decoration: InputDecoration(
              labelText: localizations.accidLabel,
            ),
          ),
          const SizedBox(height: 16),
          TextField(
            controller: _token,
            obscureText: true,
            decoration: InputDecoration(labelText: localizations.token),
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 24),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _busy ? null : _login,
              child: _busy
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    )
                  : Text(localizations.loginButton),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _login() async {
    final localizations = DemoLocalizations.of(context)!;
    final account = _account.text.trim();
    final token = _token.text.trim();
    if (account.isEmpty || token.isEmpty) {
      setState(() => _error = localizations.accountTokenRequired);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(demoSessionControllerProvider.notifier)
          .loginWithAccountToken(account, token);
    } on DemoAuthException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }
}
