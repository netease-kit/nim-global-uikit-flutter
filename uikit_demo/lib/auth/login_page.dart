// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'package:flutter/material.dart';

import '../l10n/generated/demo_localizations.dart';
import 'demo_auth_client.dart';
import 'demo_session.dart';
import 'login/forgot_password_page.dart';

/// The demo email login and registration page.
class LoginPage extends StatefulWidget {
  /// Creates a login page.
  const LoginPage({
    super.key,
    required this.authClient,
    required this.onLogin,
  });

  /// The auth service client.
  final DemoAuthClient authClient;

  /// Called after a successful email sign-in.
  final Future<void> Function(DemoSession session) onLogin;

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _codeController = TextEditingController();

  bool _registerMode = false;
  bool _busy = false;
  bool _sendingCode = false;
  String? _error;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = DemoLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(
        title: Text(
          _registerMode
              ? localizations.registerTitle
              : localizations.loginTitle,
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                textInputAction: TextInputAction.next,
                decoration: InputDecoration(
                  labelText: localizations.emailLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              const SizedBox(height: 16),
              if (_registerMode) ...[
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _codeController,
                        keyboardType: TextInputType.number,
                        textInputAction: TextInputAction.next,
                        decoration: InputDecoration(
                          labelText: localizations.codeLabel,
                          border: const OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    TextButton(
                      onPressed: _sendingCode ? null : _sendCode,
                      child: Text(localizations.sendCode),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
              ],
              TextField(
                controller: _passwordController,
                obscureText: true,
                textInputAction:
                    _registerMode ? TextInputAction.next : TextInputAction.done,
                onSubmitted: _registerMode ? null : (_) => _submit(),
                decoration: InputDecoration(
                  labelText: localizations.passwordLabel,
                  border: const OutlineInputBorder(),
                ),
              ),
              if (_registerMode) ...[
                const SizedBox(height: 16),
                TextField(
                  controller: _confirmPasswordController,
                  obscureText: true,
                  textInputAction: TextInputAction.done,
                  onSubmitted: (_) => _submit(),
                  decoration: InputDecoration(
                    labelText: localizations.confirmPasswordLabel,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ],
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(
                  _error!,
                  style:
                      const TextStyle(color: Color(0xFFE74646), fontSize: 13),
                ),
              ],
              const SizedBox(height: 20),
              SizedBox(
                height: 48,
                child: FilledButton(
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : Text(
                          _registerMode
                              ? localizations.registerButton
                              : localizations.loginButton,
                        ),
                ),
              ),
              if (!_registerMode)
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) =>
                                  ForgotPasswordPage(client: widget.authClient),
                            ),
                          ),
                  child: const Text('Forgot password'),
                ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: _busy
                    ? null
                    : () {
                        setState(() {
                          _registerMode = !_registerMode;
                          _error = null;
                        });
                      },
                child: Text(
                  _registerMode
                      ? localizations.switchToLogin
                      : localizations.switchToRegister,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    if (_busy) {
      return;
    }
    final localizations = DemoLocalizations.of(context)!;
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (!_isValidEmail(email)) {
      setState(() => _error = localizations.invalidEmail);
      return;
    }
    if (password.length < 8) {
      setState(() => _error = localizations.passwordTooShort);
      return;
    }
    if (_registerMode) {
      if (_codeController.text.trim().length < 4) {
        setState(() => _error = localizations.codeTooShort);
        return;
      }
      if (password != _confirmPasswordController.text) {
        setState(() => _error = localizations.passwordMismatch);
        return;
      }
      setState(() {
        _busy = true;
        _error = null;
      });
      try {
        await widget.authClient.register(
          email: email,
          password: password,
          confirmPassword: _confirmPasswordController.text,
          emailCode: _codeController.text.trim(),
        );
        if (!mounted) {
          return;
        }
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations.registerSuccess)),
        );
        setState(() {
          _registerMode = false;
          _error = null;
        });
      } on DemoAuthException catch (error) {
        if (mounted) {
          setState(() => _error = error.message);
        }
      } finally {
        if (mounted) {
          setState(() => _busy = false);
        }
      }
      return;
    }

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final session = await widget.authClient.login(
        email: email,
        password: password,
      );
      await widget.onLogin(session);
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

  Future<void> _sendCode() async {
    final localizations = DemoLocalizations.of(context)!;
    final email = _emailController.text.trim();
    if (!_isValidEmail(email)) {
      setState(() => _error = localizations.invalidEmail);
      return;
    }
    setState(() {
      _sendingCode = true;
      _error = null;
    });
    try {
      await widget.authClient.sendEmailCode(email);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(localizations.sendCode)),
        );
      }
    } on DemoAuthException catch (error) {
      if (mounted) {
        setState(() => _error = error.message);
      }
    } finally {
      if (mounted) {
        setState(() => _sendingCode = false);
      }
    }
  }

  bool _isValidEmail(String email) {
    return RegExp(r'^\w+([-+.]\w+)*@\w+([-.]\w+)*\.\w+([-.]\w+)*$')
        .hasMatch(email);
  }
}
