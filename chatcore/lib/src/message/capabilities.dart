// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'models.dart';

/// Host-injected voice/video call entry.
abstract interface class ChatCallCapability {
  bool get isAvailable;

  Future<void> startVoiceCall(String conversationId);

  Future<void> startVideoCall(String conversationId);
}

/// One sticker rendered by the host-injected sticker panel.
class Sticker {
  const Sticker({
    required this.id,
    required this.name,
    required this.image,
    this.packId,
  });

  final String id;
  final String name;
  final String image;
  final String? packId;
}

/// A sticker pack supplied by the host.
class StickerPack {
  const StickerPack({
    required this.id,
    required this.name,
    required this.stickers,
    this.cover,
  });

  final String id;
  final String name;
  final String? cover;
  final List<Sticker> stickers;
}

/// Host-injected sticker catalog and sender.
abstract interface class StickerCapability {
  bool get isAvailable;

  List<StickerPack> get packs;

  Future<void> sendSticker(String conversationId, Sticker sticker);
}

/// Where a host wants a media asset to be selected from.
enum ChatMediaSource { camera, gallery }

/// A local media or file selected by the host.
class ChatMediaAsset {
  const ChatMediaAsset({
    required this.path,
    required this.fileName,
    this.mimeType,
    this.size,
  });

  final String path;
  final String fileName;
  final String? mimeType;
  final int? size;
}

/// A recorder session supplied by the host or by the Kit default adapter.
abstract interface class ChatVoiceRecorder {
  /// Emits the raw amplitude value reported by the recorder, normally dBFS.
  Stream<double> get amplitude;

  Future<bool> hasPermission();

  Future<void> start();

  Future<String?> stop();

  Future<void> dispose();
}

/// Host-replaceable media, permission and local-save capabilities.
///
/// The Kit uses a default mobile implementation when the provider is not
/// overridden. A host can override only the methods it needs by supplying its
/// own implementation through [chatMediaCapabilityProvider].
abstract interface class ChatMediaCapability {
  Future<ChatMediaAsset?> pickImage({
    required ChatMediaSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  });

  Future<ChatMediaAsset?> pickVideo({required ChatMediaSource source});

  Future<ChatMediaAsset?> pickMedia();

  Future<ChatMediaAsset?> pickFile();

  Future<ChatVoiceRecorder?> createVoiceRecorder();

  Future<bool> saveAttachment(
    ChatAttachment attachment, {
    required bool video,
  });
}

/// Optional host hook for applying push policy before a message is sent.
abstract interface class ChatPushCapability {
  Future<ChatPushConfig?> configFor(ChatSendRequest request);
}
