// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';

import 'package:chatcore/chatcore.dart';
import 'package:uikit_demo/config/demo_config_store.dart';
import 'package:netease_callkit_ui/ne_callkit_ui.dart';
import 'package:nim_core_v2/nim_core.dart';
import 'package:uikit_demo/auth/demo_nim_bootstrap.dart';
import 'package:uikit_demo/auth/demo_session.dart';

/// Initializes the optional callkit dependency for the demo.
abstract final class DemoCallBootstrap {
  static bool _enabled = true;
  static bool _ready = false;

  /// Whether the optional CallKit integration is enabled for the demo.
  static bool get isEnabled => _enabled;

  /// Whether CallKit is logged in and ready.
  static bool get isReady => _enabled && _ready;

  /// Enables or disables the optional CallKit integration.
  ///
  /// Disabling it prevents engine setup and makes the injected call
  /// capability unavailable; it does not affect NIM login or chat.
  static void configure({required bool enabled}) {
    _enabled = enabled;
    if (!enabled) {
      _ready = false;
    }
  }

  /// Logs CallKit in with the current demo account. Failures are non-fatal.
  static Future<void> login(DemoSession session) async {
    if (!_enabled) {
      _ready = false;
      return;
    }
    try {
      // NIM is already initialized/logged in by DemoNimBootstrap. Calling
      // NECallKitUI.login here would initialize and log NIM in a second time
      // (and lose the demo's SDK options), matching the domestic integration
      // which only sets up the call engine after the app's own NIM login.
      final appKey = await DemoNimBootstrap.resolveAppKey();
      await NECallKitUI.instance.setupEngine(appKey, session.imAccid);
      await NECallKitUI.instance.enableFloatWindow(true);
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// Releases callkit when the demo logs out.
  static Future<void> logout() async {
    _ready = false;
    if (!_enabled) {
      return;
    }
    try {
      await NECallKitUI.instance.logout();
      NECallKitUI.instance.releaseEngine();
    } catch (_) {
      // Callkit is optional; logout must not block NIM logout.
    }
  }
}

/// Demo [ChatCallCapability] backed by `netease_callkit_ui`.
class DemoCallCapability implements ChatCallCapability {
  @override
  bool get isAvailable => DemoCallBootstrap.isReady;

  @override
  Future<void> startVoiceCall(String conversationId) {
    return _call(conversationId, NECallType.audio);
  }

  @override
  Future<void> startVideoCall(String conversationId) {
    return _call(conversationId, NECallType.video);
  }

  /// Resolves the peer account id from a NIM conversation id such as
  /// `p2p|1|accountId`, also accepting the legacy `p2p:accountId`. Returns
  /// null for group conversations, which callkit does not support yet.
  static String? peerAccountIdOf(String conversationId) {
    final parts = conversationId.split(RegExp(r'[|:]'));
    final kind = parts.first;
    if (kind == 'team' || kind == 'superTeam') {
      return null;
    }
    if (parts.length >= 3 && parts[2].isNotEmpty) {
      return parts[2];
    }
    if (parts.length == 2 && parts[1].isNotEmpty) {
      return parts[1];
    }
    return conversationId.isEmpty ? null : conversationId;
  }

  Future<void> _call(String conversationId, NECallType type) async {
    if (!isAvailable) {
      throw const ChatException(-1, 'Callkit is not ready');
    }
    final peerId = peerAccountIdOf(conversationId);
    if (peerId == null) {
      throw const ChatException(-1, 'Group calls are not supported yet');
    }
    final result = await NECallKitUI.instance.call(peerId, type);
    if (result.code != 0 && result.code != 200) {
      throw ChatException(result.code, result.message ?? 'Call failed');
    }
  }
}

/// Minimal demo sticker catalog. Real customers should inject their own assets.
class DemoStickerCapability implements StickerCapability {
  static const _base =
      'https://cdn.jsdelivr.net/gh/twitter/twemoji@14.0.2/assets/72x72';

  static const _stickers = <Sticker>[
    Sticker(id: 'smile', name: 'Smile', image: '$_base/1f600.png'),
    Sticker(id: 'heart', name: 'Heart', image: '$_base/2764.png'),
    Sticker(id: 'thumb', name: 'Thumb', image: '$_base/1f44d.png'),
    Sticker(id: 'cry', name: 'Cry', image: '$_base/1f622.png'),
    Sticker(id: 'wow', name: 'Wow', image: '$_base/1f62e.png'),
    Sticker(id: 'party', name: 'Party', image: '$_base/1f389.png'),
  ];

  @override
  bool get isAvailable => NimCore.instance.isInitialized;

  @override
  List<StickerPack> get packs => const <StickerPack>[
        StickerPack(
          id: 'demo',
          name: 'Demo',
          stickers: _stickers,
        ),
      ];

  @override
  Future<void> sendSticker(String conversationId, Sticker sticker) async {
    final result = await MessageCreator.createCustomMessage(
      sticker.name,
      jsonEncode(<String, dynamic>{
        'stickerId': sticker.id,
        'image': sticker.image,
      }),
    );
    final message = result.data;
    if (!result.isSuccess || message == null) {
      throw ChatException(result.code, result.errorDetails ?? 'Sticker error');
    }
    message.subType = 1001;
    final send = await NimCore.instance.messageService.sendMessage(
      message: message,
      conversationId: conversationId,
    );
    if (!send.isSuccess) {
      throw ChatException(
          send.code, send.errorDetails ?? 'Sticker send failed');
    }
  }
}

/// Demo push policy that reads the optional setting from local storage.
///
/// Production hosts can implement the same small interface with their own
/// notification service or return null when push is not enabled.
class DemoPushCapability implements ChatPushCapability {
  const DemoPushCapability();

  @override
  Future<ChatPushConfig?> configFor(ChatSendRequest request) async {
    final store = DemoConfigStore();
    if (!await store.readPushEnabled()) {
      return null;
    }
    final configured = (await store.readPushConfig()).trim();
    final content = configured.isEmpty ? request.text : configured;
    if (content == null || content.isEmpty) {
      return null;
    }
    final mentionsAll = request.mentions.any((mention) => mention.isAll);
    return ChatPushConfig(
      pushContent: content,
      forcePush: request.mentions.isNotEmpty,
      forcePushContent: content,
      forcePushAccountIds: mentionsAll
          ? const <String>[]
          : request.mentions.map((mention) => mention.accountId).toList(),
    );
  }
}
