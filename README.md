# NIM Global UI Kit for Flutter

A source-delivered Flutter UI Kit for building complete IM experiences on top of [NetEase Cloud IM (NIM) SDK v2](https://pub.dev/packages/nim_core_v2). The project is a B2B reference implementation: customers can evaluate the Demo, reuse the four UI packages, or use the project as a blueprint for implementing a consistent set of IM screens and UI styles with the NIM SDK.

**English** | [简体中文](#简体中文)

## English

### Overview

`nim-global-uikit-flutter` is not a thin widget collection. It is a complete, layered reference for an IM client UI:

- **Complete screens.** Conversation list, chat, contacts, group creation and group management, plus their secondary pages.
- **Modular packages.** Use all four modules together or adopt only the ones you need.
- **Host-owned session.** Your application still initializes NIM and owns login, token refresh, logout and account switching. The UI Kit only starts and stops the shared UI services.
- **Themeable by design.** Pages consume semantic color tokens, support light and dark mode, and include a second skin to demonstrate that modules do not hard-code one palette.
- **Localized.** The UI packages ship with Arabic, English, French, Japanese and Simplified Chinese resources.
- **Extensible.** Hosts can replace pages, inject capabilities (calls, stickers, media, push), override configuration and localize individual strings.
- **Production-oriented patterns.** Riverpod for state, GoRouter for navigation, stable route names and paths, capability interfaces, and unit/widget tests in every package.

The `uikit_demo` application wires everything together and is the fastest way to evaluate the visual result and study the integration points. Its authentication service, NIM bootstrap, CallKit/sticker/push adapters and private-node configuration are reference implementations, not production services. See [Demo scope](#demo-scope-and-production-checklist).

### Feature overview

| Area | Included |
| --- | --- |
| Conversations | Paged conversation list, unread and mention badges, pin and mute indicators, swipe actions, long-press action sheet, conversation search, network/empty/error states, avatar and peer presence, plus menu for friends, groups and creation flows. |
| Chat | Text, photo, video, file and voice messages; recorded voice messages with waveform and duration limits; media preview and save; stickers and call entries through host capabilities; replies; `@` mentions and `@all`; emoji reactions with a quick row and full palette; one-by-one and merged forwarding; pinned messages; favorites; message search; translation and speech-to-text actions; read receipts and group read/unread detail; recall, delete, copy and multi-select; typing state; drafts; group notification and call record rendering. |
| Groups | Group settings, member strip and member list, administrator management, permissions, join modes, all-member mute, invitations, leave/disband, group avatar/name/introduction editor, "my nickname in group", local group remark, discussion and advanced group creation, group search and join, group profile. |
| Contacts | Contact home, user search and add friend, friend/group verification requests, blacklist, friend profile with remark/block/remove, my profile, group list, group search, group creation, and reusable contact selectors with single/multi/forward modes and friend/group tabs. |
| Cross-cutting | Light/dark themes, tokenized palettes and custom skins, system status/navigation bar styling, localization and per-string overrides, stable routes and page overrides, host storage, capability providers and group/contact feature configuration. |

The exact behavior of individual features also depends on your NIM service activation and server configuration (for example, read receipts, translation, speech-to-text and some group capabilities). The UI hides or reflects unavailable capabilities when the SDK reports them as unavailable.

### Repository layout

| Path | Package | Responsibility |
| --- | --- | --- |
| [`chatcore/`](chatcore/) | `chatcore` | NIM SDK adapters, repositories, models, Riverpod providers, session lifecycle, route contracts, theme tokens, capability interfaces and storage contracts. |
| [`chatkit/`](chatkit/) | `chatkit` | Chat page, composer, message rendering, media, forwarding, read state, search, pinned/favorite pages and group settings pages. |
| [`conversationKit/`](conversationKit/) | `conversation_kit` | Conversation list, list item and header widgets, swipe/action sheets, search and the plus menu. |
| [`contactKit/`](contactKit/) | `contact_kit` | Contacts home, profiles, verification, blacklist, groups, group creation, and contact/group selectors. |
| [`uikit_demo/`](uikit_demo/) | `uikit_demo` | Runnable reference app: login, NIM bootstrap, capabilities, routing, settings, skins and localization. |

All four UI packages are distributed as source with `publish_to: none` and reference each other through path dependencies.

### Requirements

- Flutter with Dart SDK `>=3.5.0 <4.0.0`.
- Android and iOS. Other Flutter targets are not validated by this project.
- `nim_core_v2 >= 10.10.10` and `netease_corekit >= 1.3.1`.
- The Demo targets iOS 15. Check the Demo platform configuration before changing the deployment target.
- Camera, microphone, photo library and file access are needed by the media features you enable. See [Platform configuration](#platform-configuration).
- `netease_callkit` / `netease_callkit_ui` are Demo dependencies only. The four UI Kit packages do not depend on CallKit.

### Run the Demo

```sh
cd uikit_demo
flutter pub get
flutter run -d <android-or-ios-device> \
  --dart-define=NIM_APP_KEY=<your-nim-app-key>
```

The AppKey is supplied at build time; no AppKey, token or customer account is committed to the repository. On iOS, run `pod install` from `uikit_demo/ios` if CocoaPods dependencies are not installed automatically.

The current welcome flow signs in with a NIM account ID and token. That login screen is Demo code; production customers should use their own authentication service. After login, the Demo shows the three main tabs (conversations, contacts, me) and exposes settings for read receipts, earpiece mode, notifications, appearance/skins, language, cache, private-node configuration, push configuration and translation.

For optional capabilities, the Demo injects:

- `DemoCallCapability`, backed by `netease_callkit_ui` (can be disabled).
- `DemoStickerCapability`, backed by a Twemoji CDN (example only).
- `DemoPushCapability`, reading Demo push settings.
- `SharedPreferencesKeyValueStore`, used for drafts and local state.

The Demo uses `GoRouter` to assemble the standard Kit routes. Customers do not need to copy that router: they can register only the `UIKitRouteDefinition`s they need in their own GoRouter, or mount the entry pages in their own tab shell while keeping those routes above it.

### Integration guide

#### 1. Add the packages

Use path or Git dependencies, depending on how the source is delivered:

```yaml
dependencies:
  chatcore:
    path: ../nim-global-uikit-flutter/chatcore
  chatkit:
    path: ../nim-global-uikit-flutter/chatkit
  conversation_kit:
    path: ../nim-global-uikit-flutter/conversationKit
  contact_kit:
    path: ../nim-global-uikit-flutter/contactKit
```

`chatkit`, `conversation_kit` and `contact_kit` all depend on `chatcore`. You may add only the modules you need, but `chatcore` is required.

#### 2. Keep the NIM lifecycle in the host

The host is responsible for initializing NIM and for login, token refresh, logout and account switching. The Kit deliberately does not call `NimCore.initialize` or NIM login. Initialize the SDK and then notify the Kit session:

```dart
import 'dart:io';

import 'package:chatcore/chatcore.dart';
import 'package:nim_core_v2/nim_core.dart';

// Host-owned NIM initialization. These two options are required by
// features used in this Kit.
await NimCore.instance.initialize(
  Platform.isAndroid
      ? NIMAndroidSDKOptions(
          appKey: appKey,
          shouldSyncStickTopSessionInfos: true,
          enableTeamMessageReadReceipt: true,
        )
      : NIMIOSSDKOptions(
          appKey: appKey,
          shouldSyncStickTopSessionInfos: true,
          enableTeamMessageReadReceipt: true,
        ),
);

await NimCore.instance.loginService.login(
  accid,
  token,
  NIMLoginOption(
    syncLevel: NIMDataSyncLevel.dataSyncLevelBasic,
  ),
);

// Start the shared UI Kit services after NIM login succeeds.
await ref
    .read(uikitSessionControllerProvider.notifier)
    .onLoginSuccess(accid);
```

`UIKitSessionController` exposes `UIKitSessionStatus` (`signedOut`, `starting`, `ready`, `kicked`, `tokenExpired`, `failed`) through `uikitSessionControllerProvider`. It starts the mention tracker, connection observer, unread counters and data-sync listeners, and it subscribes to NIM's `onKickedOffline` event. Call the terminal methods when your host ends the session:

```dart
final session = ref.read(uikitSessionControllerProvider.notifier);

// Normal logout.
await session.onLogout();
await NimCore.instance.loginService.logout();

// If your host detects an invalid token itself.
await session.onTokenExpired();

// If your host detects a kick through its own layer.
await session.onKicked();
```

Call `onLoginSuccess` again when switching accounts; the controller stops the previous account's bootstrap before starting the new one.

#### 3. Inject optional host capabilities

Every extension point is a Riverpod provider defined by `chatcore`. Only override the ones you use. The common providers are:

| Provider | Interface / type | Default | Purpose |
| --- | --- | --- | --- |
| `chatMediaCapabilityProvider` | `ChatMediaCapability?` | Default mobile implementation | Pick media/files, create the voice recorder and save attachments. |
| `chatCallCapabilityProvider` | `ChatCallCapability?` | `null` | Voice/video call entry; no call UI is shown when unavailable. |
| `stickerCapabilityProvider` | `StickerCapability?` | `null` | Sticker packs and sticker sending. |
| `chatPushCapabilityProvider` | `ChatPushCapability?` | `null` | Per-message push configuration before sending. |
| `keyValueStoreProvider` | `UIKitKeyValueStore?` | `null` | Persist drafts, group marks and verification state; falls back to memory if absent. |
| `mentionStoreOverrideProvider` | `MentionStore?` | `null` | Custom `@` mention persistence; otherwise the SQLite store is used. |
| `chatReadReceiptEnabledProvider` | `bool` | `true` | Whether newly sent messages request read receipts. |
| `contactKitConfigProvider` | `ContactKitConfig` | Groups enabled, join approval enabled, selector limit 10 | Contact/group feature gates. |
| `teamCapabilityConfigProvider` | `TeamCapabilityConfig` | `@all`, top message, join mode and admin features enabled | Group-management feature gates combined with server configuration. |

Example:

```dart
ProviderScope(
  overrides: [
    keyValueStoreProvider.overrideWithValue(const MyKeyValueStore()),
    chatCallCapabilityProvider.overrideWithValue(MyCallCapability()),
    stickerCapabilityProvider.overrideWithValue(MyStickerCapability()),
    chatMediaCapabilityProvider.overrideWithValue(MyMediaCapability()),
    chatPushCapabilityProvider.overrideWithValue(MyPushCapability()),
    chatReadReceiptEnabledProvider.overrideWith((ref) => true),
    contactKitConfigProvider.overrideWithValue(
      const ContactKitConfig(),
    ),
    teamCapabilityConfigProvider.overrideWithValue(
      const TeamCapabilityConfig(),
    ),
  ],
  child: const MyApp(),
);
```

`UIKitKeyValueStore` is a small `read`/`write` interface. Use an account-scoped implementation in production so local state cannot leak between accounts. See the capability interfaces in [`chatcore/lib/src/message/capabilities.dart`](chatcore/lib/src/message/capabilities.dart) and the storage contract in [`chatcore/lib/src/storage.dart`](chatcore/lib/src/storage.dart).

#### 4. Register routes and mount the UI

`buildUIKitRoutes` converts the Kit's `UIKitRouteDefinition`s into GoRouter routes. Register the entry routes and every sub-route that the enabled pages can navigate to:

```dart
import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:conversation_kit/conversation_kit.dart';
import 'package:go_router/go_router.dart';

final router = GoRouter(
  initialLocation: UIKitRoutePaths.conversations,
  routes: buildUIKitRoutes([
    // Conversations.
    conversationEntryRoute(),
    // Chat and chat sub-pages.
    chatEntryRoute,
    chatSettingsRoute,
    groupPermissionRoute,
    groupAvatarRoute,
    groupNameRoute,
    groupIntroRoute,
    groupNicknameRoute,
    groupMarkRoute,
    chatPinRoute,
    chatFavoritesRoute,
    chatSearchRoute,
    chatReadStatusRoute,
    chatForwardRoute,
    chatImageRoute,
    chatVideoRoute,
    // Contacts and groups.
    contactEntryRoute,
    contactSearchRoute,
    contactVerificationRoute,
    addFriendRoute,
    contactBlacklistRoute,
    contactProfileRoute,
    contactTeamsRoute,
    contactTeamProfileRoute,
    teamMembersRoute,
    teamManagementRoute,
    teamManagersRoute,
    teamMemberPickerRoute,
    joinGroupRoute,
    discussionGroupRoute,
    advancedGroupRoute,
    contactSelectorRoute,
    myProfileRoute,
  ]),
);
```

The Demo's `_buildDemoRouter` uses exactly this route set. You can pass `pageOverrides` to replace a page without changing the Kit. Unknown names and duplicate names/paths are rejected at startup:

```dart
buildUIKitRoutes(
  routes,
  pageOverrides: {
    UIKitRouteNames.chat: (context, state) => MyChatPage(
      conversationId:
          state.uri.queryParameters[UIKitRouteParams.conversationId]!,
    ),
  },
);
```

Navigate with the stable names and parameters:

```dart
context.pushNamed(
  UIKitRouteNames.chat,
  queryParameters: {
    UIKitRouteParams.conversationId: conversationId,
    UIKitRouteParams.conversationType: 'p2p', // 'team' for groups.
  },
);
```

The route names, paths and query parameter names are declared in [`chatcore/lib/src/route.dart`](chatcore/lib/src/route.dart). The Demo's tab shell mounts `ConversationPage` and `ContactHomePage` in an `IndexedStack` while keeping this GoRouter above them. The page widgets use `context.pushNamed` for in-app navigation, so if you do not use GoRouter you must also replace those navigation paths (for example through page overrides) even if you embed the pages directly.

To mount the app, add the Kit localization delegates and the two UI scopes. The scopes keep system bar icons readable and make the legacy palette-driven widgets rebuild when appearance changes:

```dart
MaterialApp.router(
  routerConfig: router,
  theme: ThemeData.light(useMaterial3: true),
  darkTheme: ThemeData.dark(useMaterial3: true),
  themeMode: ThemeMode.system,
  localizationsDelegates: const [
    ChatKitLocalizations.delegate,
    ConversationKitLocalizations.delegate,
    ContactKitLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: ChatKitLocalizations.supportedLocales,
  builder: (context, child) => UIKitSystemUiScope(
    child: UIKitThemeRebuildScope(
      child: child ?? const SizedBox.shrink(),
    ),
  ),
);
```

#### 5. Apply the Kit palette

The Kit pages read their colors from `UIKitPalette`, so configure it with the active skin, theme mode and platform brightness whenever appearance can change:

```dart
final skin = UIKitSkinCatalog.defaultSkin;

UIKitPalette.configure(
  skin: skin,
  themeMode: ThemeMode.system,
  platformBrightness: MediaQuery.platformBrightnessOf(context),
);
```

Build your `ThemeData` from the same `UIKitTokens` if you want Material widgets to match the Kit. `UIKitTokens` contains `background`, `surface`, `card`, `textPrimary`, `textSecondary`, `divider`, `inputBackground`, `brand`, `danger`, `online`, `incomingBubble`, `outgoingBubble`, `incomingText`, `outgoingText` and `pinnedBackground`.

### Theme and UI style customization

- `UIKitSkin` bundles independent light and dark `UIKitTokens`. The built-in catalog contains `default` and `demo`; the `demo` skin exists to prove that pages consume semantic tokens rather than hard-coded colors.
- The default light skin preserves the pixel-faithful design values used by the Kit modules. Other skins and dark mode fall back to semantic tokens. Use the corresponding module theme classes (`ChatTheme`, `ConversationTheme`, `ContactTheme`) when customizing module-level colors.
- Pass a custom `UIKitSkin` to `UIKitPalette.configure(skin: customSkin, ...)`. If you use `UIKitDemoApp`, it also accepts a `skin` or `skinId`, plus custom `lightTheme`/`darkTheme`.
- Keep `UIKitSystemUiScope` and `UIKitThemeRebuildScope` mounted from `MaterialApp.builder`. They are required for consistent system bars and for immediate palette updates on pages kept alive by a router or `IndexedStack`.
- Theme switching is a host concern: your app decides the skin and `ThemeMode` and rebuilds with `UIKitPalette.configure`. The Demo's Settings → Appearance page is a complete example.

### Localization

The Kit delegates are `ChatKitLocalizations.delegate`, `ConversationKitLocalizations.delegate` and `ContactKitLocalizations.delegate`. They support `ar`, `en`, `fr`, `ja` and `zh`. Add the global Flutter delegates as shown above. Your own app strings should stay in your own localization class, as `DemoLocalizations` does in the Demo.

To customize Kit strings, put an override delegate **before** the corresponding base delegate:

```dart
localizationsDelegates: const [
  ChatKitLocalizationsOverrideDelegate({'chat': 'Messages'}),
  ChatKitLocalizations.delegate,
  ConversationKitLocalizationsOverrideDelegate({}),
  ConversationKitLocalizations.delegate,
  ContactKitLocalizationsOverrideDelegate({}),
  ContactKitLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
],
```

Override delegates only replace zero-argument string getters. Parameterized messages keep the generated plural and placeholder behavior. The ARB sources live in each package's `lib/l10n/` directory; regenerate with `flutter gen-l10n` from the package directory after changing them.

### Platform configuration

Configure only the capabilities you enable. The Demo includes the following as a reference:

- iOS: `NSCameraUsageDescription`, `NSMicrophoneUsageDescription`, `NSPhotoLibraryUsageDescription` and `NSPhotoLibraryAddUsageDescription` in `Info.plist`.
- Android: `INTERNET`, `ACCESS_NETWORK_STATE`, `CAMERA`, `RECORD_AUDIO`, `READ_MEDIA_IMAGES`, `READ_MEDIA_VIDEO` and `READ_EXTERNAL_STORAGE` (up to API 32) in `AndroidManifest.xml`.
- Camera, microphone, photo library and file access are used by the composer and media pages. Remove permissions for capabilities you do not ship.
- Push and CallKit have their own native configuration. The UI Kit packages do not include them; the Demo demonstrates an optional integration.

### Demo scope and production checklist

The Demo is a reference, not a production authentication or messaging backend. In particular:

- The login flow and auth client are Demo code; use your own authentication and account system.
- NIM initialization, login, logout and session restoration belong to your host. The Demo's `DemoNimBootstrap` and `DemoSessionController` show one correct ordering.
- Demo call, sticker and push capabilities are adapters, not complete production implementations. Replace them with your services or remove the providers.
- The Demo's notification router, settings pages, private-node configuration and push settings are examples of host UX. The source includes no customer credentials.
- `uikit_demo` has optional CallKit dependencies. Set `callKitEnabled: false` to disable the Demo's CallKit UI hooks and engine setup, and remove the `netease_callkit*` dependencies and Demo adapter files if you do not ship CallKit. The four Kit packages themselves do not depend on CallKit.

A production host should also handle token refresh, kick/token-expiry flows, account-scoped storage, notification routing, privacy/compliance requirements, platform permissions and server-side feature activation.

### Testing

Each package has its own test suite:

```sh
(cd chatcore && flutter test)
(cd chatkit && flutter test)
(cd conversationKit && flutter test)
(cd contactKit && flutter test)
(cd uikit_demo && flutter test)
```

The tests cover mappers, mention encoding, route validation, message actions, theme tokens, media capabilities, group management pages, contact selectors and the Demo's session/configuration flows.

### License

MIT. See [LICENSE](LICENSE).

---

## 简体中文

[English](#english) | **简体中文**

### 项目简介

`nim-global-uikit-flutter` 是基于[网易云信 IM SDK v2](https://pub.dev/packages/nim_core_v2) 的 Flutter 全量 IM UI 参考实现。项目面向企业客户：客户可以先运行 Demo 评估视觉效果，再复用四个 UI 包，或参考本项目的页面结构、主题体系和接入方式，在云信 IM SDK 上实现一整套风格统一、可定制的 UI。

本项目不是简单的控件集合，而是一套分层的 IM 客户端 UI 参考工程：

- **页面完整。** 覆盖会话列表、聊天、通讯录、群组创建与群管理，以及相关二级页面。
- **模块化交付。** 四个模块可以整体使用，也可以按需接入。
- **宿主掌握会话生命周期。** NIM 初始化、登录、Token 刷新、登出和账号切换仍由客户自己的 App 负责；UI Kit 只负责启动和停止共享的 UI 服务。
- **主题可深度定制。** 页面使用语义化颜色 Token，支持浅色与深色模式，并内置第二套皮肤验证模块没有写死某套配色。
- **国际化。** 内置阿拉伯语、英语、法语、日语和简体中文资源。
- **可扩展。** 支持替换页面、注入能力（通话、表情、媒体、Push）、覆盖配置和逐条替换文案。
- **面向生产的工程实践。** 使用 Riverpod 管理状态、GoRouter 管理路由，提供稳定的路由名与路径、能力接口，并为每个包提供单元测试和 Widget 测试。

`uikit_demo` 把上述能力完整装配起来，是评估视觉效果和理解接入方式最快的入口。Demo 中的登录服务、NIM 初始化、CallKit/表情/Push 适配和私有化节点配置均为参考实现，不是生产服务。详见[示例工程范围与上线检查](#示例工程范围与上线检查)。

### 功能概览

| 模块 | 已包含能力 |
| --- | --- |
| 会话 | 分页会话列表、未读与 @ 提醒角标、置顶和免打扰标识、左滑操作、长按操作面板、会话搜索、网络不可用/空态/错误态、头像与在线状态、好友/群组/创建入口的加号菜单。 |
| 聊天 | 文本、图片、视频、文件和语音消息；带波形与时长限制的语音录制；媒体预览与保存；通过宿主能力接入的表情和通话入口；回复；`@` 提及与 `@all`；表情快捷栏与完整表情面板；逐条转发与合并转发；消息置顶；收藏；消息搜索；翻译与语音转文字入口；已读回执与群消息已读/未读详情；撤回、删除、复制与多选；对方正在输入；草稿；群通知与通话记录渲染。 |
| 群组 | 群设置、群成员横向区域与成员列表、管理员管理、群权限、加入方式、全员禁言、邀请、退群/解散、群头像/群名称/群介绍编辑、群内昵称、群备注、讨论组与高级群创建、搜索与加入群、群资料页。 |
| 通讯录 | 通讯录首页、用户搜索与加好友、好友/入群验证申请、黑名单、好友资料页（备注/拉黑/删除）、我的资料、群组列表、群搜索、创建群组，以及支持单选/多选/转发模式和好友/群分组的通用选择器。 |
| 横切能力 | 浅色/深色主题、Token 化配色与自定义皮肤、系统状态栏/导航栏样式、国际化与文案覆盖、稳定路由与页面替换、宿主存储、能力 Provider、群组/通讯录功能开关。 |

具体功能是否可用还取决于客户的云信服务开通情况和服务端配置（例如已读回执、翻译、语音转文字及部分群能力）。当 SDK 报告能力不可用时，UI 会隐藏或相应调整入口。

### 仓库结构

| 路径 | 包名 | 职责 |
| --- | --- | --- |
| [`chatcore/`](chatcore/) | `chatcore` | 云信 SDK 适配、Repository、数据模型、Riverpod Provider、会话生命周期、路由契约、主题 Token、能力接口和存储契约。 |
| [`chatkit/`](chatkit/) | `chatkit` | 聊天页、输入区、消息渲染、媒体、转发、已读状态、搜索、置顶/收藏页和群设置页。 |
| [`conversationKit/`](conversationKit/) | `conversation_kit` | 会话列表、列表项和头部组件、左滑与操作面板、搜索和加号菜单。 |
| [`contactKit/`](contactKit/) | `contact_kit` | 通讯录首页、资料页、验证申请、黑名单、群组、创建群组，以及联系人和群组选择器。 |
| [`uikit_demo/`](uikit_demo/) | `uikit_demo` | 可运行的参考 App：登录、NIM 初始化、能力注入、路由、设置、皮肤和国际化。 |

四个 UI 包均以源码方式交付，`publish_to: none`，包之间通过 path 依赖引用。

### 环境要求

- Flutter，Dart SDK `>=3.5.0 <4.0.0`。
- Android 和 iOS。本项目未验证其他 Flutter 平台。
- `nim_core_v2 >= 10.10.10`、`netease_corekit >= 1.3.1`。
- Demo 的 iOS 部署目标为 15。修改部署目标前请先检查 Demo 的平台配置。
- 相机、麦克风、相册和文件访问权限由所启用的媒体能力决定，详见[平台配置](#平台配置)。
- `netease_callkit` / `netease_callkit_ui` 仅为 Demo 依赖，四个 UI Kit 包本身不依赖 CallKit。

### 运行 Demo

```sh
cd uikit_demo
flutter pub get
flutter run -d <android-or-ios-device> \
  --dart-define=NIM_APP_KEY=<your-nim-app-key>
```

AppKey 通过构建参数传入；仓库中不包含任何 AppKey、Token 或客户账号。在 iOS 上，如果 CocoaPods 依赖没有自动安装，请先在 `uikit_demo/ios` 下执行 `pod install`。

当前欢迎页使用 NIM 的 accid + Token 手动登录。该登录页属于 Demo 代码，生产环境应接入客户自己的认证系统。登录后 Demo 提供会话、通讯录和“我”三个主 Tab，并在设置中提供已读回执、听筒模式、消息通知、外观/皮肤、语言、清理缓存、私有化配置、Push 配置和翻译等示例入口。

对于可选能力，Demo 注入了：

- `DemoCallCapability`：基于 `netease_callkit_ui`，可关闭。
- `DemoStickerCapability`：使用 Twemoji CDN，仅作示例。
- `DemoPushCapability`：读取 Demo 的推送设置。
- `SharedPreferencesKeyValueStore`：用于草稿和本地状态持久化。

Demo 使用 `GoRouter` 装配标准 Kit 路由。客户不需要照搬 Demo 的路由实现：可以在自己的 GoRouter 中只注册需要的 `UIKitRouteDefinition`，也可以把入口页面放进自己的 Tab 外壳，但要在它们之上保留这些路由。

### 接入指南

#### 1. 添加依赖

按源码交付方式选择 path 或 Git 依赖：

```yaml
dependencies:
  chatcore:
    path: ../nim-global-uikit-flutter/chatcore
  chatkit:
    path: ../nim-global-uikit-flutter/chatkit
  conversation_kit:
    path: ../nim-global-uikit-flutter/conversationKit
  contact_kit:
    path: ../nim-global-uikit-flutter/contactKit
```

`chatkit`、`conversation_kit` 和 `contact_kit` 都依赖 `chatcore`。可以只接入需要的模块，但 `chatcore` 必须引入。

#### 2. NIM 生命周期由宿主负责

宿主负责初始化 NIM，并处理登录、Token 刷新、登出和账号切换。UI Kit 不会调用 `NimCore.initialize` 或 NIM 登录。完成 SDK 初始化和登录后，通知 UI Kit 会话：

```dart
import 'dart:io';

import 'package:chatcore/chatcore.dart';
import 'package:nim_core_v2/nim_core.dart';

// 宿主自己初始化 NIM。以下两个选项是本 Kit 相关功能所必需的。
await NimCore.instance.initialize(
  Platform.isAndroid
      ? NIMAndroidSDKOptions(
          appKey: appKey,
          shouldSyncStickTopSessionInfos: true,
          enableTeamMessageReadReceipt: true,
        )
      : NIMIOSSDKOptions(
          appKey: appKey,
          shouldSyncStickTopSessionInfos: true,
          enableTeamMessageReadReceipt: true,
        ),
);

await NimCore.instance.loginService.login(
  accid,
  token,
  NIMLoginOption(
    syncLevel: NIMDataSyncLevel.dataSyncLevelBasic,
  ),
);

// NIM 登录成功后，启动 UI Kit 的共享服务。
await ref
    .read(uikitSessionControllerProvider.notifier)
    .onLoginSuccess(accid);
```

`UIKitSessionController` 通过 `uikitSessionControllerProvider` 暴露 `UIKitSessionStatus`（`signedOut`、`starting`、`ready`、`kicked`、`tokenExpired`、`failed`）。它负责启动 @ 提醒跟踪、连接状态监听、未读计数和数据同步监听，并自动订阅 NIM 的 `onKickedOffline` 事件。当宿主结束会话时，调用对应的终态方法：

```dart
final session = ref.read(uikitSessionControllerProvider.notifier);

// 正常登出。
await session.onLogout();
await NimCore.instance.loginService.logout();

// 如果宿主自己发现 Token 失效。
await session.onTokenExpired();

// 如果宿主通过自己的链路发现账号被踢。
await session.onKicked();
```

切换账号时可以再次调用 `onLoginSuccess`；控制器会先停止上一个账号的共享服务，再启动新账号的服务。

#### 3. 注入可选的宿主能力

所有扩展点都是 `chatcore` 中定义的 Riverpod Provider。只覆盖实际使用的能力即可。常用 Provider 如下：

| Provider | 接口 / 类型 | 默认值 | 用途 |
| --- | --- | --- | --- |
| `chatMediaCapabilityProvider` | `ChatMediaCapability?` | 默认移动端实现 | 选择媒体/文件、创建录音器、保存附件。 |
| `chatCallCapabilityProvider` | `ChatCallCapability?` | `null` | 语音/视频通话入口；不可用时不显示通话 UI。 |
| `stickerCapabilityProvider` | `StickerCapability?` | `null` | 表情包和表情发送。 |
| `chatPushCapabilityProvider` | `ChatPushCapability?` | `null` | 发送前为单条消息生成 Push 配置。 |
| `keyValueStoreProvider` | `UIKitKeyValueStore?` | `null` | 持久化草稿、群备注和验证状态；未提供时退化为内存存储。 |
| `mentionStoreOverrideProvider` | `MentionStore?` | `null` | 自定义 @ 提及持久化；默认使用 SQLite 存储。 |
| `chatReadReceiptEnabledProvider` | `bool` | `true` | 新发送消息是否请求已读回执。 |
| `contactKitConfigProvider` | `ContactKitConfig` | 开启群组、开启入群验证、选择器默认上限 10 | 通讯录/群组功能开关。 |
| `teamCapabilityConfigProvider` | `TeamCapabilityConfig` | 开启 `@all`、置顶消息、入群方式和管理员功能 | 群管理功能开关，会与服务端配置叠加。 |

示例：

```dart
ProviderScope(
  overrides: [
    keyValueStoreProvider.overrideWithValue(const MyKeyValueStore()),
    chatCallCapabilityProvider.overrideWithValue(MyCallCapability()),
    stickerCapabilityProvider.overrideWithValue(MyStickerCapability()),
    chatMediaCapabilityProvider.overrideWithValue(MyMediaCapability()),
    chatPushCapabilityProvider.overrideWithValue(MyPushCapability()),
    chatReadReceiptEnabledProvider.overrideWith((ref) => true),
    contactKitConfigProvider.overrideWithValue(
      const ContactKitConfig(),
    ),
    teamCapabilityConfigProvider.overrideWithValue(
      const TeamCapabilityConfig(),
    ),
  ],
  child: const MyApp(),
);
```

`UIKitKeyValueStore` 只有很小的 `read`/`write` 接口。生产环境请使用按账号隔离的实现，避免本地状态跨账号泄漏。能力接口定义见 [`chatcore/lib/src/message/capabilities.dart`](chatcore/lib/src/message/capabilities.dart)，存储契约见 [`chatcore/lib/src/storage.dart`](chatcore/lib/src/storage.dart)。

#### 4. 注册路由并挂载 UI

`buildUIKitRoutes` 把 Kit 的 `UIKitRouteDefinition` 转换为 GoRouter 路由。请注册入口页以及已启用页面可能跳转到的所有子路由：

```dart
import 'package:chatcore/chatcore.dart';
import 'package:chatkit/chatkit.dart';
import 'package:contact_kit/contact_kit.dart';
import 'package:conversation_kit/conversation_kit.dart';
import 'package:go_router/go_router.dart';

final router = GoRouter(
  initialLocation: UIKitRoutePaths.conversations,
  routes: buildUIKitRoutes([
    // 会话。
    conversationEntryRoute(),
    // 聊天及聊天子页面。
    chatEntryRoute,
    chatSettingsRoute,
    groupPermissionRoute,
    groupAvatarRoute,
    groupNameRoute,
    groupIntroRoute,
    groupNicknameRoute,
    groupMarkRoute,
    chatPinRoute,
    chatFavoritesRoute,
    chatSearchRoute,
    chatReadStatusRoute,
    chatForwardRoute,
    chatImageRoute,
    chatVideoRoute,
    // 通讯录与群组。
    contactEntryRoute,
    contactSearchRoute,
    contactVerificationRoute,
    addFriendRoute,
    contactBlacklistRoute,
    contactProfileRoute,
    contactTeamsRoute,
    contactTeamProfileRoute,
    teamMembersRoute,
    teamManagementRoute,
    teamManagersRoute,
    teamMemberPickerRoute,
    joinGroupRoute,
    discussionGroupRoute,
    advancedGroupRoute,
    contactSelectorRoute,
    myProfileRoute,
  ]),
);
```

Demo 的 `_buildDemoRouter` 使用的正是这套路由集合。可以通过 `pageOverrides` 替换页面，而不修改 Kit。未知的路由名以及重复的路由名/路径会在启动时被拒绝：

```dart
buildUIKitRoutes(
  routes,
  pageOverrides: {
    UIKitRouteNames.chat: (context, state) => MyChatPage(
      conversationId:
          state.uri.queryParameters[UIKitRouteParams.conversationId]!,
    ),
  },
);
```

使用稳定的路由名和参数进行跳转：

```dart
context.pushNamed(
  UIKitRouteNames.chat,
  queryParameters: {
    UIKitRouteParams.conversationId: conversationId,
    UIKitRouteParams.conversationType: 'p2p', // 群组使用 'team'。
  },
);
```

路由名、路径和查询参数名定义在 [`chatcore/lib/src/route.dart`](chatcore/lib/src/route.dart)。Demo 的 Tab 外壳把 `ConversationPage` 和 `ContactHomePage` 放进 `IndexedStack`，并在它们之上保留这套 GoRouter。页面内部使用 `context.pushNamed` 跳转，因此如果不使用 GoRouter，即使直接嵌入页面，也需要替换这些跳转路径（例如通过页面替换）。

挂载 App 时，需要加入 Kit 的本地化 Delegate 和两个 UI Scope。Scope 用于保持系统栏图标可读，并在外观变化时让仍读取旧版调色板的 Widget 及时重建：

```dart
MaterialApp.router(
  routerConfig: router,
  theme: ThemeData.light(useMaterial3: true),
  darkTheme: ThemeData.dark(useMaterial3: true),
  themeMode: ThemeMode.system,
  localizationsDelegates: const [
    ChatKitLocalizations.delegate,
    ConversationKitLocalizations.delegate,
    ContactKitLocalizations.delegate,
    GlobalMaterialLocalizations.delegate,
    GlobalWidgetsLocalizations.delegate,
    GlobalCupertinoLocalizations.delegate,
  ],
  supportedLocales: ChatKitLocalizations.supportedLocales,
  builder: (context, child) => UIKitSystemUiScope(
    child: UIKitThemeRebuildScope(
      child: child ?? const SizedBox.shrink(),
    ),
  ),
);
```

#### 5. 应用 Kit 配色

Kit 页面从 `UIKitPalette` 读取颜色，因此只要外观可能变化，就需要用当前皮肤、主题模式和系统亮度重新配置它：

```dart
final skin = UIKitSkinCatalog.defaultSkin;

UIKitPalette.configure(
  skin: skin,
  themeMode: ThemeMode.system,
  platformBrightness: MediaQuery.platformBrightnessOf(context),
);
```

如果希望 Material 组件也与 Kit 风格一致，请基于同一套 `UIKitTokens` 构建 `ThemeData`。`UIKitTokens` 包含 `background`、`surface`、`card`、`textPrimary`、`textSecondary`、`divider`、`inputBackground`、`brand`、`danger`、`online`、`incomingBubble`、`outgoingBubble`、`incomingText`、`outgoingText` 和 `pinnedBackground`。

### 主题与 UI 样式定制

- `UIKitSkin` 组合独立的浅色和深色 `UIKitTokens`。内置目录包含 `default` 和 `demo`；`demo` 皮肤用于验证页面消费的是语义 Token，而不是写死的颜色。
- 默认浅色皮肤保留各模块使用的精确设计色值；其他皮肤和深色模式回退到语义 Token。定制模块级颜色时，可结合 `ChatTheme`、`ConversationTheme`、`ContactTheme` 等模块主题类。
- 将自定义 `UIKitSkin` 传给 `UIKitPalette.configure(skin: customSkin, ...)`。如果使用 `UIKitDemoApp`，它同样支持 `skin` 或 `skinId`，以及自定义 `lightTheme`/`darkTheme`。
- 请在 `MaterialApp.builder` 中保留 `UIKitSystemUiScope` 和 `UIKitThemeRebuildScope`。前者保证系统栏一致，后者保证被路由或 `IndexedStack` 保活的页面能立即响应配色变化。
- 主题切换由宿主决定：App 选择皮肤和 `ThemeMode`，然后调用 `UIKitPalette.configure` 并重建。Demo 的“设置 → 外观”页面是完整示例。

### 国际化

Kit 的本地化 Delegate 是 `ChatKitLocalizations.delegate`、`ConversationKitLocalizations.delegate` 和 `ContactKitLocalizations.delegate`，支持 `ar`、`en`、`fr`、`ja`、`zh`。请同时加入上文列出的 Flutter 全局 Delegate。客户自己的业务文案应放在自己的本地化类中，就像 Demo 中的 `DemoLocalizations`。

如果需要定制 Kit 文案，请把覆盖 Delegate 放在对应基础 Delegate **之前**：

```dart
localizationsDelegates: const [
  ChatKitLocalizationsOverrideDelegate({'chat': 'Messages'}),
  ChatKitLocalizations.delegate,
  ConversationKitLocalizationsOverrideDelegate({}),
  ConversationKitLocalizations.delegate,
  ContactKitLocalizationsOverrideDelegate({}),
  ContactKitLocalizations.delegate,
  GlobalMaterialLocalizations.delegate,
  GlobalWidgetsLocalizations.delegate,
  GlobalCupertinoLocalizations.delegate,
],
```

覆盖 Delegate 只替换无参文案 getter；带参数的消息仍保留自动生成的复数和占位符行为。ARB 源文件位于各包的 `lib/l10n/` 目录，修改后请在包目录执行 `flutter gen-l10n` 重新生成。

### 平台配置

只配置实际启用的能力。Demo 中的参考配置包括：

- iOS：在 `Info.plist` 中添加 `NSCameraUsageDescription`、`NSMicrophoneUsageDescription`、`NSPhotoLibraryUsageDescription` 和 `NSPhotoLibraryAddUsageDescription`。
- Android：在 `AndroidManifest.xml` 中添加 `INTERNET`、`ACCESS_NETWORK_STATE`、`CAMERA`、`RECORD_AUDIO`、`READ_MEDIA_IMAGES`、`READ_MEDIA_VIDEO` 和 `READ_EXTERNAL_STORAGE`（最高 API 32）。
- 输入区和媒体页面会使用相机、麦克风、相册和文件访问能力。不发布的功能请同步移除对应权限。
- Push 和 CallKit 有各自的原生配置。UI Kit 包本身不包含它们，Demo 演示了可选接入方式。

### 示例工程范围与上线检查

Demo 是参考实现，不是生产环境的认证或消息后端。特别说明如下：

- 登录流程和认证客户端属于 Demo 代码，请接入客户自己的认证与账号体系。
- NIM 初始化、登录、登出和会话恢复由宿主负责。Demo 的 `DemoNimBootstrap` 和 `DemoSessionController` 展示了一种正确的调用顺序。
- Demo 的通话、表情和 Push 能力是适配器，不是完整的生产能力。请替换为实际服务，或移除对应 Provider。
- Demo 的通知路由、设置页、私有化节点配置和 Push 设置是宿主侧 UX 示例。源码中不包含客户凭据。
- `uikit_demo` 包含可选的 CallKit 依赖。将 `callKitEnabled` 设为 `false` 可以关闭 Demo 的 CallKit UI hooks 和引擎初始化；如果不发布 CallKit，还需要移除 `netease_callkit*` 依赖及 Demo 适配文件。四个 Kit 包本身均不依赖 CallKit。

生产宿主还需要自行处理 Token 刷新、被踢/Token 失效、按账号隔离的存储、通知路由、隐私与合规要求、平台权限以及服务端功能开通。

### 测试

每个包都有独立测试：

```sh
(cd chatcore && flutter test)
(cd chatkit && flutter test)
(cd conversationKit && flutter test)
(cd contactKit && flutter test)
(cd uikit_demo && flutter test)
```

测试覆盖数据映射、@ 提及编解码、路由校验、消息操作、主题 Token、媒体能力、群管理页面、联系人选择器，以及 Demo 的会话与配置流程。

### 许可证

MIT，详见 [LICENSE](LICENSE)。
