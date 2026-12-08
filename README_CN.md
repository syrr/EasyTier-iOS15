# EasyTier iOS/macOS 客户端 — iOS 15 降级 Fork

> [!IMPORTANT]
> **这是非官方的 iOS 15 降级 fork。** 上游 [EasyTier/EasyTier-iOS](https://github.com/EasyTier/EasyTier-iOS) 最低要求 iOS 16，且明确不计划支持 iOS 15（见上游 issue [#8](https://github.com/EasyTier/EasyTier-iOS/issues/8) 和 [#23](https://github.com/EasyTier/EasyTier-iOS/issues/23)）。本 fork 把 deployment target 降到 **iOS 15.0**，让 App 能在 iOS 15 设备上运行（例如为巨魔停留在 iOS 15 的设备）。iOS 16+ 保持原生实现，仅 iOS 15 降级。
>
> - **下载：** [Releases](https://github.com/syrr/EasyTier-iOS15/releases) 里的 TrollStore IPA
> - **iOS 15 降级项：** 无快捷指令 / 交互式 Widget / 控制中心开关（Widget 只显示状态），`excludeCellularServices` / `excludeAPNs` / `excludeDeviceCommunication` 三个隧道选项无效，多行输入框降为单行。详见 [docs/ios15-fallback.md](docs/ios15-fallback.md)。
> - iOS 16 及以上请使用上游 App Store / nightly 版本。

[简体中文](README_CN.md) | [English](README.md)

iOS/macOS 版 EasyTier 原生客户端，适用于去中心化虚拟专用网络解决方案。

### 概览

这是 EasyTier 的 iOS/macOS 客户端，提供友好的界面以在 iOS/macOS 设备上连接 EasyTier 网络，并使用 Network Extension 框架实现系统级 VPN 集成。

### 截图

![截图](Assets/screenshots.jpg)

### 安装

通过 App Store 获取（除中国大陆地区外）：

<a href="https://apps.apple.com/app/easytier/id6788989728">
  <img src="https://developer.apple.com/assets/elements/badges/download-on-the-app-store.svg" alt="在 App Store 下载" height="40">
</a>

### TrollStore IPA

每次提交推送到 `main` 分支时，仓库都会自动更新供 TrollStore 安装的 Nightly Release IPA。构建不需要 Apple 凭据，并会使用项目所需的网络扩展与 App Group entitlements 进行 ad-hoc 签名。

### 许可证

GNU General Public License v3.0 - 详见 [LICENSE](LICENSE)

### 项目链接

- EasyTier: [EasyTier/EasyTier](https://github.com/EasyTier/EasyTier)
