# uikit_demo

海外版 Flutter UI Kit 的 Android/iOS 源码集成示例。该工程用于演示如何把 `chatcore`、`chatkit`、`conversation_kit` 和 `contact_kit` 装配进一个宿主 App；其中登录服务、Session 和 NIM 初始化是 Demo 参考实现，不是客户生产认证服务。

## 环境

- 仅保证 Android / iOS。
- `chatcore`、`chatkit`、`conversationKit`、`contactKit` 在源码交付阶段通过 path 依赖解析。
- `nim_core_v2` 使用 Pub 依赖，最低版本 `10.10.10`；`netease_corekit` 使用 Pub 依赖，最低版本 `1.3.1`。

## 运行

在项目目录中：

```sh
flutter pub get
flutter run -d <android-device-or-ios-device> \\
  --dart-define=NIM_APP_KEY=<app-key>
```

源码中不保存 AppKey、Token 或客户账号。也可以在 Demo 私有化配置页临时填写 AppKey。

## Demo 链路

Demo 启动链路包括：

- 欢迎页、邮箱/手机号登录和 accid + Token 本地测试登录
- `DemoNimBootstrap` 初始化和登录 NIM
- `DemoSessionController` 维护 Demo 登录态
- `UIKitSessionController` 维护 Kit 内部状态
- 会话列表、聊天、通讯录和设置页

客户接入时可以参考 Demo，但应由自己的宿主负责：

1. 初始化 `nim_core_v2`。
2. 调用 NIM 登录/登出。
3. Token 刷新、被踢和账号切换处理。
4. 登录成功后调用 `uikitSessionControllerProvider.notifier.onLoginSuccess(accountId)`。
5. 登出、被踢或 Token 失效后调用对应的 Kit 生命周期接口。

## 可选能力

Demo 默认注入：

- `DemoCallCapability`：使用 `netease_callkit_ui`，可关闭或替换。
- `DemoStickerCapability`：使用 Twemoji CDN，仅用于示例。
- `DemoPushCapability`：读取 Demo 推送设置并生成消息 Push 配置。
- `SharedPreferencesKeyValueStore`：为草稿和本地备注提供持久化存储。

客户可以覆盖：

- `chatCallCapabilityProvider`
- `stickerCapabilityProvider`
- `chatMediaCapabilityProvider`
- `chatPushCapabilityProvider`
- `keyValueStoreProvider`
- `mentionStoreOverrideProvider`

不使用 CallKit 或 Push 时，不需要注入对应能力。`UIKitDemoApp(callKitEnabled: false)` / `AuthGate(callKitEnabled: false)` 会关闭 Demo 的 CallKit UI hooks 和引擎初始化。若客户要从整个 Demo 工程中移除 CallKit 的编译依赖，还需删除 `DemoCallCapability` 适配文件及 `netease_callkit*` 依赖；四个 Kit 包本身不依赖 CallKit。

## 主题和文案

`UIKitDemoApp` / `AuthGate` 支持：

- 自定义 `UIKitSkin`
- 自定义 `ThemeData`
- 额外的本地化 Delegate
- 自定义应用标题
- CallKit UI hooks 开关

业务包提供 `ChatKitLocalizationsOverrideDelegate`、`ConversationKitLocalizationsOverrideDelegate` 和 `ContactKitLocalizationsOverrideDelegate`，可覆盖部分静态文案。

## 路由

Demo 使用 `GoRouter` 装配全部标准 Kit 路由。客户不需要复用 Demo 的路由实现，可以在自己的路由系统中注册需要的 `UIKitRouteDefinition`，或直接嵌入单个 Kit 页面。

## 平台配置

根据实际启用的能力检查：

- iOS 最低版本和 `Info.plist` 权限
- Android `minSdk` / `compileSdk` 和 `AndroidManifest.xml` 权限
- 相机、麦克风、相册、文件、录音和视频配置
- Push 原生配置
- CallKit 原生配置

如果不启用某项能力，也应移除对应原生权限和 SDK 配置。完整源码接入约定见 [`yunxin-specs/guides/source_integration.md`](../yunxin-specs/guides/source_integration.md)。
