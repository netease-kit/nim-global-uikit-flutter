// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../auth/demo_session_controller.dart';
import '../config/demo_config_store.dart';
import '../l10n/generated/demo_localizations.dart';
import 'demo_settings_controller.dart';
import 'demo_settings_repository.dart';

class SettingPage extends ConsumerWidget {
  const SettingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = DemoLocalizations.of(context)!;
    final data = ref.watch(demoSettingsControllerProvider).value ??
        const DemoSettingsData();
    final controller = ref.read(demoSettingsControllerProvider.notifier);
    Future<void> update(Future<void> Function() action) async {
      try {
        await action();
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(localizations.settings)),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text(localizations.messageReadReceipts),
            value: data.readReceipt,
            onChanged: (value) =>
                update(() => controller.setReadReceipt(value)),
          ),
          SwitchListTile(
            title: Text(localizations.earpieceMode),
            value: data.earpieceMode,
            onChanged: (value) =>
                update(() => controller.setEarpieceMode(value)),
          ),
          _Entry(
            label: localizations.messageNotifications,
            onTap: () => _push(context, const NotifySettingPage()),
          ),
          _Entry(
            label: localizations.appearance,
            onTap: () => _push(context, const AppearancePage()),
          ),
          _Entry(
            label: localizations.language,
            onTap: () => _push(context, const LanguageSettingPage()),
          ),
          _Entry(
            label: localizations.clearCache,
            onTap: () => _push(context, const ClearCachePage()),
          ),
          _Entry(
            label: localizations.privateConfiguration,
            onTap: () => _push(context, const PrivateConfigPage()),
          ),
          _Entry(
            label: localizations.pushConfiguration,
            onTap: () => _push(context, const PushConfigPage()),
          ),
          _Entry(
            label: localizations.translation,
            onTap: () => _push(context, const TranslationSettingPage()),
          ),
          ListTile(
            title: Text(
              localizations.logout,
              style: const TextStyle(color: Colors.red),
            ),
            onTap: () => _logout(context, ref),
          ),
        ],
      ),
    );
  }

  void _push(BuildContext context, Widget page) {
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  Future<void> _logout(BuildContext context, WidgetRef ref) async {
    final localizations = DemoLocalizations.of(context)!;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.signOut),
        content: Text(localizations.signOut),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(localizations.signOut),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(demoSessionControllerProvider.notifier).logout();
    }
  }
}

class _Entry extends StatelessWidget {
  const _Entry({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      title: Text(label),
      trailing: const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}

class NotifySettingPage extends ConsumerWidget {
  const NotifySettingPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = DemoLocalizations.of(context)!;
    final data = ref.watch(demoSettingsControllerProvider).value ??
        const DemoSettingsData();
    final controller = ref.read(demoSettingsControllerProvider.notifier);
    Future<void> update(Future<void> Function() action) async {
      try {
        await action();
      } catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(error.toString())),
          );
        }
      }
    }

    return Scaffold(
      appBar: AppBar(title: Text(localizations.messageNotifications)),
      body: ListView(
        children: [
          SwitchListTile(
            title: Text(localizations.newMessageNotification),
            value: data.notificationEnabled,
            onChanged: (value) =>
                update(() => controller.setNotificationEnabled(value)),
          ),
          SwitchListTile(
            title: Text(localizations.ring),
            value: data.ringEnabled,
            onChanged: (value) =>
                update(() => controller.setRingEnabled(value)),
          ),
          SwitchListTile(
            title: Text(localizations.vibrate),
            value: data.vibrateEnabled,
            onChanged: (value) =>
                update(() => controller.setVibrateEnabled(value)),
          ),
          SwitchListTile(
            title: Text(localizations.showNotificationDetails),
            value: data.notificationDetail,
            onChanged: (value) =>
                update(() => controller.setNotificationDetail(value)),
          ),
        ],
      ),
    );
  }
}

class LanguageSettingPage extends ConsumerStatefulWidget {
  const LanguageSettingPage({super.key});

  @override
  ConsumerState<LanguageSettingPage> createState() =>
      _LanguageSettingPageState();
}

