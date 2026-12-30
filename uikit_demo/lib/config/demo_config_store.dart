// Copyright (c) 2022 NetEase, Inc. All rights reserved.
// Use of this source code is governed by a MIT license that can be
// found in the LICENSE file.

// ignore_for_file: public_member_api_docs

import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

enum DemoNode { defaultNode, test, overseas, private }

class DemoPrivateConfig {
  const DemoPrivateConfig({
    this.appkey = '',
    this.link = '',
    this.lbs = '',
    this.nosLbs = '',
    this.nosUploader = '',
    this.nosUploaderHost = '',
    this.nosDownloader = '',
    this.module = '',
  });

  final String appkey;
  final String link;
  final String lbs;
  final String nosLbs;
  final String nosUploader;
  final String nosUploaderHost;
  final String nosDownloader;
  final String module;

  bool get isEmpty =>
      appkey.isEmpty &&
      link.isEmpty &&
      lbs.isEmpty &&
      nosLbs.isEmpty &&
      nosUploader.isEmpty &&
      nosUploaderHost.isEmpty &&
      nosDownloader.isEmpty &&
      module.isEmpty;

  DemoPrivateConfig copyWith({
    String? appkey,
    String? link,
    String? lbs,
    String? nosLbs,
    String? nosUploader,
    String? nosUploaderHost,
    String? nosDownloader,
    String? module,
  }) {
    return DemoPrivateConfig(
      appkey: appkey ?? this.appkey,
      link: link ?? this.link,
      lbs: lbs ?? this.lbs,
      nosLbs: nosLbs ?? this.nosLbs,
      nosUploader: nosUploader ?? this.nosUploader,
      nosUploaderHost: nosUploaderHost ?? this.nosUploaderHost,
      nosDownloader: nosDownloader ?? this.nosDownloader,
      module: module ?? this.module,
    );
  }

  Map<String, dynamic> toJson() => <String, dynamic>{
        'appkey': appkey,
        'link': link,
        'lbs': lbs,
        'nos_lbs': nosLbs,
        'nos_uploader': nosUploader,
        'nos_uploader_host': nosUploaderHost,
        'nos_downloader': nosDownloader,
        'module': module,
      };

  factory DemoPrivateConfig.fromJson(Map<String, dynamic> json) {
    String read(String key) => (json[key] ?? '').toString();
    return DemoPrivateConfig(
      appkey: read('appkey'),
      link: read('link'),
      lbs: read('lbs'),
      nosLbs: read('nos_lbs'),
      nosUploader: read('nos_uploader'),
      nosUploaderHost: read('nos_uploader_host'),
      nosDownloader: read('nos_downloader'),
      module: read('module'),
    );
  }
}

class DemoConfigStore {
  static const _nodeKey = 'demo.config.node';
  static const _privateKey = 'demo.config.private';
  static const _pushEnabledKey = 'demo.config.push_enabled';
  static const _pushTextKey = 'demo.config.push_text';

  Future<DemoNode> readNode() async {
    final prefs = await SharedPreferences.getInstance();
    final value = prefs.getString(_nodeKey);
    return DemoNode.values.firstWhere(
      (node) => node.name == value,
      orElse: () => DemoNode.defaultNode,
    );
  }

  Future<void> saveNode(DemoNode node) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_nodeKey, node.name);
  }

  Future<DemoPrivateConfig?> readPrivateConfig() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_privateKey);
    if (raw == null || raw.isEmpty) {
      return null;
    }
    try {
      final json = jsonDecode(raw);
      return json is Map<String, dynamic>
          ? DemoPrivateConfig.fromJson(json)
          : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> savePrivateConfig(DemoPrivateConfig config) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_privateKey, jsonEncode(config.toJson()));
  }

  Future<bool> readPushEnabled() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool(_pushEnabledKey) ?? false;
  }

  Future<String> readPushConfig() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_pushTextKey) ?? '';
  }

  Future<void> savePushConfig(bool enabled, String text) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_pushEnabledKey, enabled);
    await prefs.setString(_pushTextKey, text);
  }
}

final demoConfigStoreProvider = Provider<DemoConfigStore>(
  (ref) => DemoConfigStore(),
);
