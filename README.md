# SideStore 简体中文版

基于 [SideStore](https://github.com/SideStore/SideStore) `develop` 分支（0.7.0）的简体中文构建，增加实时日志、续签增强、用户自定义与配对误判修复。适配 **iOS 26 / 27**。

当前版本：**v0.7.0-cn7**（2026-12-06）

## 下载

**未签名 IPA**（用你自己的证书签，或丢进 NuGeStore 签）

```
https://github.com/NuGe1145/sidestore-cn/releases/download/v0.7.0-cn7/SideStore-CN-unsigned.ipa
```

大陆镜像：

```
https://gh-proxy.com/https://github.com/NuGe1145/sidestore-cn/releases/download/v0.7.0-cn7/SideStore-CN-unsigned.ipa
```

滚动更新（始终指向最新构建）：

```
https://gh-proxy.com/https://github.com/NuGe1145/sidestore-cn/releases/download/latest/SideStore-CN-unsigned.ipa
```

SHA256：`7455167702c6c4ec03df863a04c107f3d2ecacb14c6d35bdaa80bc7f716ed612`（35,393,451 字节）

## 改了什么

| 文件 | 改动 |
|---|---|
| `zh-Hans.lproj/Localizable.strings` | 新增。1486 条中文翻译，覆盖主 App、设置、侧载/续签流程、错误提示、AltWidget |
| `SideStore/Core/Logging/SideStoreLogging.swift` | 新增 `LogBuffer` 环形缓冲（800 条），`debugLog`/`verboseLog` 同时写入 |
| `SideStore/Views/Settings/Diagnostics/OperationsLoggingControlView.swift` | 新增 `LiveLogView`：0.6 秒刷新，三色分级，只看错误、暂停、复制、清空 |
| `SideStore/Views/Settings/Diagnostics/DeveloperOptionsView.swift` | 加入「实时日志」入口 |
| `AltStore/My Apps/MyAppsViewController.swift` | 续签增强：长按「全部续签」可选「只续签到期的」；阈值 1/2/3/7 天；失败重试 0/1/2 次 |
| `SideStore/AppBootManager.swift` | 配对握手三次重试 + 退避；按 reason 分类，握手失败不再误判为配对文件损坏 |
| `Shared/Extensions/FileManager+SharedDirectories.swift` | App Group 不可用时降级到沙盒 `SideStoreShared`，拿到真 group 后自动迁移数据 |
| `Shared/Extensions/Bundle+AltStore.swift` | App Group 匹配放宽：优先官方 ID，否则接受任意 `group.*` |
| `SideStore/Views/Settings/UserCustomizationsView.swift` | 「界面与续签」区块：语言、阈值、重试次数、重置引导 |
| `Shared/UserDefaults+AltStore.swift` | 新增 `interfaceLanguage`、`refreshExpiryDays`、`refreshRetryCount` |

界面文字走 `Localizable.strings`，不是硬编码替换，所以上游更新时不会大面积冲突。设置页 storyboard 的静态标题在运行时替换。

## 功能位置

- 实时日志：设置 → 诊断 → 开发者选项 → 实时日志
- 用户自定义：设置 → 用户自定义 → 界面与续签
- 只续签到期的：长按「全部续签」

## 安装

未签名，需要自签：

1. **设备端**：用已装好的 SideStore / NuGeStore 打开 IPA，选证书签名安装。
2. **电脑**：AltStore / Sideloadly / Xcode 签名安装。

免费 Apple ID 7 天需续签一次；付费开发者账号 1 年。

## 完整源码

仓库根目录的 `src.tar.gz` 是完整源码快照（13 MB）。解压：

```sh
tar xzf src.tar.gz
```

## 编译

push 到 `main` 会自动用 GitHub Actions 的 macOS runner 编译（仅 `src.tar.gz`、`zh-Hans.lproj/**`、workflow 变化时触发），产物覆盖同名 tag release 与 `latest`。

流程在 `.github/workflows/build.yml`：解压源码包 → 拉 minimuxer/SideSign 子模块 → 装 Rust + iOS target → `xcodebuild` 无签名编译 → 注入 `zh-Hans` → 改 `Info.plist` 本地化字段 → 打包 → 发布。

## 已知限制

- **未签名**，需要自己的证书
- iOS 27.0 上登录可能报 `-80045` / `-80046`，anisette 数据校验问题，官方 0.7.0 同样存在
- 免费 Apple ID 拿不到 App Group：小组件与备份受限，主 App 已做沙盒降级，功能完整
- 语言切换后需从后台划掉 App 重开（bundle 本地化在进程启动时确定）

## 许可

SideStore 为 AGPL-3.0。本仓库的修改部分同样遵循该许可，`LICENSE` 保持不变。
