# 轻签

简体中文 iOS 侧载平台，基于 [SideStore](https://github.com/SideStore/SideStore) 0.7.0。UI 用 SwiftUI 从零重写，配对、签名、安装、续签复用原内核。适配 **iOS 26 / 27**。

当前版本：**v1.12**（2026-12-06）

## 检测更新

「我的 → 关于 → 检测更新」会读取本仓库的 GitHub 正式版本，按版本号逐段比较。

- 显示当前版本、线上最新版本、发布日期
- 有新版本时列出更新说明，并提供下载按钮（走 `gh-proxy` 镜像）与 Release 页面入口
- 也可一键复制下载链接；只读公开信息，不上传任何数据

## 下载

```
https://github.com/NuGe1145/sidestore-cn/releases/download/v1.12/SideStore-CN-unsigned.ipa
```

大陆镜像：

```
https://gh-proxy.com/https://github.com/NuGe1145/sidestore-cn/releases/download/v1.12/SideStore-CN-unsigned.ipa
```

滚动更新：

```
https://gh-proxy.com/https://github.com/NuGe1145/sidestore-cn/releases/download/latest/SideStore-CN-unsigned.ipa
```

SHA256：`15bb7084bd2efba60483bde660f88e0f18faa252543f8e0675b76b51c47dbbf0`（34,994,897 字节）

Bundle ID 仍是 `com.SideStore.SideStore`，旧版可直接覆盖安装。

## 界面

| 标签页 | 内容 |
|---|---|
| **应用** | 续签总览、最近到期天数、一键续签、剩余天数圆环、长按菜单、应用详情 |
| **安装** | 从文件装 IPA、从链接安装、源列表与源内应用 |
| **容器** | LiveContainer 安装/更新、文件与链接投递 IPA、容器应用启动台 |
| **我的** | 账号、连接、续签、数据、诊断、界面、关于 |

## 设置项

| 分组 | 项目 |
|---|---|
| 账号与证书 | App ID 额度（已用/剩余/明细列表）、证书管理、配置文件 |
| 连接 | 配对文件、测试连接、无线生成配对文件、连接配置、网络发现、本机 Anisette、Anisette 服务器、Anisette 客户端配置、重置 adi.pb、SideJITServer |
| 续签 | 到期阈值（1/2/3/7 天）、失败重试（0/1/2 次）、后台续签、禁用空闲超时 |
| 应用数量 | 解除 3 个 App 限制、本地上限 3→10、`validatedByFreeProfile` 标记检测、原理说明 |
| 安装与数据 | 开发者门户服务、备份与恢复、清理缓存、存储空间 |
| 诊断 | 报错排查、实时日志、错误日志、健康检查、开发者选项、实验特性、经典自定义 |
| 界面 | 界面语言（跟随系统 / 简体中文 / English） |
| 关于 | 检测更新（GitHub 正式版比对）、反馈问题、开源许可 |

深层页面复用原版实现，只换入口。

## 交互

- 所有设置行、入口卡、应用行都加了 `contentShape(Rectangle())`，点任意位置都能打开，不用只点最右边的箭头
- 开关行改成整行点击切换，`Toggle` 只负责显示
- 配对文件选择改用 UIKit `UIDocumentPickerViewController` + `asCopy`，不再走 SwiftUI `fileImporter` 的多层 sheet
- 声明了 `com.sidestore.pairing` UTI，可以从「文件」App 长按 → 共享 → 轻签导入

## 报错排查

**我的 → 诊断 → 报错排查**，按参考视频整理，步骤与视频一致：

| 错误 | 处理 |
|---|---|
| 503 / 401 / -45063 / -80045 | 关闭 On-Device Anisette → 换 Anisette 服务器 → 核对客户端配置 → 重置 adi.pb → 重登 |
| 22410 | 解决完 503 后出现就直接 Reset adi.pb，然后重登 |
| 23782 | Anisette 客户端配置 → 先拉取保存 → Client Info 版本号改 26.6、构建号改 25F84 → 保存重登 |
| Connection reset (code 54) | 确认 LocalDevVPN → 替换配对文件 → 刷新 |
| Unable to connect to device | 重启手机 → 检查 LocalDevVPN → 重新配对 |
| incorrect format | 更新 SideStore / LCSS 二合一 |

参考视频：【iOS】LiveContainer/SideStore 登录/续签常见问题/报错解决方法
UP 主：VenenoSix24 · 9P
https://www.bilibili.com/video/BV1vByeznE5u

## 登录与 Anisette

iOS 26/27 上，本机生成 anisette 数据会被 Apple 拒绝（`401` / `503` / `-45063`）。cn12 起默认关闭 On-Device Anisette，改走远程服务器。

- **我的 → 连接 → 本机 Anisette**：默认关闭；打开则回到本机生成
- **我的 → 连接 → Anisette 服务器**：选择可用节点，行副标题显示当前地址
- 公共节点失效时换一个即可；`-45063` 通常是节点的 ADI 数据过期

## 3 个 App 限制

iOS 的 `installd` 通过 App 包上的扩展属性 `com.apple.installd.validatedByFreeProfile` 判断是否计入免费额度。免费证书签名的 App 都带这枚标记；第三方工具删除它之后，系统就不再计数。

- **lara**：DarkSword 内核漏洞，iOS 17.0–18.7.1 / 26.0–26.0.1，直接删除 xattr
- **SparseBox**：SparseRestore，覆盖 xattr 值，每装或更新 3 个 App 要重跑

Apple 收紧的是漏洞入口（SparseRestore 在 18.1 beta 5 后受限，DarkSword 在 26.1 起不可用），**xattr 计数规则本身没有移除**。

「我的 → 应用数量」里的开关只做一件事：SideStore 本地按 10 个计算，不再用 3 拦你。它不删除 xattr，也不能让系统放行。旁边的「标记」是对 SideStore 自身 bundle 的真实 `getxattr` 检测，用工具处理后能看到状态变化。

> SideStore 不包含任何漏洞利用代码。iOS 27 目前没有公开的 xattr 删除工具，开关可以打开，但装第 4 个仍会被系统拒绝。

## 配对文件导入

原版的两个坑：只按 UTF-8 读文本，二进制 plist 失败；Lockdown 文件要求 10 个字段齐全，缺 `EscrowBag` 就判定无效。

现在的处理：

1. **三种入口**：文件选择、粘贴 XML、读剪贴板
2. **格式兼容**：XML / 二进制 plist / UTF-8 / UTF-16
3. **字段补全**：缺 `EscrowBag`（仅备份用）或 `WiFiMACAddress` 时补默认值并提示
4. **双重校验**：字段清单逐项 ✓/✗ + 官方 `PairingFileParser` 复验
5. **真实连接**：保存后启动 minimuxer，拿本机 UDID 与文件 UDID 对比

文件保存到 `Documents/PairingFile_Lockdown.plist` 或 `PairingFile_RemoteRP.plist`，原文件备份到 `Documents/PairingBackups/`。

> cn9 修复：文件选择器原先使用 `UTType.item`，导致 `UIDocumentPicker` 把所有文件判为不可选。现已改为 `public.data` 加 plist / xml / mobiledevicepairing 的具体类型。

## 续签

- 首页显示距离最近一次到期的天数
- 一键续签：有待续签的只处理待续签，否则全量
- 阈值与重试次数可调
- 单个应用可续签、重新签名、删除

## 容器

「容器」页是 LiveContainer 的调度台，共用同一张证书与配对文件。

- 安装 / 更新：从官方 Release 下载未签名 IPA，用当前证书签名
- 从文件装进容器：选本地 IPA，走系统分享面板交给 LiveContainer 导入
- 从链接装进容器：`livecontainer://install?url=` 直接调起容器安装，需要 3.3.0+
- 容器应用启动台：登记 bundle id 后一键启动，支持长按复制、移除

**为什么不能内嵌**：LiveContainer 要把 guest app 的 Mach-O 从 `MH_EXECUTE` 补丁成 `MH_DYLIB`，`dlopen` 加载，再用 dyld hook 替换 `NSBundle.mainBundle` 与 `_NSGetExecutablePath`，并依赖 `get-task-allow` 签名。这些能力宿主 App 拿不到，也无法代签。轻签做的是调度，不是内嵌。

## App ID 额度

**我的 → 账号与证书 → App ID 额度**

- 顶部显示已用 / 10、剩余、进度条
- 列表显示每个已注册 App ID 的名称、bundle id、到期天数，本机已装的标「本机」
- 进入页面自动同步，右上角可手动刷新
- 成功后缓存到本地，切换标签或页面重建都不会丢
- 每次切到「我的」标签会静默同步一次（40 秒节流）

## 主要文件

| 文件 | 说明 |
|---|---|
| `SideStore/CN/CNTheme.swift` | 设计系统与通用组件 |
| `SideStore/CN/CNRootView.swift` | 根视图、Tab、任务浮层、UI 替换入口 |
| `SideStore/CN/CNAppsView.swift` | 应用列表与详情 |
| `SideStore/CN/CNInstallView.swift` | IPA / 链接 / 源安装 |
| `SideStore/CN/CNContainersView.swift` | LiveContainer 安装、投递与启动台 |
| `SideStore/CN/CNAppIDListView.swift` | App ID 额度明细 |
| `SideStore/CN/CNUpdate.swift` | 检测更新 |
| `SideStore/CN/CNSettingsView.swift` | 设置中心与实时日志 |
| `SideStore/CN/CNPairingView.swift` | 配对导入界面 |
| `SideStore/CN/CNModels.swift` | 数据桥接与配对解析器 |
| `SideStore/CN/CNLegacySettings.swift` | 原版设置页入口 |
| `AltStore/SceneDelegate.swift` | 启动时替换根控制器 |
| `AltStore/Info.plist` | 显示名「轻签」、`livecontainer` scheme |

## 编译

push 到 `main` 自动用 GitHub Actions 的 macOS runner 编译（仅 `src.tar.gz`、`zh-Hans.lproj/**`、workflow 变化时触发）。

流程：解压源码包 → 拉 minimuxer/SideSign → 装 Rust + iOS target → `xcodebuild` 无签名编译 → 注入 `zh-Hans` → 改 `Info.plist` → 打包 → 发布。

## 完整源码

仓库根目录 `src.tar.gz` 是完整源码快照：

```sh
tar xzf src.tar.gz
```

## 已知限制

- **未签名**，需要自己的证书
- iOS 27 登录可能报 `-80045` 或 anisette 401，换 Anisette 服务器重试
- 免费 Apple ID 拿不到 App Group，小组件与备份受限，主 App 已做沙盒降级
- 界面语言切换后需从后台划掉 App 重开
- iOS 27 暂无公开的 xattr 删除工具，3 App 绕过等新工具
- 「添加到 Siri」「解除 3 个 App 限制」未放入新设置页：前者依赖旧 Intent 流程，后者在 iOS 26 已失效

## 许可

SideStore 为 AGPL-3.0，本仓库的修改部分同样遵循。
