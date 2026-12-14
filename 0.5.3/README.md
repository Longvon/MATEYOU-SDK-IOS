# MATEYOU-SDK 0.5.3 · iOS 交付包（中文）

> 版本真相源：SDK **0.5.3**（`package.json`）· 交付日期：2026-12-14
> English: [README.en.md](README.en.md)

本文件夹是 iOS 渠道 / OEM 客户的**完整自包含交付包**：二进制 SDK、配置、示例与中英双语文档均已就位，无需再解压第二层压缩包。授权凭证由宿主 App 运行时外部注入，本包**不含任何渠道密钥**。

---

## 一、目录结构

```
v19-ring-sdk-ios-0.5.3/                  ← 本文件夹
├── README.md / README.en.md            中英交付说明（本文件）
├── MANIFEST.txt                        版本、构建信息、校验摘要
├── SHA256SUMS.txt                      全文件校验清单
├── V19Ring.xcframework/                ★ 二进制 SDK（唯一集成入口）
│   ├── ios-arm64/                      真机切片
│   └── ios-arm64_x86_64-simulator/     模拟器切片（arm64 + x86_64）
├── config/
│   ├── ring-config-ios.json            iOS 推荐配置模板
│   ├── ring-config.json                共享配置模板
│   └── ring-api-config.json            云端接口非敏感模板
├── docs/
│   ├── iOS-SDK二进制集成文档.md         集成主文档（0.5.3）
│   ├── SDK_API对外接口文档.md           完整 API 参考
│   ├── SDK功能清单.md                   全端能力清单
│   ├── zh-CN/                          中文对外文档 01–10 + README
│   └── en/                             English docs 01–10 + README
└── examples/ios/RingExample.swift      最小调用示例
```

## 二、二进制 SDK 要点

- **交付形态**：`V19Ring.xcframework`，无 Swift 实现源码，接口经 `.swiftinterface` 暴露（6 个）。
- **最低系统**：iOS 15.0（Xcode 27.2 构建）；需 iOS 13/14 请用 Swift Package 源码版。
- **集成方式**：Xcode 拖入 `V19Ring.xcframework` → Embed & Sign；`config/ring-config-ios.json` 加入 App Target。详见 `docs/iOS-SDK二进制集成文档.md`。
- **系统依赖**：Foundation / CoreBluetooth / CoreFoundation / UIKit，无第三方依赖。

## 三、中英双语文档（docs/）

`docs/zh-CN/` 与 `docs/en/` 编号、文件名一一对应，可对照阅读：

| 编号 | 中文 | English | 主题 |
|---|---|---|---|
| 01 | SDK 概览与交付形态 | Overview & Delivery Formats | 是什么、支持哪些端、交付物 |
| 02 | 快速开始 | Quick Start | 扫描→连接→读取→上传 |
| 03 | 授权与凭据注入 | Authentication & Credential Injection | 凭据分类、Token 换取、注入 |
| 04 | 门面 API 参考 | Facade API Reference | `RingSdk` / `RingCloud` 方法与约束 |
| 05 | BLE 协议与命令 | BLE Protocol & Commands | 0xAA 帧、命令字、解析、固件回退 |
| 06 | 云端 HTTP 接口 | Cloud HTTP API | 绑定 / 六类上报 / 九类查询 |
| 07 | 平台集成指南 | Platform Integration | Android / iOS / Harmony / uni-app x |
| 08 | 错误码与排查 | Error Codes & Troubleshooting | 常见错误码与处理 |
| 09 | 常见问题 | FAQ | 连接、权限、解绑、超时、固件门槛 |
| 10 | 版本变更摘要 | Changelog Summary | 0.4.x → 0.5.3 对外可见变更 |

## 四、版本变更：0.5.2 → 0.5.3（对接必读）

0.5.3 的核心变更是 **Token 链路可靠性修复**（超时兜底 + 传输层重试 + 并发单飞），修复客户侧 `osaSyncTokenTimeout` 报错。该项仅作用于 **uni-app x 共享层（UTS）及其生成物**（Android / iOS / Harmony 的 UTS 插件、经典 JS SDK）。

**对 iOS 原生 XCFramework 的影响：无代码变更。** iOS 原生门面（`RingCloud.swift`）的 Token 请求本就具备 15 秒超时、且无并发抢占机制，不存在该问题。本包实现与 0.5.2 一致，版本号对齐到 0.5.3。

延续自 0.5.2 的能力（本包均已具备）：固件升级地址查询（`devMac` Header / `versionNum` Body）、固件版本全 0 自动回退 DIS（`source` 字段）、RRI 单值校验收紧、红光/红外光测量（固件 ≥ 01.08.06）。

> 若集成方在 iOS 侧使用的是 UTS 插件而非本 XCFramework，请按插件 0.5.3 文档调整宿主 `RingHttpPost` 的超时兜底阈值（应大于 `timeoutMs × (tokenRetries + 1)` + 退避，默认约 46 秒）。

## 五、验证状态（如实标注）

- ✅ Swift 编译 + XCTest：通过（3 项测试，0 失败）
- ✅ 门禁：12 项 PASS / 0 FAIL（UTS 四端转译经本机 HBuilderX 通过）
- ✅ XCFramework 归档：真机 arm64 + 模拟器 arm64/x86_64，6 个 `.swiftinterface`
- ✅ 宿主工程编译 + iPhone 17 模拟器实跑：配置加载、命令生成、`source` 字段、RSA 加密均通过
- ✅ 双语文档：中英 1:1（11 × 2）、版本基线全为 0.5.3、0 断链、无内部路径泄漏
- ⚠️ **真机 BLE 联调**：扫描 / 连接 / 各命令应答 / 历史分片 / 固件回退需在真机对戒指逐项验收
- ⚠️ **云端真实网关**：Token、绑定、六类上报需接入渠道网关验证
- ⚠️ iOS 13/14：本二进制包最低 iOS 15，旧系统请用源码版

## 六、校验

```bash
shasum -a 256 -c SHA256SUMS.txt   # macOS
sha256sum -c SHA256SUMS.txt       # Linux
```
