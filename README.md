# Macroid

English documentation: [README.en.md](README.en.md).

把 Android 应用带进独立的 macOS 窗口。Macroid 使用独立包名和自有通信协议，通过 ADB 连接 Android 设备，不依赖 AndroMeld APK、账号、服务器或私有协议。

> **AI coding（GPT）产物声明**：本项目的代码、文档、构建脚本和测试整理主要由 OpenAI GPT 辅助生成与迭代，随后结合本地编译、模拟器和真机连接结果进行人工复核。它是一个公开的实验性开发项目，使用前请先阅读当前边界与许可说明。

![Macroid macOS 主界面](docs/screenshots/mac-window.png)

## 特性

- macOS 原生 SwiftUI / AppKit 窗口，支持 macOS 13+ 和 Universal 2（Intel x86_64 + Apple Silicon arm64）。
- Android 12 / API 31+ 助手，包名为 `io.macroid.bridge`；助手没有 launcher Activity，不会额外显示桌面图标。
- 通过 ADB 转发本地 Unix socket，使用 Macroid Wire v1 协议；每次连接生成新的随机认证令牌。
- USB 和 Android 无线调试连接，最多同时打开四个独立应用窗口。
- H.264 投屏、点击/拖动/滚轮/返回/导航键、中文和 Unicode 输入、文件浏览与分块传输。
- 融合窗口无手机外壳，可自由调整宽高；应用按 Android 实际 dp 尺寸自行切换布局。
- 融合画面跟随 Mac 显示器像素密度，可按应用切换较低分辨率的兼容模式；投屏跟随手机横竖屏，并提供旋转按钮。
- 每个窗口独立记住置顶状态；支持的设备可关闭手机物理屏幕继续操作，最后一个窗口关闭时恢复。
- macOS 菜单栏提供单色 Macroid 图标，可连接/断开设备、显示主面板、投屏、切回已有窗口及切换关屏使用。
- macOS 应用界面支持简体中文和 English，可跟随 Mac 系统语言或在应用内即时切换；Android 键盘名称也跟随手机语言。

## 下载与安装

