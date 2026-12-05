# SideStore 简体中文版

基于 [SideStore](https://github.com/SideStore/SideStore) `develop` 分支（0.7.0）的简体中文构建，增加实时日志页与续签增强。

## 下载

**未签名 IPA**（用你自己的证书签，或丢进 NuGeStore 签）

```
https://github.com/NuGe1145/sidestore-cn/releases/download/latest/SideStore-CN-unsigned.ipa
```

大陆镜像：

```
https://gh-proxy.com/https://github.com/NuGe1145/sidestore-cn/releases/download/latest/SideStore-CN-unsigned.ipa
```

## 改了什么

| 文件 | 改动 |
|---|---|
| `zh-Hans.lproj/Localizable.strings` | 新增。987 条中文翻译，覆盖 98% 界面文案 |
| `SideStore/Core/Logging/SideStoreLogging.swift` | 新增 `LogBuffer` 环形缓冲（800 条），`debugLog`/`verboseLog` 同时写入 |
| `SideStore/Views/Settings/Diagnostics/OperationsLoggingControlView.swift` | 新增 `LiveLogView`：实时日志页，0.6 秒刷新，三色分级，暂停/复制/清空 |
| `SideStore/Views/Settings/Diagnostics/DeveloperOptionsView.swift` | 加入"实时日志"入口 |
| `AltStore/My Apps/MyAppsViewController.swift` | 续签增强：长按"全部续签"可选"只续签 2 天内到期的"；批量失败后自动重试一次；补日志埋点 |

界面文字走 `Localizable.strings`，不是硬编码替换，所以上游更新时不会大面积冲突。

## 完整源码

仓库根目录的 `src.tar.gz` 是完整源码快照（13 MB）。解压：

```sh
tar xzf src.tar.gz
```

## 编译

每次 push 到 `main` 会自动用 GitHub Actions 的 macOS runner 编译，产物覆盖 `latest` release。

流程在 `.github/workflows/build.yml`：解压源码包 → 拉 minimuxer/SideSign 子模块 → 装 Rust + iOS target → `xcodebuild` 无签名编译 → 注入 `zh-Hans` → 打包 → 发 Release。

## 已知限制

- **未签名**，需要自己的证书
- iOS 27.0 上登录可能报 `-80045`，这是 anisette 数据校验问题，官方 0.7.0 同样存在
- 只做了语言层和续签/日志，架构未重构

## 许可

SideStore 为 AGPL-3.0。本仓库的修改部分同样遵循该许可，`LICENSE` 保持不变。
