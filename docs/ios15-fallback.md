# iOS 15 fallback (fork branch `ios15-fallback`)

Upstream EasyTier-iOS requires iOS 16 (see upstream issues #8 and #23:
iOS 15 support is "not planned"). This fork branch lowers
`IPHONEOS_DEPLOYMENT_TARGET` to **15.0** for every target (macOS stays at
13.0) and shims the iOS 16-only APIs behind availability checks. On
iOS 16+ and macOS the native implementation is used unchanged; only
iOS 15 takes the degraded path.

## What is shimmed

All shims live in `EasyTier/Utils/Compatibility.swift` (plus the widget
extension) and keep the original call sites one rename away:

| iOS 16 API | Shim | iOS 15 behaviour |
| --- | --- | --- |
| `NavigationStack` | `AdaptiveNavigationStack` | `NavigationView` with `.stack` style |
| `NavigationLink(value:)` + `navigationDestination` | `AdaptivePaneLink` + hidden `isActive` link in `AdaptiveNavigation` | Button sets the selection; secondary column is pushed (compact) or shown beside the primary column (regular) |
| `LabeledContent` | `AdaptiveLabeledContent` | `HStack` label / spacer / content |
| `.formStyle(.grouped)` | `.adaptiveGroupedFormStyle()` | No-op; iOS 15 `Form` is already grouped |
| `.scrollDismissesKeyboard` | `.adaptiveScrollDismissesKeyboard()` | No-op |
| `TextField(axis: .vertical)` | `AdaptiveMultilineTextField` | Single-line field, text scrolls horizontally |
| `Font.monospaced()` | `Font.adaptiveMonospaced(_:)` | System font, monospaced design (all versions) |
| `ViewThatFits` | availability check in `StatusView` | Single column |
| `.topBarLeading` / `.topBarTrailing` | `ToolbarLeading` / `ToolbarTrailing` computed placements | `.navigationBarLeading` / `.navigationBarTrailing` |
| `Task.sleep(for:)` (`Duration`) | `Task.sleep(nanoseconds:)` | Same delay |
| `.widgetAccentable()` | `.adaptiveWidgetAccentable()` | No-op |

## What is degraded or unavailable on iOS 15

- **App Intents require iOS 16.** Shortcuts actions, the interactive
  widget toggle and the Control Center control do not exist on iOS 15.
  The widget is display-only there; tapping it opens the app. Intent
  types are marked `@available(iOS 16.0, macOS 13.0, *)` and the
  AppIntents framework is weak-linked (`-weak_framework AppIntents`) in
  the app and widget targets so the binaries still launch on iOS 15.
- **Tunnel options** `excludeCellularServices` / `excludeAPNs`
  (iOS 16.4) and `excludeDeviceCommunication` (iOS 17.4) have no effect
  on iOS 15; the toggles remain visible but are ignored by the system.
  `includeAllNetworks`, `excludeLocalNetworks` and `enforceRoutes`
  work on iOS 15.
- Multi-line text fields (server URL, keys, ACL descriptions) are
  single-line on iOS 15.
- The status view never uses the two-column layout on iOS 15.
- Form rows lose the `LabeledContent` alignment guide; values are
  right-aligned by a spacer instead.

The Rust core, the packet tunnel provider and the shared code needed no
changes: they only use APIs available well before iOS 15.

## Building

`.github/workflows/ios15-build.yml` archives the app with Xcode 27.2
(the oldest deployment target Xcode 27 supports is iOS 15), ad-hoc signs
it with the Network Extension and App Group entitlements, verifies that
every bundle declares `MinimumOSVersion` 15.0, and uploads a TrollStore
IPA as a workflow artifact. It does not publish a release.

Note: `CorePreview/Cargo.lock` pins `libc` to 0.2.189 and `mio` to
1.2.3. libc 0.2.190 removed a number of Apple-mobile items including
`RTAX_MAX`, which breaks `netdev` 0.31 (and the upstream nightly
archive build on 0.2.191); mio 1.2.5 requires libc >= 0.2.190, so it
is held at the version the stable `Core` lock already uses.

## Testing

Verified on a real device on 2026-12-08 (iPhone 12 mini, iOS 15.7,
TrollStore 2.1.5): create network, connect, repeated disconnect /
reconnect, node visible on the status page, and traffic to another
machine on the network all work. NE available memory stayed around
42 MB. Note: the first build (1.2.4 (4)) instantly disconnected with an
empty log on the same device; reinstalling over it with the breadcrumb
build (1.2.4 (6)) fixed it — root cause not fully identified (suspected
first-install NE/VPN profile registration issue or a timing race). If
instant disconnect happens, reinstall once; the log page shows NE
lifecycle breadcrumbs (`ne-breadcrumbs.log` in the App Group) for
diagnosis.

Xcode 27 cannot deploy to or debug an iOS 15 device and ships no iOS 15
simulator runtime, so verification is: CI archive build, then install
the TrollStore IPA on a real iOS 15 device and check

1. app launches, profile list / create / import / edit (including the
   advanced, DNS, route, port-forward and ACL panes) navigate correctly;
2. connect / disconnect works and traffic flows through the tunnel;
3. settings pane and license page open; log tab renders;
4. widget shows status and tapping it opens the app;
5. switching core version (stable / preview) still installs the
   matching network extension.

## Keeping up with upstream

Rebase `ios15-fallback` onto upstream `main`. Conflicts are expected
only where upstream touches the renamed call sites (`NavigationStack`,
`LabeledContent`, `.formStyle(.grouped)`, `.scrollDismissesKeyboard`,
`.monospaced()`, value-based `NavigationLink`, multi-line `TextField`);
re-apply the rename from the table above to any new occurrences.
