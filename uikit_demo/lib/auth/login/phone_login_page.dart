// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../l10n/generated/demo_localizations.dart';
import '../demo_auth_client.dart';
import '../demo_session.dart';
import '../demo_session_controller.dart';
import 'agreement_page.dart';
import 'region_select_page.dart';

/// Phone + verification code login page.
class PhoneLoginPage extends ConsumerStatefulWidget {
  const PhoneLoginPage({super.key});

  @override
  ConsumerState<PhoneLoginPage> createState() => _PhoneLoginPageState();
}

class _PhoneLoginPageState extends ConsumerState<PhoneLoginPage> {
  final _phone = TextEditingController();
  final _code = TextEditingController();
  late final DemoAuthClient _client;
  bool _busy = false;
  String? _error;
  String _regionCode = '+86';
  bool _agreed = false;

  @override
  void initState() {
    super.initState();
    _client = DemoAuthClient(store: DemoSessionStore(), lang: 'en');
  }

  @override
  void dispose() {
    _phone.dispose();
    _code.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = DemoLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.loginTitle)),
      body: ListView(
        padding: const EdgeInsets.all(24),
        children: [
          Row(
            children: [
              TextButton(
                onPressed: _pickRegion,
                child: Text(_regionCode),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: TextField(
                  controller: _phone,
                  keyboardType: TextInputType.phone,
                  decoration: InputDecoration(
                    labelText: localizations.phoneNumber,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _code,
                  keyboardType: TextInputType.number,
                  decoration: InputDecoration(
                    labelText: localizations.codeLabel,
                  ),
                ),
              ),
              TextButton(
                onPressed: _busy ? null : _sendCode,
                child: Text(localizations.getCode),
              ),
            ],
          ),
          if (_error != null) ...[
            const SizedBox(height: 12),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          CheckboxListTile(
            value: _agreed,
            onChanged: (value) => setState(() => _agreed = value ?? false),
            controlAffinity: ListTileControlAffinity.leading,
            title: Row(
              children: [
                Text(localizations.agreeTerms),
                TextButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const AgreementPage(),
                    ),
                  ),
                  child: Text(localizations.termsOfService),
                ),
              ],
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: FilledButton(
              onPressed: _busy || !_agreed ? null : _login,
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

  Future<void> _pickRegion() async {
    final region = await Navigator.of(context).push<Region>(
      MaterialPageRoute<Region>(builder: (_) => const RegionSelectPage()),
    );
    if (region != null && mounted) {
      setState(() => _regionCode = region.code);
    }
  }

  Future<void> _sendCode() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await _client.sendPhoneCode(
        phone: _phone.text.trim(),
        regionCode: _regionCode,
      );
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(DemoLocalizations.of(context)!.sendCode)),
        );
      }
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

  Future<void> _login() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(demoSessionControllerProvider.notifier).loginWithPhone(
            phone: _phone.text.trim(),
            code: _code.text.trim(),
            regionCode: _regionCode,
          );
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