class _LanguageSettingPageState extends ConsumerState<LanguageSettingPage> {
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final localizations = DemoLocalizations.of(context)!;
    final data = ref.watch(demoSettingsControllerProvider).value ??
        const DemoSettingsData();
    final selected = _selected ?? data.localeCode;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.language)),
      body: ListView(
        children: [
          ListTile(
            title: Text(localizations.followSystem),
            trailing: selected == 'system' ? const Icon(Icons.check) : null,
            onTap: () => setState(() => _selected = 'system'),
          ),
          ListTile(
            title: Text(localizations.chinese),
            trailing: selected == 'zh' ? const Icon(Icons.check) : null,
            onTap: () => setState(() => _selected = 'zh'),
          ),
          ListTile(
            title: Text(localizations.english),
            trailing: selected == 'en' ? const Icon(Icons.check) : null,
            onTap: () => setState(() => _selected = 'en'),
          ),
          ListTile(
            title: Text(localizations.french),
            trailing: selected == 'fr' ? const Icon(Icons.check) : null,
            onTap: () => setState(() => _selected = 'fr'),
          ),
          ListTile(
            title: Text(localizations.japanese),
            trailing: selected == 'ja' ? const Icon(Icons.check) : null,
            onTap: () => setState(() => _selected = 'ja'),
          ),
          ListTile(
            title: Text(localizations.arabic),
            trailing: selected == 'ar' ? const Icon(Icons.check) : null,
            onTap: () => setState(() => _selected = 'ar'),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () async {
                await ref
                    .read(demoSettingsControllerProvider.notifier)
                    .setLocale(selected);
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: Text(localizations.save),
            ),
          ),
        ],
      ),
    );
  }
}

class TranslationSettingPage extends ConsumerStatefulWidget {
  const TranslationSettingPage({super.key});

  @override
  ConsumerState<TranslationSettingPage> createState() =>
      _TranslationSettingPageState();
}

class _TranslationSettingPageState
    extends ConsumerState<TranslationSettingPage> {
  String? _target;

  static const _languages = <String, String>{
    'zh': '中文',
    'en': 'English',
    'ja': '日本語',
    'ko': '한국어',
    'fr': 'Français',
    'de': 'Deutsch',
    'es': 'Español',
    'it': 'Italiano',
    'pt': 'Português',
    'ru': 'Русский',
    'ar': 'العربية',
    'th': 'ไทย',
    'vi': 'Tiếng Việt',
    'id': 'Bahasa Indonesia',
  };

  @override
  Widget build(BuildContext context) {
    final localizations = DemoLocalizations.of(context)!;
    final data = ref.watch(demoSettingsControllerProvider).value ??
        const DemoSettingsData();
    final target = _target ?? data.translationTarget;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.translation)),
      body: ListView(
        children: [
          ListTile(
            title: Text(localizations.targetLanguage),
            subtitle: Text(_languages[target] ?? target),
            trailing: const Icon(Icons.chevron_right),
            onTap: () async {
              final selected = await showDialog<String>(
                context: context,
                builder: (context) => SimpleDialog(
                  title: Text(localizations.selectLanguage),
                  children: [
                    for (final entry in _languages.entries)
                      SimpleDialogOption(
                        onPressed: () => Navigator.of(context).pop(entry.key),
                        child: Text(entry.value),
                      ),
                  ],
                ),
              );
              if (selected != null) {
                setState(() => _target = selected);
              }
            },
          ),
          SwitchListTile(
            title: Text(localizations.autoTranslate),
            value: data.autoTranslate,
            onChanged: (value) => ref
                .read(demoSettingsControllerProvider.notifier)
                .setAutoTranslate(value),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: FilledButton(
              onPressed: () async {
                await ref
                    .read(demoSettingsControllerProvider.notifier)
                    .setTranslationTarget(target);
                if (context.mounted) {
                  Navigator.of(context).pop();
                }
              },
              child: Text(localizations.save),
            ),
          ),
        ],
      ),
    );
  }
}

class ClearCachePage extends StatefulWidget {
  const ClearCachePage({super.key});

  @override
  State<ClearCachePage> createState() => _ClearCachePageState();
}

class _ClearCachePageState extends State<ClearCachePage> {
  int _bytes = 0;

  @override
  void initState() {
    super.initState();
    _calculate();
  }

  Future<void> _calculate() async {
    try {
      final directory = await getApplicationCacheDirectory();
      var total = 0;
      await for (final entity in directory.list(recursive: true)) {
        if (entity is File) {
          total += await entity.length();
        }
      }
      if (mounted) {
        setState(() => _bytes = total);
      }
    } catch (_) {
      if (mounted) {
        setState(() => _bytes = 0);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = DemoLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.clearCache)),
      body: ListView(
        children: [
          ListTile(
            title: Text(localizations.cacheSize),
            trailing: Text(_format(_bytes)),
          ),
          ListTile(
            title: Text(localizations.clearSdkCache),
            onTap: () async {
              try {
                final directory = await getApplicationCacheDirectory();
                if (await directory.exists()) {
                  await directory.delete(recursive: true);
                }
              } catch (_) {}
              await _calculate();
            },
          ),
          ListTile(
            title: Text(localizations.clearChatHistory),
            onTap: () async {
              if (!await _confirm(context)) {
                return;
              }
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(content: Text(localizations.chatHistoryCleared)),
                );
              }
            },
          ),
        ],
      ),
    );
  }

  Future<bool> _confirm(BuildContext context) async {
    final localizations = DemoLocalizations.of(context)!;
    final result = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(DemoLocalizations.of(context)!.clearChatHistory),
        content: Text(DemoLocalizations.of(context)!.clearChatHistoryConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(localizations.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(DemoLocalizations.of(context)!.clear),
          ),
        ],
      ),
    );
    return result == true;
  }

  String _format(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    }
    if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(1)} KB';
    }
    return '${(bytes / 1024 / 1024).toStringAsFixed(1)} MB';
  }
}

