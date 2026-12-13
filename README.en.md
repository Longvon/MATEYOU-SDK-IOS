# MATEYOU-SDK 0.5.2 · iOS Delivery Package (English)

> Source of truth: SDK **0.5.2** (`package.json`) · Delivery date: 2026-12-13
> 中文版本：[README.md](README.md)

This folder is the **complete self-contained delivery package** for iOS channel / OEM customers: binary SDK, config, example and bilingual docs are all in place — no second-layer archive to extract. Authorization credentials are injected externally by the host App at runtime; this package contains **no channel credentials**.

---

## 1. Directory structure

```
v19-ring-sdk-ios-0.5.2/                  ← this folder
├── README.md / README.en.md            Bilingual delivery notes (this file)
├── MANIFEST.txt                        Version, build info, checksum summary
├── SHA256SUMS.txt                      Checksums for all files
├── V19Ring.xcframework/                ★ Binary SDK (only integration entry)
│   ├── ios-arm64/                      Device slice
│   └── ios-arm64_x86_64-simulator/     Simulator slice (arm64 + x86_64)
├── config/
│   ├── ring-config-ios.json            iOS recommended config template
│   ├── ring-config.json                Shared config template
│   └── ring-api-config.json            Cloud API non-sensitive template
├── docs/
│   ├── iOS-SDK二进制集成文档.md         Main integration guide (0.5.2)
│   ├── SDK_API对外接口文档.md           Full API reference
│   ├── SDK功能清单.md                   Cross-platform feature list
│   ├── zh-CN/                          Chinese external docs 01–10 + README
│   └── en/                             English external docs 01–10 + README
└── examples/ios/RingExample.swift      Minimal call example
```

## 2. Binary SDK highlights

- **Format**: `V19Ring.xcframework`, no Swift implementation source; interfaces exposed via 6 `.swiftinterface` files.
- **Minimum OS**: iOS 15.0 (built with Xcode 27.2); use the Swift Package source for iOS 13/14.
- **Integration**: drag `V19Ring.xcframework` into Xcode → Embed & Sign; add `config/ring-config-ios.json` to the App Target. See `docs/iOS-SDK二进制集成文档.md`.
- **System dependencies**: Foundation / CoreBluetooth / CoreFoundation / UIKit; no third-party dependencies.

## 3. Bilingual documentation (docs/)

`docs/zh-CN/` and `docs/en/` are 1:1 aligned by number and filename:

| No. | 中文 | English | Topic |
|---|---|---|---|
| 01 | SDK 概览与交付形态 | Overview & Delivery Formats | What it is, platforms, artifacts |
| 02 | 快速开始 | Quick Start | Scan → connect → read → upload |
| 03 | 授权与凭据注入 | Authentication & Credential Injection | Credential types, token exchange, injection |
| 04 | 门面 API 参考 | Facade API Reference | `RingSdk` / `RingCloud` methods and constraints |
| 05 | BLE 协议与命令 | BLE Protocol & Commands | 0xAA frames, commands, parsing, firmware fallback |
| 06 | 云端 HTTP 接口 | Cloud HTTP API | Bind / six uploads / nine queries |
| 07 | 平台集成指南 | Platform Integration | Android / iOS / Harmony / uni-app x |
| 08 | 错误码与排查 | Error Codes & Troubleshooting | Common errors and handling |
| 09 | 常见问题 | FAQ | Connection, permissions, unbind, timeout, firmware gate |
| 10 | 版本变更摘要 | Changelog Summary | Integrator-visible changes through 0.5.2 |

## 4. Key changes in 0.5.2 (read before integration)

1. Firmware URL query: `getFirmwareDownloadPath(deviceMac, versionNum)` now sends `devMac` in the Header and only `versionNum` in the Body.
2. Firmware auto-fallback (Q6): when the last four bytes of `AA 64 00` are all zero, the SDK reads GATT DIS `0x2A26`; `getFirmwareVersion()` returns `RingFirmwareInfo` with a new `source` field (`0x64` / `DIS`).
3. RRI validation tightened (Q2): `baseDataRecord` type=5 accepts one integer string per sample only.
4. Red/infrared light measurement (0.5.0): requires firmware ≥ 01.08.06.

## 5. Verification status (as stated)

- ✅ Swift build + XCTest: PASS (3 tests, 0 failures)
- ✅ XCFramework archive: device arm64 + simulator arm64/x86_64, 6 `.swiftinterface` files
- ✅ Consumer compile + iPhone 17 simulator run: config load, command generation, `source` field and RSA encryption all PASS
- ✅ Bilingual docs: zh/en 1:1 (11 × 2), all baselines 0.5.2, 0 broken links, no internal paths leaked
- ⚠️ **On-device BLE verification**: scan / connect / command responses / history paging / firmware fallback must be checked against a real ring on device
- ⚠️ **Live cloud gateway**: token, binding and six uploads must be validated against the channel's gateway
- ⚠️ iOS 13/14: this binary requires iOS 15+; use the source package for older systems

## 6. Verification

```bash
shasum -a 256 -c SHA256SUMS.txt   # macOS
sha256sum -c SHA256SUMS.txt       # Linux
```