当前版本为 **0.3.2**。需要 macOS 13+ 和 Android 12+，Mac 安装包同时支持 Intel 和 Apple Silicon。发布说明和安装包见 [GitHub Release 0.3.2](https://github.com/young4983/Macroid/releases/tag/0.3.2)，对应源码见 [Git 标签 `0.3.2`](https://github.com/young4983/Macroid/tree/0.3.2)。

- [下载 Mac DMG 安装文件](https://github.com/young4983/Macroid/releases/download/0.3.2/Macroid-macOS-universal.dmg)
- [下载 Mac ZIP 压缩包](https://github.com/young4983/Macroid/releases/download/0.3.2/Macroid-macOS-universal.zip)
- [下载 Android 助手 APK](https://github.com/young4983/Macroid/releases/download/0.3.2/Macroid.apk)（可选，Mac 应用会自动安装）
- [SHA256SUMS 校验文件](https://github.com/young4983/Macroid/releases/download/0.3.2/SHA256SUMS)

### 首次安装

1. 下载并打开 DMG，将 `Macroid.app` 拖到旁边的 `Applications`（应用程序）文件夹，再从“应用程序”中打开。使用 ZIP 时，先解压再拖入应用程序文件夹。
2. Mac 安装包已内置 ADB 和 Android 助手，日常使用无需安装 Android Studio 或 Android SDK。
3. 在手机开发者选项中开启 USB 调试，连接 Mac，并在手机上允许这台电脑调试。
4. 在主面板或菜单栏中选择设备并连接；Macroid 会安装助手。助手没有桌面图标，无需在手机上手动打开。

如果需要手动安装助手，可以使用 `adb install -r Macroid.apk`。仓库的 [`artifacts/`](artifacts/) 目录保留 DMG、应用压缩包、APK 和校验文件。

macOS 应用使用本地 ad-hoc 签名，没有 Developer ID 签名或 Apple 公证。首次打开时，如果系统提示无法验证开发者，请在 Finder 中右键点击应用并选择“打开”，或到“系统设置 → 隐私与安全性”允许打开。Android APK 使用本地开发密钥签名。

### 更新已有安装

1. 在旧版 Macroid 菜单栏中选择“退出 Macroid”，或按 `⌘Q`。仅关闭主面板不会退出；正常退出会断开设备并恢复本次会话控制的手机屏幕和输入法。
2. 下载并打开新版 DMG（或解压 ZIP），用新的 `Macroid.app` 替换“应用程序”中的旧版。不要同时运行旧版与新版。
3. 重新打开“应用程序”中的 Macroid 并连接手机。应用会通过覆盖安装更新内置 Android 助手，通常无需手动卸载助手。
4. 收藏、融合窗口位置/尺寸、置顶等偏好继续保留；“关屏使用”需要在每次连接后手动开启。可在菜单栏的“关于 Macroid”查看应用版本。

当前没有自动更新器，需要手动下载并替换应用。如果系统要求重新确认打开，按上面的首次打开步骤处理。

### 0.3.2 更新内容

- 在“设置 → 启动”开启“登录时启动 Macroid”，下次登录 macOS 时自动打开应用。
- 开始投屏或打开应用窗口时唤醒已连接的手机。仅使用滑动锁屏时会尝试自动进入，有 PIN、图案或密码时会在手机解锁后自动继续。

### 0.3 更新内容

- 融合窗口改为原生 macOS 外观，自由调整宽高；实际调整 Android 副屏尺寸，由应用决定是否切换平板布局。
- 调整尺寸时保留旧画面，新画面就绪后淡入；保留副屏 ID，并提供编码器失败恢复。
- 新增设备级“关屏使用”和每窗口独立置顶；关屏可在会话结束、连接断开及 Android agent 异常退出时恢复。
- 新增菜单栏入口：连接/断开、显示主面板、手机投屏、已有窗口、关屏、设置与帮助。选择设备连接时立即显示主面板及连接进度，成功后展示应用列表。
- Android 12 与 Android 16 真机已验证本次核心功能；详细范围及已知限制见[验证记录](docs/TESTING.md)。

### 运行 Macroid

1. 打开 Macroid，将 Android 手机通过 USB 连接到 Mac；手机需运行 Android 12 或更高版本，并在开发者选项中开启 USB 调试。
2. 在手机上确认“允许这台电脑进行 USB 调试”，回到 Macroid 的“设备”页选择设备并连接；也可以点击菜单栏叠窗图标 →“连接设备”→ 设备名，主面板会自动显示。
3. 在“应用”页点击应用图标，它会在独立窗口中打开；“手机屏幕”可投屏手机主屏。
4. 拖动融合窗口边缘可调整应用布局；“更多操作”菜单包含“窗口置顶”和“关屏使用”。关屏前先在手机上解锁，开关作用于当前设备所有窗口。是否有平板布局由应用决定。
5. 中文输入时，在窗口右上角启用 Macroid 键盘。退出或正常断开连接时，Macroid 会恢复原输入法并释放虚拟显示。

关闭主面板后，Macroid 继续驻留菜单栏并刷新设备。点击菜单栏的叠窗图标可重新显示主面板；要结束会话并退出应用，选择菜单中的“退出 Macroid”。

若要在登录 Mac 后自动打开 Macroid，可在主面板的“设置 → 启动”中开启“登录时启动 Macroid”。

开始投屏或打开应用窗口时，Macroid 会尝试唤醒已连接的手机。仅使用滑动锁屏时会尝试自动滑过锁屏。有 PIN、图案或密码时，请在手机上完成 Android 解锁，Mac 窗口会自动继续。手机重启后，如果 ADB 调试连接尚不可用，请先在手机上完成首次解锁，再连接 Macroid。

已连接时，菜单第一项显示设备名，其子菜单可断开连接。“已打开的窗口”可恢复最小化的应用窗口；“关屏使用”与投屏窗口中的同名开关共享设备状态。

也可以在“设备 → Wi-Fi 连接”中使用 Android 无线调试的配对码配对设备。无线连接不会自动接管已有 USB 会话，需要先断开后重新选择 Wi-Fi 设备连接。

## 截图

![Android 独立显示测试页](docs/screenshots/android12-independent-app.png)

## 已实现功能

| 功能 | 状态 |
| --- | --- |
| USB / 无线调试 | 设备发现、配对码配对、已配对设备连接和连接方式提示 |
| 独立应用窗口 | 每个窗口使用独立虚拟显示、H.264 流和输入目标；相同应用复用窗口 |
| 自适应融合窗口 | 无手机外壳、原生标题栏、自由比例、动态副屏尺寸和视频转场；布局由 Android 应用决定 |
| 融合清晰度 | 默认匹配显示器像素比例并提高码率；“更多操作 → 画面清晰度”可按应用选择兼容模式，保持界面逻辑大小 |
| 屏幕旋转 | 投屏随手机方向更新画面和窗口比例；工具栏及“更多操作”提供旋转 90°，可开启手机自动旋转 |
| 窗口置顶 | 每窗口独立切换，按应用或镜像窗口保存 |
| 关屏使用 | 物理面板关闭，保留编码和输入；按设备探测、退出恢复，独立守护处理 agent 异常退出 |
| 多窗口 | 最多四个；实际数量取决于手机编码器和应用限制 |
| Android 12/13 | 单独的兼容显示配置，不依赖 Android 14 的独立焦点标志 |
| Android 14+ | 开启每显示器独立焦点，仍需考虑厂商差异 |
| 手机主屏投屏 | Android 12/13 使用 SurfaceControl；Android 14+ 使用显示镜像接口 |
| 输入 | 点击、拖动、滚轮、返回、导航键和编辑快捷键 |
| 中文 / Unicode | Mac 系统输入法组合文字，Android Macroid IME 提交文本；启用时需要用户确认 |
| 文件 | 浏览共享存储、分块上传/下载、进度与取消；拒绝覆盖同名手机文件 |
| macOS UI | 原生窄面板、分段导航、应用图标网格、搜索、收藏、独立窗口、文件与设置 |
| 菜单栏 | 设备连接/断开、自动显示主面板、投屏、恢复已有窗口、关屏、设置与退出；主面板关闭后继续可用 |
| 编码兼容 | 查询编码器能力，自动降低帧率/分辨率，提供备用编码器和持久诊断 |

## 当前边界

- Android 12/13 的副屏通常无法获得可信显示权限，焦点、输入法和锁屏隔离不如新系统。支持独立显示，不保证手机和电脑输入完全互不影响。
- 应用的启动模式可能复用或迁移手机上的已有任务。Macroid 不创建 Android 容器、克隆账号或任意应用多实例。
- 部分应用禁止副屏、受保护视频捕获或被厂商系统拦截；Macroid 不绕过应用的安全限制。
- 当前尚未实现音频、通知同步、跨端文件拖放、电脑摄像头/麦克风映射、自动剪贴板同步和 USB/Wi-Fi 无缝迁移。协议会明确报告音频和虚拟摄像头能力为 `false`。
- 当前按设备主用户的共享存储设计；工作资料、其他用户和折叠屏切换仍需要更多测试。
- arm64 版本已完成交叉编译；发布前的 Mac 运行测试使用 Intel，Apple Silicon 实机覆盖仍有限。

## 项目结构

```text
Macroid/
├── macos/                    原生 Mac 应用、Swift 源码与测试
├── android/                  Android 助手和集成测试 fixture
├── protocol/macroid-v1.md    Macroid Wire v1 协议规范
├── scripts/                  构建、打包和集成测试脚本
├── docs/                     架构、验证记录和截图
└── artifacts/                发布 APK、Universal 2 DMG / ZIP 和校验值
```

## 从源码构建

环境要求：Xcode 26.1.1（或兼容版本）、Swift 6、JDK 21、Android SDK 36、Gradle 8.14.2 和 `platform-tools`。Android SDK 默认从 `$ANDROID_HOME` 或 `~/Library/Android/sdk` 读取。

```bash
./scripts/build.sh
./scripts/package.sh
```

构建脚本会先编译 Android APK，再把 APK、Universal ADB 和第三方声明放入 Mac 应用，最后构建包含 x86_64 与 arm64 的 `.app` 并进行本地 ad-hoc 签名。构建完成后，`scripts/package.sh` 会验证应用签名和内置 APK 一致性，生成 `artifacts/Macroid-macOS-universal.dmg`（含应用和 Applications 快捷入口）、ZIP 压缩包及本地源码归档，并更新 APK、DMG 和 ZIP 的 `artifacts/SHA256SUMS`。

也可以分别运行：

```bash
./scripts/build-android.sh
./scripts/build-macos.sh
```

首次构建后，可在 Android Studio 打开 `android/`，或在 Xcode 打开 `macos/Macroid.xcodeproj`。更新手机端源码后，需要重新执行完整构建，确保 Mac 应用内置 APK 与源码一致。

## 验证

```bash
swift test --package-path macos
cd android
./gradlew :app:lintDebug :app:assembleDebug :fixture:assembleDebug
cd ..
python3 scripts/smoke-android.py --serial emulator-5580 --output artifacts/testing/android31
```

集成测试必须明确指定模拟器序列号，默认拒绝对真机运行。不要让另一个 Macroid 会话同时使用同一模拟器。Mac 客户端真实连接和解码测试可以这样运行：

```bash
artifacts/Macroid.app/Contents/MacOS/Macroid \
  --integration-test emulator-5580 \
  --integration-output /absolute/path/to/macroid-test-output
```

更多设计与验证信息见 [架构说明](docs/ARCHITECTURE.md)、[协议规范](protocol/macroid-v1.md)、[验证记录](docs/TESTING.md) 和 [第三方声明](THIRD_PARTY_NOTICES.md)。

## 许可证

Macroid 使用 [MIT License](LICENSE)。第三方组件的版权和许可证见 [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md)。