class AppearancePage extends ConsumerWidget {
  const AppearancePage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final localizations = DemoLocalizations.of(context)!;
    final data = ref.watch(demoSettingsControllerProvider).value ??
        const DemoSettingsData();
    final mode = themeModeFromName(data.themeMode);
    final controller = ref.read(demoSettingsControllerProvider.notifier);
    return Scaffold(
      appBar: AppBar(title: Text(localizations.appearance)),
      body: ListView(
        children: [
          for (final value in ThemeMode.values)
            ListTile(
              title: Text(
                value == ThemeMode.light
                    ? localizations.light
                    : value == ThemeMode.dark
                        ? localizations.dark
                        : localizations.system,
              ),
              trailing: mode == value ? const Icon(Icons.check) : null,
              onTap: () {
                controller.setThemeMode(value);
              },
            ),
          const Divider(),
          ListTile(
            title: Text(localizations.skin),
            subtitle: Text(
              data.skin == 'demo'
                  ? localizations.demoSkin
                  : localizations.defaultSkin,
            ),
          ),
          for (final entry in <String, String>{
            'default': localizations.defaultSkin,
            'demo': localizations.demoSkin,
          }.entries)
            ListTile(
              contentPadding: const EdgeInsetsDirectional.only(
                start: 32,
                end: 16,
              ),
              title: Text(entry.value),
              trailing: data.skin == entry.key ? const Icon(Icons.check) : null,
              onTap: () => controller.setSkin(entry.key),
            ),
        ],
      ),
    );
  }
}

class PrivateConfigPage extends ConsumerStatefulWidget {
  const PrivateConfigPage({super.key});

  @override
  ConsumerState<PrivateConfigPage> createState() => _PrivateConfigPageState();
}

class _PrivateConfigPageState extends ConsumerState<PrivateConfigPage> {
  final _appkey = TextEditingController();
  final _link = TextEditingController();
  final _lbs = TextEditingController();
  final _nosLbs = TextEditingController();
  final _nosUploader = TextEditingController();
  final _nosUploaderHost = TextEditingController();
  final _nosDownloader = TextEditingController();
  final _module = TextEditingController();
  final _json = TextEditingController();
  bool _enabled = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final config = await ref.read(demoConfigStoreProvider).readPrivateConfig();
    if (!mounted || config == null) {
      return;
    }
    setState(() {
      _enabled = true;
      _appkey.text = config.appkey;
      _link.text = config.link;
      _lbs.text = config.lbs;
      _nosLbs.text = config.nosLbs;
      _nosUploader.text = config.nosUploader;
      _nosUploaderHost.text = config.nosUploaderHost;
      _nosDownloader.text = config.nosDownloader;
      _module.text = config.module;
      _json.text = const JsonEncoder.withIndent('  ').convert(config.toJson());
    });
  }

  @override
  void dispose() {
    for (final controller in [
      _appkey,
      _link,
      _lbs,
      _nosLbs,
      _nosUploader,
      _nosUploaderHost,
      _nosDownloader,
      _module,
      _json,
    ]) {
      controller.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Private configuration')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Enable private configuration'),
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
          ),
          _field('appkey', _appkey),
          _field('link', _link),
          _field('lbs', _lbs),
          _field('nos_lbs', _nosLbs),
          _field('nos_uploader', _nosUploader),
          _field('nos_uploader_host', _nosUploaderHost),
          _field('nos_downloader', _nosDownloader),
          _field('module', _module),
          const SizedBox(height: 12),
          TextField(
            controller: _json,
            minLines: 6,
            maxLines: 12,
            decoration: const InputDecoration(
              labelText: 'JSON configuration',
              border: OutlineInputBorder(),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 8),
            Text(_error!, style: const TextStyle(color: Colors.red)),
          ],
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _enabled ? _save : null,
            child: const Text('Save and restart'),
          ),
        ],
      ),
    );
  }

  Widget _field(String label, TextEditingController controller) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          labelText: label,
          suffixIcon: IconButton(
            icon: const Icon(Icons.clear),
            onPressed: controller.clear,
          ),
        ),
      ),
    );
  }

  Future<void> _save() async {
    final localizations = DemoLocalizations.of(context)!;
    DemoPrivateConfig config;
    final jsonText = _json.text.trim();
    if (jsonText.isNotEmpty) {
      try {
        final decoded = jsonDecode(jsonText);
        if (decoded is! Map<String, dynamic>) {
          throw const FormatException('JSON must be an object');
        }
        config = DemoPrivateConfig.fromJson(decoded);
      } catch (error) {
        setState(() => _error = 'Invalid JSON: $error');
        return;
      }
    } else {
      config = DemoPrivateConfig(
        appkey: _appkey.text.trim(),
        link: _link.text.trim(),
        lbs: _lbs.text.trim(),
        nosLbs: _nosLbs.text.trim(),
        nosUploader: _nosUploader.text.trim(),
        nosUploaderHost: _nosUploaderHost.text.trim(),
        nosDownloader: _nosDownloader.text.trim(),
        module: _module.text.trim(),
      );
    }
    await ref.read(demoConfigStoreProvider).savePrivateConfig(config);
    if (!mounted) {
      return;
    }
    final restart = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart required'),
        content: const Text(
          'Private configuration is saved. Sign out and restart the app to apply it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Later'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(localizations.signOut),
          ),
        ],
      ),
    );
    if (restart == true) {
      await ref.read(demoSessionControllerProvider.notifier).logout();
    }
  }
}

