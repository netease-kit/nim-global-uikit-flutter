// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:video_player/video_player.dart';
import 'package:video_player_platform_interface/video_player_platform_interface.dart';

void main() {
  testWidgets('image preview uses the shared preview surface', (tester) async {
    final message = ChatMessage(
      id: 'image-1',
      conversationId: 'p2p:a1',
      type: ChatMessageType.image,
      direction: ChatMessageDirection.incoming,
      status: ChatMessageStatus.sent,
      senderId: 'a1',
      timestamp: DateTime(2026),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository([message]),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ChatKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ChatKitLocalizations.supportedLocales,
          home: const ChatImageViewerPage(
            conversationId: 'p2p:a1',
            messageId: 'image-1',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(AppBar), findsNothing);
    expect(find.byType(SvgPicture), findsNWidgets(3));
    expect(find.byIcon(Icons.broken_image), findsOneWidget);
  });

  testWidgets('video preview matches the Figma control bar', (tester) async {
    final platform = _FakeVideoPlatform();
    VideoPlayerPlatform.instance = platform;
    final message = ChatMessage(
      id: 'video-1',
      conversationId: 'p2p:a1',
      type: ChatMessageType.video,
      direction: ChatMessageDirection.incoming,
      status: ChatMessageStatus.sent,
      senderId: 'a1',
      timestamp: DateTime(2026),
      attachment: const ChatAttachment(
        url: 'https://example.com/v.mp4',
        duration: 25000,
        width: 402,
        height: 604,
      ),
    );
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          chatMessageRepositoryProvider.overrideWithValue(
            _FakeMessageRepository([message]),
          ),
        ],
        child: MaterialApp(
          locale: const Locale('en'),
          localizationsDelegates: const <LocalizationsDelegate<dynamic>>[
            ChatKitLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: ChatKitLocalizations.supportedLocales,
          home: const ChatVideoPlayerPage(
            conversationId: 'p2p:a1',
            messageId: 'video-1',
          ),
        ),
      ),
    );
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 100));
    await tester.pump();

    expect(
      find.byKey(const ValueKey('chat-video-play-toggle')),
      findsOneWidget,
    );
    expect(find.byKey(const ValueKey('chat-video-progress')), findsOneWidget);
    expect(find.text('0:25'), findsOneWidget);
    expect(find.byType(VideoProgressIndicator), findsNothing);

    await tester.tap(find.byKey(const ValueKey('chat-video-progress')));
    await tester.pump();
    expect(platform.seeks, isNotEmpty);
    expect(platform.seeks.last.inMilliseconds, greaterThan(0));
  });
}

class _FakeMessageRepository implements ChatMessageRepository {
  _FakeMessageRepository(this.messages);

  final List<ChatMessage> messages;

  @override
  Future<ChatMessagePage> loadHistory({
    required String conversationId,
    int limit = 30,
    ChatMessageAnchor? anchor,
  }) async {
    return ChatMessagePage(messages: messages, hasMore: false);
  }

  @override
  Future<ChatMessage?> loadMessage(String messageId) async {
    for (final message in messages) {
      if (message.id == messageId) {
        return message;
      }
    }
    return null;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeVideoPlatform extends VideoPlayerPlatform {
  late final StreamController<VideoEvent> _events =
      StreamController<VideoEvent>(onListen: () {
    _events.add(
      VideoEvent(
        eventType: VideoEventType.initialized,
        duration: const Duration(seconds: 25),
        size: const Size(402, 604),
      ),
    );
  });
  int _nextId = 0;
  final seeks = <Duration>[];

  @override
  Future<void> init() async {}

  @override
  Future<int?> createWithOptions(VideoCreationOptions options) async {
    return _nextId++;
  }

  @override
  Stream<VideoEvent> videoEventsFor(int playerId) => _events.stream;

  @override
  Future<void> play(int playerId) async {}

  @override
  Future<void> pause(int playerId) async {}

  @override
  Future<void> seekTo(int playerId, Duration position) async {
    seeks.add(position);
  }

  @override
  Future<void> setLooping(int playerId, bool looping) async {}

  @override
  Future<void> setVolume(int playerId, double volume) async {}

  @override
  Future<void> setPlaybackSpeed(int playerId, double speed) async {}

  @override
  Future<void> setMixWithOthers(bool mixWithOthers) async {}

  @override
  Future<Duration> getPosition(int playerId) async => Duration.zero;

  @override
  Widget buildViewWithOptions(VideoViewOptions options) =>
      const SizedBox.expand();

  @override
  Future<void> dispose(int playerId) async {}
}
