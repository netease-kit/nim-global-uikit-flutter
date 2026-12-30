// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../chat_theme.dart';
import 'group_edit_nav_bar.dart';

/// Shared chrome for the four text editors (name, introduction, nickname and
/// mark): Figma `24461-20954` / `24461-20830` white page, glass back circle,
/// centred title, glass Done capsule, rounded input field, character counter
/// and a clear affordance.
class GroupEditScaffold extends StatefulWidget {
  const GroupEditScaffold({
    super.key,
    required this.title,
    required this.initialValue,
    required this.maxLength,
    required this.onSubmit,
    this.hint,
    this.multiline = false,
    this.enabled = true,
    this.disableSaveWhenEmpty = false,
  });

  final String title;
  final String initialValue;
  final int maxLength;
  final String? hint;
  final bool multiline;
  final bool enabled;
  final bool disableSaveWhenEmpty;

  /// Persists [value]. Returning `true` closes the page.
  final Future<bool> Function(String value) onSubmit;

  @override
  State<GroupEditScaffold> createState() => _GroupEditScaffoldState();
}

class _GroupEditScaffoldState extends State<GroupEditScaffold> {
  late final TextEditingController _controller =
      TextEditingController(text: widget.initialValue);
  late final FocusNode _focusNode = FocusNode();
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _focusNode.requestFocus();
      _controller.selection = TextSelection.collapsed(
        offset: _controller.text.length,
      );
    });
  }

  void _onChanged() => setState(() {});

  @override
  void dispose() {
    _controller.removeListener(_onChanged);
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  bool get _canSave {
    if (_saving || !widget.enabled) return false;
    final text = _controller.text.trim();
    if (widget.disableSaveWhenEmpty && text.isEmpty) return false;
    return true;
  }

  Future<void> _submit() async {
    if (!_canSave) return;
    setState(() => _saving = true);
    final ok = await widget.onSubmit(_controller.text);
    if (!mounted) return;
    setState(() => _saving = false);
    if (ok && mounted) Navigator.of(context).maybePop();
  }

  @override
  Widget build(BuildContext context) {
    final length = _controller.text.runes.length;
    return Scaffold(
      backgroundColor: ChatTheme.background,
      body: AnnotatedRegion<SystemUiOverlayStyle>(
        value: SystemUiOverlayStyle.dark,
        child: SafeArea(
          child: Column(
            children: [
              GroupEditNavBar(
                title: widget.title,
                showDone: widget.enabled,
                doneEnabled: _canSave,
                onDone: _submit,
              ),
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                  children: [
                    Container(
                      key: const ValueKey('group-edit-field'),
                      height: widget.multiline ? 122 : 40,
                      padding: EdgeInsetsDirectional.symmetric(
                        horizontal: 15,
                        vertical: widget.multiline ? 12 : 0,
                      ),
                      decoration: BoxDecoration(
                        color: ChatTheme.searchFieldBackground,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Row(
                        crossAxisAlignment: widget.multiline
                            ? CrossAxisAlignment.start
                            : CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: TextField(
                              controller: _controller,
                              focusNode: _focusNode,
                              readOnly: !widget.enabled || _saving,
                              maxLines: widget.multiline ? null : 1,
                              minLines: widget.multiline ? null : 1,
                              maxLength: widget.maxLength,
                              maxLengthEnforcement:
                                  MaxLengthEnforcement.enforced,
                              inputFormatters: [
                                LengthLimitingTextInputFormatter(
                                  widget.maxLength,
                                ),
                              ],
                              style: TextStyle(
                                fontSize: 15,
                                height: 1.5,
                                color: ChatTheme.incomingText,
                              ),
                              cursorColor: ChatTheme.primary,
                              decoration: InputDecoration(
                                isDense: true,
                                border: InputBorder.none,
                                contentPadding: EdgeInsets.zero,
                                counterText: '',
                                hintText: widget.hint,
                                hintStyle: TextStyle(
                                  fontSize: 15,
                                  color: ChatTheme.secondaryText,
                                ),
                              ),
                            ),
                          ),
                          if (widget.enabled && _controller.text.isNotEmpty)
                            GestureDetector(
                              key: const ValueKey('group-edit-clear'),
                              onTap: () => _controller.clear(),
                              child: Padding(
                                padding: EdgeInsetsDirectional.only(
                                  start: 8,
                                  top: widget.multiline ? 2 : 0,
                                ),
                                child: Icon(
                                  Icons.cancel,
                                  size: 18,
                                  color: ChatTheme.clearIcon,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: Padding(
                        padding: const EdgeInsets.only(top: 6, right: 2),
                        child: Text(
                          '$length/${widget.maxLength}',
                          style: TextStyle(
                            fontSize: 12,
                            color: ChatTheme.secondaryText,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