class PushConfigPage extends ConsumerStatefulWidget {
  const PushConfigPage({super.key});

  @override
  ConsumerState<PushConfigPage> createState() => _PushConfigPageState();
}

class _PushConfigPageState extends ConsumerState<PushConfigPage> {
  final _text = TextEditingController();
  bool _enabled = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final store = ref.read(demoConfigStoreProvider);
    final enabled = await store.readPushEnabled();
    final text = await store.readPushConfig();
    if (mounted) {
      setState(() {
        _enabled = enabled;
        _text.text = text;
      });
    }
  }

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Push configuration')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SwitchListTile(
            title: const Text('Enable push configuration'),
            value: _enabled,
            onChanged: (value) => setState(() => _enabled = value),
          ),
          TextField(
            controller: _text,
            minLines: 8,
            maxLines: 16,
            decoration: const InputDecoration(
              labelText: 'Push configuration',
              border: OutlineInputBorder(),
            ),
          ),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy ? null : _save,
            child: _busy
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Text('Save'),
          ),
        ],
      ),
    );
  }

  Future<void> _save() async {
    setState(() => _busy = true);
    try {
      await ref
          .read(demoConfigStoreProvider)
          .savePushConfig(_enabled, _text.text);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Push configuration saved')),
        );
        Navigator.of(context).pop();
      }
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(error.toString())),
        );
      }
    } finally {
      if (mounted) {
        setState(() => _busy = false);
      }
    }
  }
}

class NodeSelectPage extends ConsumerStatefulWidget {
  const NodeSelectPage({super.key});

  @override
  ConsumerState<NodeSelectPage> createState() => _NodeSelectPageState();
}

class _NodeSelectPageState extends ConsumerState<NodeSelectPage> {
  DemoNode? _node;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final node = await ref.read(demoConfigStoreProvider).readNode();
    if (mounted) {
      setState(() => _node = node);
    }
  }

  @override
  Widget build(BuildContext context) {
    final node = _node;
    return Scaffold(
      appBar: AppBar(title: const Text('Node selection')),
      body: node == null
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              children: [
                for (final value in DemoNode.values)
                  ListTile(
                    title: Text(_label(value)),
                    trailing: node == value ? const Icon(Icons.check) : null,
                    onTap: () => setState(() => _node = value),
                  ),
                Padding(
                  padding: const EdgeInsets.all(16),
                  child: FilledButton(
                    onPressed: () => _save(node),
                    child: const Text('Save'),
                  ),
                ),
              ],
            ),
    );
  }

  Future<void> _save(DemoNode node) async {
    final localizations = DemoLocalizations.of(context)!;
    await ref.read(demoConfigStoreProvider).saveNode(node);
    if (!mounted) {
      return;
    }
    final restart = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Restart required'),
        content: const Text(
          'Node configuration is saved. Sign out and restart the app to apply it.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text('Later'),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(localizations.signOut),
          ),
        ],
      ),
    );
    if (restart == true) {
      await ref.read(demoSessionControllerProvider.notifier).logout();
    }
  }

  String _label(DemoNode node) {
    switch (node) {
      case DemoNode.defaultNode:
        return 'Default';
      case DemoNode.test:
        return 'Test';
      case DemoNode.overseas:
        return 'Overseas (Singapore)';
      case DemoNode.private:
        return 'Private';
    }
  }
}
