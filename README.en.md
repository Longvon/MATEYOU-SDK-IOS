# MATEYOU-SDK 0.5.8 · iOS Delivery Package (English)

> Source of truth: SDK **0.5.8** (`package.json`) · Delivery date: 2026-12-17
> 中文版本：[README.md](README.md)

This folder is the **complete self-contained delivery package** for iOS channel / OEM customers: binary SDK, config, example and bilingual docs are all in place — no second-layer archive to extract. Authorization credentials are injected externally by the host App at runtime; this package contains **no channel credentials**.

---

## 1. Directory structure

```
v19-ring-sdk-ios-0.5.8/                  ← this folder
├── README.md / README.en.md            Bilingual delivery notes (this file)
├── MANIFEST.txt                        Version, build info, checksum summary
├── SHA256SUMS.txt                      Checksum manifest for all files
├── V19Ring.xcframework/                ★ Binary SDK (the only integration entry)
│   ├── ios-arm64/                      Device slice
│   └── ios-arm64_x86_64-simulator/     Simulator slice (arm64 + x86_64)
├── config/
│   ├── ring-config-ios.json            iOS recommended config template
│   ├── ring-config.json                Shared config template
│   └── ring-api-config.json            Non-sensitive cloud API template
├── docs/
│   ├── iOS-SDK二进制集成文档.md         Integration guide (0.5.8)
│   ├── SDK_API对外接口文档.md           Full API reference
│   ├── SDK功能清单.md                   Full capability list
│   ├── zh-CN/                          Chinese docs 01–10 + README
│   └── en/                             English docs 01–10 + README
└── examples/ios/RingExample.swift      Minimal usage example
```

## 2. Binary SDK at a glance

- **Form**: `V19Ring.xcframework`, no Swift implementation source; interfaces exposed via 6 `.swiftinterface` files.
- **Minimum OS**: iOS 15.0 (built with Xcode 27.3); for iOS 13/14 use the Swift Package source.
- **Integration**: drag `V19Ring.xcframework` into Xcode → Embed & Sign; add `config/ring-config-ios.json` to the App Target. See `docs/iOS-SDK二进制集成文档.md`.
- **System dependencies**: Foundation / CoreBluetooth / CoreFoundation / UIKit; no third-party dependencies.

## 3. Bilingual docs (docs/)

`docs/zh-CN/` and `docs/en/` correspond 1:1 by number and filename for side-by-side reading:

| No. | 中文 | English | Topic |
|---|---|---|---|
| 01 | SDK 概览与交付形态 | Overview & Delivery Formats | What it is, supported platforms, deliverables |
| 02 | 快速开始 | Quick Start | Scan → connect → read → upload |
| 03 | 授权与凭据注入 | Authentication & Credential Injection | Credential types, token exchange, injection |
| 04 | 门面 API 参考 | Facade API Reference | `RingSdk` / `RingCloud` methods and constraints |
| 05 | BLE 协议与命令 | BLE Protocol & Commands | 0xAA frames, command codes, parsing, firmware fallback |
| 06 | 云端 HTTP 接口 | Cloud HTTP API | Bind / six uploads / nine queries |
| 07 | 平台集成指南 | Platform Integration | Android / iOS / Harmony / uni-app x |
| 08 | 错误码与排查 | Error Codes & Troubleshooting | Common error codes and handling |
| 09 | 常见问题 | FAQ | Connection, permissions, unbind, timeout, firmware gates |
| 10 | 版本变更摘要 | Changelog Summary | 0.4.x → 0.5.8 user-visible changes |

## 4. Version change: 0.5.2 → 0.5.8 (read before integration)

No new functionality in 0.5.8. This package includes the 0.5.3 Token reliability fix, 0.5.5 OSA fixes and 0.5.6 write-busy cleanup in its capability baseline. Token and write-busy fixes mainly apply to the UTS shared layer and Android / Harmony native packages; the iOS Swift facade already has timeout and cleanup behavior without concurrent pre-emption.

**Impact on the iOS native XCFramework Token chain: none.** The iOS native facade (`RingCloud.swift`) already has a 15-second timeout and no concurrent pre-emption issue, so it is unaffected.

**The OSA fixes are compiled into this XCFramework (rebuilt from 0.5.8 sources on 2026-12-17)**: delete command `AA EA 00`, `RingOsaHistory.batches()` segmentation, and `reserve=238/9` sport split to `sportRecord/insert`; new orchestration entry `RingOsaHistorySync`. Device `arm64` binary SHA256 is `abf872043a13361a706b6dde930d4c26a83c7622622b08f49214ede709b39d42...` (the old `2e71fe7e...` lacks the fix - do not use). See `docs/iOS-SDK二进制集成文档.md`.

Capabilities carried over from 0.5.2 (all present in this package): firmware update URL query (`devMac` header / `versionNum` body), all-zero firmware version auto-fallback to DIS (`source` field), tightened RRI single-value validation, red/infrared light measurement (firmware ≥ 01.08.06).

> If the integrator uses the UTS plugin on iOS instead of this XCFramework, adjust the host `RingHttpPost` timeout fallback per the 0.5.8 plugin docs (it should exceed `timeoutMs × (tokenRetries + 1)` + backoff, about 46 seconds by default).

## 5. Verification status (stated honestly)

- ✅ Swift XCTest: 12/12 passed; OSA source regression: 15/15 passed
- ✅ Gates: 13/13 PASS / 0 FAIL (8 SKIP: external tools/repositories not attached)
- ✅ XCFramework archive: device arm64 + simulator arm64/x86_64, 6 `.swiftinterface` files
- ✅ Compile smoke test: `import V19Ring` and key API type-check passed against both device arm64 and simulator SDKs
- ✅ Bilingual docs: 1:1 (11 × 2), all at 0.5.8 baseline, 0 broken links, no internal path leaks
- ⚠️ **Real-device BLE integration**: scan / connect / command responses / history paging / firmware fallback must be verified against a real ring
- ⚠️ **Real cloud gateway**: token, bind, six uploads must be verified against the channel gateway
- ⚠️ iOS 13/14: this binary requires iOS 15+; use the source version for older OS

## 6. Checksums

```bash
shasum -a 256 -c SHA256SUMS.txt   # macOS
sha256sum -c SHA256SUMS.txt       # Linux
```
