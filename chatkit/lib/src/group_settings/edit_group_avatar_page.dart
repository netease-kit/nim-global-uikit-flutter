// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:io';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:path_provider/path_provider.dart';

import '../avatar.dart';
import '../chat_media_capability.dart';
import '../chat_theme.dart';
import '../conversation_id.dart';
import '../../l10n/generated/chatkit_localizations.dart';
import 'group_settings_saver.dart';
import 'widgets/group_settings_gate.dart';

/// The Figma `23645-13836` preset avatars.
const List<String> kGroupAvatarPresets = <String>[
  'assets/group_avatars/preset_lightning.png',
  'assets/group_avatars/preset_smile.png',
  'assets/group_avatars/preset_chat.png',
  'assets/group_avatars/preset_building.png',
  'assets/group_avatars/preset_bulb.png',
  'assets/group_avatars/preset_shield.png',
  'assets/group_avatars/preset_rocket.png',
  'assets/group_avatars/preset_diamond.png',
];

/// Group avatar editor.
///
/// Matches the avatar picker used by group creation (Figma `23635-13023`):
/// a dark page with an "Avatar" header and a white bottom sheet containing
/// Cancel / Done, the avatar preview with a camera menu, and the default
/// avatars.
class EditGroupAvatarPage extends ConsumerStatefulWidget {
  const EditGroupAvatarPage({super.key, required this.conversationId});

  final String conversationId;

  @override
  ConsumerState<EditGroupAvatarPage> createState() =>
      _EditGroupAvatarPageState();
}

class _EditGroupAvatarPageState extends ConsumerState<EditGroupAvatarPage> {
  String? _preset;
  ChatMediaAsset? _picked;
  bool _saving = false;

  String get _teamId => conversationTargetId(widget.conversationId);

  bool _canSave(bool enabled) =>
      enabled && !_saving && (_preset != null || _picked != null);

