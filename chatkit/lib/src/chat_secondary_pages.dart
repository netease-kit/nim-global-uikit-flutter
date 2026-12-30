// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:async';

import 'package:chatcore/chatcore.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../l10n/generated/chatkit_localizations.dart';
import 'chat_theme.dart';

/// Lists favorite messages.
class FavoritePage extends ConsumerStatefulWidget {
  const FavoritePage({super.key});

  @override
  ConsumerState<FavoritePage> createState() => _FavoritePageState();
}

class _FavoritePageState extends ConsumerState<FavoritePage> {
  late Future<List<FavoriteMessage>> _future;
  StreamSubscription<void>? _changes;

  @override
  void initState() {
    super.initState();
    _future = _load();
    _changes = ref.read(favoriteRepositoryProvider).changes.listen((_) {
      if (mounted) {
        setState(() => _future = _load());
      }
    });
  }

  Future<List<FavoriteMessage>> _load() {
    return ref.read(favoriteRepositoryProvider).loadFavorites();
  }

  @override
  void dispose() {
    _changes?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = ChatKitLocalizations.of(context)!;
    return Scaffold(
      appBar: AppBar(title: Text(localizations.favorites)),
      body: FutureBuilder<List<FavoriteMessage>>(
        future: _future,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snapshot.hasError) {
            return Center(child: Text(localizations.loadFailed));
          }
          final favorites = snapshot.data ?? const <FavoriteMessage>[];
          if (favorites.isEmpty) {
            return Center(child: Text(localizations.noFavorites));
          }
          return ListView.separated(
            itemCount: favorites.length,
            separatorBuilder: (_, __) =>
                Divider(height: 1, color: ChatTheme.divider),
            itemBuilder: (context, index) {
              final message = favorites[index].message;
              return ListTile(
                leading: Icon(Icons.star, color: ChatTheme.primary),
                title: Text(message.text ?? message.type.name),
                subtitle: Text(message.senderName ?? message.senderId),
              );
            },
          );
        },
      ),
    );
  }
}
