// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:io';

import 'package:chatcore/chatcore.dart';
import 'package:file_picker/file_picker.dart';
import 'package:image_picker/image_picker.dart';
import 'package:image_picker_android/image_picker_android.dart';
import 'package:image_picker_platform_interface/image_picker_platform_interface.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';

import 'chat_media_save.dart';

/// The default Android/iOS media implementation used when the host does not
/// override [chatMediaCapabilityProvider].
class DefaultChatMediaCapability implements ChatMediaCapability {
  const DefaultChatMediaCapability();

  @override
  Future<ChatMediaAsset?> pickImage({
    required ChatMediaSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    final file = await ImagePicker().pickImage(
      source: _imageSource(source),
      maxWidth: maxWidth,
      maxHeight: maxHeight,
      imageQuality: imageQuality,
    );
    return file == null ? null : _asset(file);
  }

  @override
  Future<ChatMediaAsset?> pickVideo({required ChatMediaSource source}) async {
    final file = await ImagePicker().pickVideo(source: _imageSource(source));
    return file == null ? null : _asset(file);
  }

  @override
  Future<ChatMediaAsset?> pickMedia() async {
    _useSystemGalleryPicker();
    final file = await ImagePicker().pickMedia();
    return file == null ? null : _asset(file);
  }

  @override
  Future<ChatMediaAsset?> pickFile() async {
    final result = await FilePicker.platform.pickFiles();
    final file = result?.files.single;
    final path = file?.path;
    if (file == null || path == null || path.isEmpty) {
      return null;
    }
    return ChatMediaAsset(
      path: path,
      fileName: file.name,
      size: file.size,
    );
  }

  @override
  Future<ChatVoiceRecorder?> createVoiceRecorder() async {
    return _DefaultChatVoiceRecorder(AudioRecorder());
  }

  @override
  Future<bool> saveAttachment(
    ChatAttachment attachment, {
    required bool video,
  }) {
    return saveChatMediaAttachment(attachment, video: video);
  }

  ImageSource _imageSource(ChatMediaSource source) {
    return source == ChatMediaSource.camera
        ? ImageSource.camera
        : ImageSource.gallery;
  }

  ChatMediaAsset _asset(XFile file) {
    return ChatMediaAsset(
      path: file.path,
      fileName: file.name,
      mimeType: file.mimeType,
      size: _safeFileSize(file.path),
    );
  }

  int? _safeFileSize(String path) {
    try {
      return File(path).lengthSync();
    } catch (_) {
      return null;
    }
  }

  void _useSystemGalleryPicker() {
    final platform = ImagePickerPlatform.instance;
    if (platform is ImagePickerAndroid) {
      platform.useAndroidPhotoPicker = true;
    }
  }
}

/// Default adapter around the `record` plugin.
class _DefaultChatVoiceRecorder implements ChatVoiceRecorder {
  _DefaultChatVoiceRecorder(this._recorder);

  final AudioRecorder _recorder;
  Stream<double>? _amplitudeStream;

  @override
  Stream<double> get amplitude {
    return _amplitudeStream ??= _recorder
        .onAmplitudeChanged(const Duration(milliseconds: 100))
        .map((value) => value.current);
  }

  @override
  Future<bool> hasPermission() => _recorder.hasPermission();

  @override
  Future<void> start() async {
    final directory = await getTemporaryDirectory();
    final path =
        '${directory.path}/voice_${DateTime.now().millisecondsSinceEpoch}.m4a';
    await _recorder.start(const RecordConfig(), path: path);
  }

  @override
  Future<String?> stop() => _recorder.stop();

  @override
  Future<void> dispose() async {
    await _recorder.dispose();
  }
}

/// A partial override adapter for hosts that only replace selected media
/// operations.
///
/// Every callback falls back to [base], so a host can replace only the
/// picker, recorder or save operation it owns instead of reimplementing the
/// whole capability.
class ChatMediaCapabilityAdapter implements ChatMediaCapability {
  const ChatMediaCapabilityAdapter({
    this.base = const DefaultChatMediaCapability(),
    this.pickImageOverride,
    this.pickVideoOverride,
    this.pickMediaOverride,
    this.pickFileOverride,
    this.createVoiceRecorderOverride,
    this.saveAttachmentOverride,
  });

  final ChatMediaCapability base;
  final Future<ChatMediaAsset?> Function({
    required ChatMediaSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  })? pickImageOverride;
  final Future<ChatMediaAsset?> Function({
    required ChatMediaSource source,
  })? pickVideoOverride;
  final Future<ChatMediaAsset?> Function()? pickMediaOverride;
  final Future<ChatMediaAsset?> Function()? pickFileOverride;
  final Future<ChatVoiceRecorder?> Function()? createVoiceRecorderOverride;
  final Future<bool> Function(
    ChatAttachment attachment, {
    required bool video,
  })? saveAttachmentOverride;

  @override
  Future<ChatMediaAsset?> pickImage({
    required ChatMediaSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) {
    final override = pickImageOverride;
    return override == null
        ? base.pickImage(
            source: source,
            maxWidth: maxWidth,
            maxHeight: maxHeight,
            imageQuality: imageQuality,
          )
        : override(
            source: source,
            maxWidth: maxWidth,
            maxHeight: maxHeight,
            imageQuality: imageQuality,
          );
  }

  @override
  Future<ChatMediaAsset?> pickVideo({required ChatMediaSource source}) {
    return pickVideoOverride?.call(source: source) ??
        base.pickVideo(source: source);
  }

  @override
  Future<ChatMediaAsset?> pickMedia() {
    return pickMediaOverride?.call() ?? base.pickMedia();
  }

  @override
  Future<ChatMediaAsset?> pickFile() {
    return pickFileOverride?.call() ?? base.pickFile();
  }

  @override
  Future<ChatVoiceRecorder?> createVoiceRecorder() {
    return createVoiceRecorderOverride?.call() ?? base.createVoiceRecorder();
  }

  @override
  Future<bool> saveAttachment(
    ChatAttachment attachment, {
    required bool video,
  }) {
    return saveAttachmentOverride?.call(attachment, video: video) ??
        base.saveAttachment(attachment, video: video);
  }
}

/// Resolves the host override or the default mobile implementation.
ChatMediaCapability resolveChatMediaCapability(
  ChatMediaCapability? provided,
) {
  return provided ?? const DefaultChatMediaCapability();
}