  Future<void> _pick(ChatMediaSource source) async {
    final l10n = ChatKitLocalizations.of(context)!;
    try {
      final file = await resolveChatMediaCapability(
        ref.read(chatMediaCapabilityProvider),
      ).pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (file == null || !mounted) return;
      setState(() {
        _picked = file;
        _preset = null;
      });
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.operationFailed)),
      );
    }
  }

  /// Copies a bundled preset to a temp file so the storage service can upload
  /// it like any other local file.
  Future<String> _materialisePreset(String assetPath) async {
    ByteData data;
    try {
      data = await rootBundle.load('packages/chatkit/$assetPath');
    } catch (_) {
      data = await rootBundle.load(assetPath);
    }
    final directory = await getTemporaryDirectory();
    final name = assetPath.split('/').last;
    final file = File('${directory.path}/group_avatar_$name');
    await file.writeAsBytes(
      data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes),
      flush: true,
    );
    return file.path;
  }

  Future<void> _save(bool enabled) async {
    if (!_canSave(enabled)) return;
    final l10n = ChatKitLocalizations.of(context)!;
    setState(() => _saving = true);
    final ok = await saveTeamSetting(
      context,
      ref,
      _teamId,
      (repository) async {
        final preset = _preset;
        final picked = _picked;
        final path =
            preset != null ? await _materialisePreset(preset) : picked!.path;
        final url = await repository.uploadAvatar(_teamId, path);
        await repository.updateAvatar(_teamId, url);
      },
      onTeamGone: (code) {
        Navigator.of(context).popUntil((route) => route.isFirst);
      },
    );
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok) {
      Navigator.of(context).maybePop();
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.operationFailed)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = ChatKitLocalizations.of(context)!;
    return GroupSettingsGate(
      teamId: _teamId,
      title: l10n.avatar,
      builder: (settings) {
        final enabled = settings.canUpdateInfo;
        return Scaffold(
          key: const ValueKey('groupAvatarPicker'),
          backgroundColor: const Color(0xFF111111),
          body: AnnotatedRegion<SystemUiOverlayStyle>(
            value: SystemUiOverlayStyle.light,
            child: SafeArea(
              child: Column(
                children: [
                  SizedBox(
                    height: 60,
                    child: Stack(
                      alignment: AlignmentDirectional.center,
                      children: [
                        Text(
                          l10n.avatar,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 17,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        Align(
                          alignment: AlignmentDirectional.centerStart,
                          child: Padding(
                            padding:
                                const EdgeInsetsDirectional.only(start: 20),
                            child: IconButton(
                              key: const ValueKey('groupAvatarPickerClose'),
                              onPressed: () => Navigator.of(context).pop(),
                              icon: const Icon(
                                Icons.close,
                                size: 24,
                                color: Colors.white70,
                              ),
                              tooltip: MaterialLocalizations.of(context)
                                  .cancelButtonLabel,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        final sheetHeight = constraints.maxHeight * 0.78;
                        return Align(
                          alignment: Alignment.bottomCenter,
                          child: SizedBox(
                            width: double.infinity,
                            height: sheetHeight,
                            child: DecoratedBox(
                              decoration: BoxDecoration(
                                color: ChatTheme.background,
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                              ),
                              child: ClipRRect(
                                borderRadius: const BorderRadius.vertical(
                                  top: Radius.circular(20),
                                ),
                                child: SafeArea(
                                  top: false,
                                  child: Column(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsetsDirectional
                                            .fromSTEB(
                                          20,
                                          12,
                                          20,
                                          0,
                                        ),
                                        child: Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: [
                                            _SheetTextButton(
                                              buttonKey: const ValueKey(
                                                'groupAvatarCancel',
                                              ),
                                              label: l10n.cancel,
                                              color: ChatTheme.incomingText,
                                              onTap: () =>
                                                  Navigator.of(context).pop(),
                                            ),
                                            if (enabled)
                                              _SheetTextButton(
                                                buttonKey: const ValueKey(
                                                  'groupAvatarDone',
                                                ),
                                                label: l10n.done,
                                                color: _canSave(enabled)
                                                    ? ChatTheme.primary
                                                    : ChatTheme.secondaryText,
                                                onTap: _canSave(enabled)
                                                    ? () => _save(enabled)
                                                    : null,
                                              ),
                                          ],
                                        ),
                                      ),
                                      Flexible(
                                        child: SingleChildScrollView(
                                          padding: const EdgeInsetsDirectional
                                              .fromSTEB(
                                            20,
                                            20,
                                            20,
                                            24,
                                          ),
                                          child: Column(
                                            children: [
                                              _buildPreview(
                                                l10n,
                                                settings,
                                                enabled,
                                              ),
                                              if (enabled) ...[
                                                const SizedBox(height: 24),
                                                Text(
                                                  l10n.defaultAvatar,
                                                  style: TextStyle(
                                                    color:
                                                        ChatTheme.incomingText,
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.w500,
                                                  ),
                                                ),
                                                const SizedBox(height: 8),
                                                Divider(
                                                  height: 1,
                                                  color: ChatTheme.groupDivider,
                                                ),
                                                const SizedBox(height: 16),
                                                _buildPresets(),
                                              ],
                                            ],
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildPreview(
    ChatKitLocalizations l10n,
    TeamSettings settings,
    bool enabled,
  ) {
    final picked = _picked;
    final preset = _preset;
    Widget avatar;
    if (picked != null) {
      avatar = Image.file(
        File(picked.path),
        width: 136,
        height: 136,
        fit: BoxFit.cover,
      );
    } else if (preset != null) {
      avatar = Image.asset(
        preset,
        package: 'chatkit',
        width: 136,
        height: 136,
        fit: BoxFit.cover,
      );
    } else {
      avatar = ChatAvatar(
        title: settings.name,
        avatarUrl: settings.avatarUrl,
        size: 136,
      );
    }
    return SizedBox(
      width: 136,
      height: 136,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          ClipOval(
            child: SizedBox(width: 136, height: 136, child: avatar),
          ),
          if (enabled)
            PositionedDirectional(
              end: -2,
              bottom: -2,
              child: PopupMenuButton<ChatMediaSource>(
                key: const ValueKey('groupAvatarCameraMenu'),
                tooltip: l10n.changeAvatar,
                padding: EdgeInsets.zero,
                position: PopupMenuPosition.under,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                onSelected: _pick,
                itemBuilder: (context) => [
                  _menuItem(
                    ChatMediaSource.camera,
                    Icons.camera_alt_outlined,
                    l10n.shoot,
                  ),
                  _menuItem(
                    ChatMediaSource.gallery,
                    Icons.photo_library_outlined,
                    l10n.album,
                  ),
                ],
                child: Container(
                  width: 36,
                  height: 36,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: Colors.black,
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    size: 18,
                    color: Colors.white,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  PopupMenuItem<ChatMediaSource> _menuItem(
    ChatMediaSource source,
    IconData icon,
    String label,
  ) {
    return PopupMenuItem<ChatMediaSource>(
      value: source,
      height: 44,
      child: Row(
        children: [
          Icon(icon, size: 22, color: ChatTheme.incomingText),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: ChatTheme.incomingText,
              fontSize: 17,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildPresets() {
    return Wrap(
      spacing: 16,
      runSpacing: 16,
      children: [
        for (var index = 0; index < kGroupAvatarPresets.length; index++)
          Semantics(
            button: true,
            selected: _preset == kGroupAvatarPresets[index],
            child: GestureDetector(
              key: ValueKey('groupAvatarPreset-$index'),
              onTap: () => setState(() {
                _preset = kGroupAvatarPresets[index];
                _picked = null;
              }),
              child: Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _preset == kGroupAvatarPresets[index]
                        ? ChatTheme.primary
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    kGroupAvatarPresets[index],
                    package: 'chatkit',
                    fit: BoxFit.cover,
                    width: 40,
                    height: 40,
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _SheetTextButton extends StatelessWidget {
  const _SheetTextButton({
    required this.buttonKey,
    required this.label,
    required this.color,
    required this.onTap,
  });

  final Key buttonKey;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      key: buttonKey,
      onPressed: onTap,
      style: TextButton.styleFrom(
        foregroundColor: color,
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        minimumSize: const Size(0, 32),
        tapTargetSize: MaterialTapTargetSize.shrinkWrap,
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 17,
          fontWeight: FontWeight.w400,
          color: color,
        ),
      ),
    );
  }
}
