// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../l10n/generated/contact_kit_localizations.dart';
import 'contact_theme.dart';
import 'group_avatar.dart';

/// Picks a default group avatar or one from the camera / album.
///
/// The Figma editor's background colour and avatar-text controls are
/// intentionally omitted: only the default avatar grid and photo input remain.
class GroupAvatarPickerPage extends StatefulWidget {
  const GroupAvatarPickerPage({super.key, this.initial});

  final GroupAvatarSelection? initial;

  static Future<GroupAvatarSelection?> open(
    BuildContext context, {
    GroupAvatarSelection? initial,
  }) {
    return Navigator.of(context).push<GroupAvatarSelection>(
      MaterialPageRoute<GroupAvatarSelection>(
        builder: (context) => GroupAvatarPickerPage(initial: initial),
      ),
    );
  }

  @override
  State<GroupAvatarPickerPage> createState() => _GroupAvatarPickerPageState();
}

class _GroupAvatarPickerPageState extends State<GroupAvatarPickerPage> {
  final ImagePicker _picker = ImagePicker();
  String? _preset;
  String? _filePath;

  GroupAvatarSelection? get _selection {
    final filePath = _filePath;
    if (filePath != null) {
      return GroupAvatarSelection.file(filePath);
    }
    final preset = _preset;
    if (preset != null) {
      return GroupAvatarSelection.preset(preset);
    }
    return null;
  }

  @override
  void initState() {
    super.initState();
    _preset = widget.initial?.presetAsset;
    _filePath = widget.initial?.filePath;
  }

  Future<void> _pick(ImageSource source) async {
    final localizations = ContactKitLocalizations.of(context)!;
    try {
      final file = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (file == null || !mounted) {
        return;
      }
      setState(() {
        _filePath = file.path;
        _preset = null;
      });
    } catch (_) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(localizations.operationFailed)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ContactKitLocalizations.of(context)!;
    return Scaffold(
      key: const ValueKey('groupAvatarPicker'),
      backgroundColor: const Color(0xFF111111),
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 60,
              child: Stack(
                alignment: AlignmentDirectional.center,
                children: [
                  Text(
                    localizations.avatar,
                    style: const TextStyle(
                      color: Colors.white70,
                      fontSize: 17,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  Align(
                    alignment: AlignmentDirectional.centerStart,
                    child: Padding(
                      padding: const EdgeInsetsDirectional.only(start: 20),
                      child: IconButton(
                        key: const ValueKey('groupAvatarPickerClose'),
                        onPressed: () => Navigator.of(context).pop(),
                        icon: const Icon(
                          Icons.close,
                          size: 24,
                          color: Colors.white70,
                        ),
                        tooltip:
                            MaterialLocalizations.of(context).cancelButtonLabel,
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
                          color: ContactTheme.pageBackground,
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
                                  padding: const EdgeInsetsDirectional.fromSTEB(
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
                                        buttonKey:
                                            const ValueKey('groupAvatarCancel'),
                                        label: localizations.cancel,
                                        color: ContactTheme.primaryText,
                                        onTap: () =>
                                            Navigator.of(context).pop(),
                                      ),
                                      _SheetTextButton(
                                        buttonKey:
                                            const ValueKey('groupAvatarDone'),
                                        label: localizations.done,
                                        color: ContactTheme.brand,
                                        onTap: () => Navigator.of(context)
                                            .pop(_selection),
                                      ),
                                    ],
                                  ),
                                ),
                                Flexible(
                                  child: SingleChildScrollView(
                                    padding:
                                        const EdgeInsetsDirectional.fromSTEB(
                                      20,
                                      20,
                                      20,
                                      24,
                                    ),
                                    child: Column(
                                      children: [
                                        _buildPreview(localizations),
                                        const SizedBox(height: 24),
                                        Text(
                                          localizations.defaultAvatar,
                                          style: TextStyle(
                                            color: ContactTheme.primaryText,
                                            fontSize: 17,
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        const SizedBox(height: 8),
                                        Divider(
                                          height: 1,
                                          color: ContactTheme.divider,
                                        ),
                                        const SizedBox(height: 16),
                                        _buildPresets(),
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
    );
  }

  Widget _buildPreview(ContactKitLocalizations localizations) {
    final selection = _selection;
    return SizedBox(
      width: 136,
      height: 136,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          if (selection == null)
            Container(
              width: 136,
              height: 136,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: ContactTheme.searchBackground,
              ),
              child: Icon(
                Icons.camera_alt_outlined,
                size: 48,
                color: ContactTheme.secondaryText,
              ),
            )
          else
            GroupAvatarImage(selection: selection, size: 136),
          PositionedDirectional(
            end: -2,
            bottom: -2,
            child: PopupMenuButton<ImageSource>(
              key: const ValueKey('groupAvatarCameraMenu'),
              tooltip: localizations.changeAvatar,
              padding: EdgeInsets.zero,
              position: PopupMenuPosition.under,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              onSelected: _pick,
              itemBuilder: (context) => [
                _menuItem(
                  ImageSource.camera,
                  Icons.camera_alt_outlined,
                  localizations.shoot,
                ),
                _menuItem(
                  ImageSource.gallery,
                  Icons.photo_library_outlined,
                  localizations.album,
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

  PopupMenuItem<ImageSource> _menuItem(
    ImageSource source,
    IconData icon,
    String label,
  ) {
    return PopupMenuItem<ImageSource>(
      value: source,
      height: 44,
      child: Row(
        children: [
          Icon(icon, size: 22, color: ContactTheme.primaryText),
          const SizedBox(width: 10),
          Text(
            label,
            style: TextStyle(
              color: ContactTheme.primaryText,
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
        for (var index = 0; index < groupAvatarPresets.length; index++)
          Semantics(
            button: true,
            selected: _preset == groupAvatarPresets[index],
            child: GestureDetector(
              key: ValueKey('groupAvatarPreset-$index'),
              onTap: () => setState(() {
                _preset = groupAvatarPresets[index];
                _filePath = null;
              }),
              child: Container(
                width: 44,
                height: 44,
                padding: const EdgeInsets.all(2),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(
                    color: _preset == groupAvatarPresets[index]
                        ? ContactTheme.brand
                        : Colors.transparent,
                    width: 2,
                  ),
                ),
                child: ClipOval(
                  child: Image.asset(
                    groupAvatarPresets[index],
                    package: 'contact_kit',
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
  final VoidCallback onTap;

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
