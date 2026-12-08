# EasyTier iOS/macOS Client — iOS 15 Fallback Fork

> [!IMPORTANT]
> **This is an unofficial iOS 15 fallback fork.** Upstream [EasyTier/EasyTier-iOS](https://github.com/EasyTier/EasyTier-iOS) requires iOS 16 or later and does not plan to support iOS 15 (see upstream issues [#8](https://github.com/EasyTier/EasyTier-iOS/issues/8) and [#23](https://github.com/EasyTier/EasyTier-iOS/issues/23)). This fork lowers the deployment target to **iOS 15.0** so the app can run on iOS 15 devices (e.g. TrollStore devices kept on iOS 15). iOS 16+ keeps the native implementation; only iOS 15 is degraded.
>
> - **Download:** TrollStore IPA from [Releases](https://github.com/syrr/EasyTier-iOS15/releases)
> - **iOS 15 degradations:** no App Shortcuts / interactive widget / Control Center toggle (widget is display-only), the `excludeCellularServices` / `excludeAPNs` / `excludeDeviceCommunication` tunnel options have no effect, multi-line text fields become single-line. Details in [docs/ios15-fallback.md](docs/ios15-fallback.md).
> - On iOS 16 or later, please use the upstream App Store / nightly build instead.

[简体中文](README_CN.md) | [English](README.md)

iOS/macOS native client application for EasyTier, a decentralized virtual private network solution.

### Overview

This is an iOS/macOS client for EasyTier VPN. It provides a user-friendly interface to connect to EasyTier networks on iOS/macOS devices, with support for Network Extension framework for system-level VPN integration.

### Screenshots

![Screenshots](Assets/screenshots.jpg)

### Installation

Available on the App Store (except for China mainland region):

<a href="https://apps.apple.com/app/easytier/id6788989728">
  <img src="https://developer.apple.com/assets/elements/badges/download-on-the-app-store.svg" alt="Download on the App Store" height="40">
</a>

### Nightly TrollStore build

On every push to `main`, the repository updates a credentials-free nightly Release IPA for TrollStore. The app and its extensions are ad-hoc signed with their required Network Extension and App Group entitlements.

### License

GNU General Public License v3.0 - See [LICENSE](LICENSE) file

### Project Links

- EasyTier: [EasyTier/EasyTier](https://github.com/EasyTier/EasyTier)
