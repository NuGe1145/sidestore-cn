# SideStore 简体中文版 · 全新界面

基于 [SideStore](https://github.com/SideStore/SideStore) 0.7.0 的简体中文改版。UI 层用 SwiftUI 从零重写，内核（配对、签名、安装、续签）保持原样。适配 **iOS 26 / 27**。

当前版本：**v0.7.0-cn8**（2026-12-06）

## 下载

```
https://github.com/NuGe1145/sidestore-cn/releases/download/v0.7.0-cn8/SideStore-CN-unsigned.ipa
```

大陆镜像：

```
https://gh-proxy.com/https://github.com/NuGe1145/sidestore-cn/releases/download/v0.7.0-cn8/SideStore-CN-unsigned.ipa
```

滚动更新：

```
https://gh-proxy.com/https://github.com/NuGe1145/sidestore-cn/releases/download/latest/SideStore-CN-unsigned.ipa
```

SHA256：`86fe6efc5ad09e5dacd7bd8b7ffbae4a5dc448c5de687778be3d4c47d8d97560`（35,801,393 字节）

## 界面

| 标签页 | 内容 |
|---|---|
| **应用** | 续签总览、最近到期天数、一键续签、剩余天数圆环、长按菜单、应用详情 |
| **安装** | 从文件装 IPA、从链接安装、源列表与源内应用 |
| **容器** | LiveContainer 安装 / 更新 / 打开、装进容器的三步说明 |
| **我的** | Apple ID、配对文件、到期阈值、失败重试、后台续签、界面语言、实时日志 |

设计：渐变主卡、22pt 连续圆角、SF Rounded、深浅色自适应，不依赖 storyboard。

## 配对文件导入（重点）

原版的两个坑：只按 UTF-8 读文本，二进制 plist 直接失败；Lockdown 文件要求 10 个字段全齐，缺 `EscrowBag` 就判定无效。

现在的处理：

1. **三种入口**：文件选择（不限扩展名）、粘贴 XML、读剪贴板
2. **格式兼容**：XML / 二进制 plist / UTF-8 / UTF-16
3. **字段补全**：缺 `EscrowBag`（仅备份用）或 `WiFiMACAddress` 时自动补默认值，并明确提示
4. **双重校验**：字段清单逐项 ✓/✗ + 官方 `PairingFileParser` 复验
5. **真实连接**：保存后启动 minimuxer 连设备，拿本机 UDID 与文件 UDID 对比，不一致直接标出

文件保存到 `Documents/PairingFile_Lockdown.plist` 或 `PairingFile_RemoteRP.plist`，原文件备份到 `Documents/PairingBackups/`。

## 续签

- 首页显示「距离最近一次到期还有几天」
- 一键续签：有待续签的应用时只处理待续签的应用，否则处理全部应用
- 阈值 1 / 2 / 3 / 7 天，失败重试 0 / 1 / 2 次
- 单个应用可续签、重新签名、删除
- 全局进度浮层 + 结果提示

## 容器

「容器」页负责 LiveContainer 的下载、签名安装与启动，与 SideStore 共用证书和配对文件。容器内应用的签名注入由 LiveContainer 自己完成，这是系统进程限制，SideStore 无法代替。

## 主要文件

| 文件 | 说明 |
|---|---|
| `SideStore/CN/CNTheme.swift` | 设计系统与通用组件 |
| `SideStore/CN/CNRootView.swift` | 根视图、Tab、任务浮层、UI 替换入口 |
| `SideStore/CN/CNAppsView.swift` | 应用列表与详情 |
| `SideStore/CN/CNInstallView.swift` | IPA / 链接 / 源安装 |
| `SideStore/CN/CNContainersView.swift` | LiveContainer 入口 |
| `SideStore/CN/CNSettingsView.swift` | 设置与实时日志 |
| `SideStore/CN/CNPairingView.swift` | 配对导入界面 |
| `SideStore/CN/CNModels.swift` | 数据桥接与配对解析器 |
| `AltStore/SceneDelegate.swift` | 启动时替换根控制器 |
| `AltStore/Info.plist` | 增加 `livecontainer` 查询 scheme |

旧界面与全部底层代码保留，新 UI 通过 `cn.newUI`（默认开启）切换。

## 编译

push 到 `main` 会自动用 GitHub Actions 的 macOS runner 编译（仅 `src.tar.gz`、`zh-Hans.lproj/**`、workflow 变化时触发）。

流程：解压源码包 → 拉 minimuxer/SideSign → 装 Rust + iOS target → `xcodebuild` 无签名编译 → 注入 `zh-Hans` → 改 `Info.plist` → 打包 → 发布。

## 完整源码

仓库根目录 `src.tar.gz` 是完整源码快照（13 MB）：

```sh
tar xzf src.tar.gz
```

## 已知限制

- **未签名**，需要自己的证书
- iOS 27 登录可能报 `-80045` / `-80046`，anisette 校验问题，官方 0.7.0 同样存在
- 免费 Apple ID 拿不到 App Group，小组件与备份受限，主 App 已做沙盒降级
- 界面语言切换后需从后台划掉 App 重开

## 许可

SideStore 为 AGPL-3.0，本仓库的修改部分同样遵循。
