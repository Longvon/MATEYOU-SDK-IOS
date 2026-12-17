# MATEYOU-SDK · Integration Documentation

> **SDK 0.5.8** · Android Demo 1.13.66 · Updated 2026-12-15
> Public documentation for channel integrators and OEM customers. Internal engineering documents remain in [`../docs/`](../docs/00-文档中心.md).

## Choose a language / 选择语言

- [🇨🇳 中文（简体）](zh-CN/README.md)
- [🇬🇧 English](en/README.md)

## What is this SDK

MATEYOU-SDK is a Bluetooth ring access SDK for channel partners. It covers device scanning and connection, health measurement and history synchronization, OSA continuous monitoring, cloud authentication and data upload. Protocol is based on V08 firmware.

The SDK is a **functional pipeline only** (BLE + protocol + cloud upload). It contains **no real credentials** — credentials are injected at runtime by the host App. See [03-authentication](zh-CN/03-authentication.md) for details.

## Delivery formats

| Format | Platform | Source included |
| --- | --- | --- |
| Android AAR | Android (minSdk 23) | No |
| iOS Swift Package / XCFramework | iOS 13+ | Source / binary |
| HarmonyOS ArkTS HAR | HarmonyOS NEXT | No (bytecode) |
| uni-app x UTS plugin | Android / iOS / HarmonyOS | **Yes** (DCloud mechanism) |
| Node.js `server-sdk` | Node.js 18+ | Yes |

## Quick links (Chinese version, English in progress)

| Topic | Document |
| --- | --- |
| Overview | [01-overview](zh-CN/01-overview.md) |
| Quick start | [02-quick-start](zh-CN/02-quick-start.md) |
| Authentication | [03-authentication](zh-CN/03-authentication.md) |
| Facade API | [04-api-reference](zh-CN/04-api-reference.md) |
| BLE protocol | [05-ble-protocol](zh-CN/05-ble-protocol.md) |
| Cloud HTTP API | [06-cloud-api](zh-CN/06-cloud-api.md) |
| Platform integration | [07-platform-integration](zh-CN/07-platform-integration.md) |
| Error codes | [08-error-codes](zh-CN/08-error-codes.md) |
| FAQ | [09-faq](zh-CN/09-faq.md) |
| Changelog | [10-changelog](zh-CN/10-changelog.md) |

> **Note**: This repository is the SDK source workspace. The companion Android integration demo lives in `../MATEYOU-Android-SDK-Demo/docs-external/` (sibling directory layout required for the relative link to work).
