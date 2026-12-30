import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeMediaCapability implements ChatMediaCapability {
  const _FakeMediaCapability();

  @override
  Future<ChatMediaAsset?> pickImage({
    required ChatMediaSource source,
    double? maxWidth,
    double? maxHeight,
    int? imageQuality,
  }) async {
    return const ChatMediaAsset(path: '/base.jpg', fileName: 'base.jpg');
  }

  @override
  Future<ChatMediaAsset?> pickVideo({required ChatMediaSource source}) async {
    return const ChatMediaAsset(path: '/base.mp4', fileName: 'base.mp4');
  }

  @override
  Future<ChatMediaAsset?> pickMedia() async => null;

  @override
  Future<ChatMediaAsset?> pickFile() async {
    return const ChatMediaAsset(path: '/base.txt', fileName: 'base.txt');
  }

  @override
  Future<ChatVoiceRecorder?> createVoiceRecorder() async => null;

  @override
  Future<bool> saveAttachment(
    ChatAttachment attachment, {
    required bool video,
  }) async =>
      true;
}

void main() {
  test('partial overrides delegate unmodified operations to the base',
      () async {
    final capability = ChatMediaCapabilityAdapter(
      base: const _FakeMediaCapability(),
      pickImageOverride: (
          {required source, maxWidth, maxHeight, imageQuality}) {
        return Future.value(
          const ChatMediaAsset(path: '/host.jpg', fileName: 'host.jpg'),
        );
      },
    );

    final image = await capability.pickImage(source: ChatMediaSource.gallery);
    final file = await capability.pickFile();

    expect(image?.path, '/host.jpg');
    expect(file?.path, '/base.txt');
  });
}
