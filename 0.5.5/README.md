# V19Ring iOS SDK 0.5.5（二进制 XCFramework）

本包为**编译后的二进制 SDK**，不含 Swift 实现源码。客户在 Xcode 中以本地 Framework 方式集成，
接口声明通过 `.swiftinterface` 暴露，实现细节不随包交付。

- 版本：0.5.5
- 最低系统：iOS 15.0（XCFramework 由 Xcode 27.2 构建）
- 交付形态：V19Ring.xcframework（真机 arm64 + 模拟器 arm64/x86_64）
- 集成步骤：见 `docs/iOS-SDK二进制集成文档.md`
- API 参考：`docs/SDK_API对外接口文档.md`
- 能力清单：`docs/SDK功能清单.md`

## 目录

```
v19-ring-sdk-ios-bin-0.5.5/
├── README.md                     本文件
├── MANIFEST.txt                  版本、构建信息、校验值
├── SHA256SUMS.txt                逐文件校验清单
├── V19Ring.xcframework/          二进制 SDK（唯一集成入口）
├── config/                       GATT UUID / 云端非敏感配置模板
├── docs/                         集成文档 / API 文档 / 功能清单
└── examples/ios/RingExample.swift 最小调用示例
```

**不含** Swift 源码、XCTest、渠道密钥、签名证书。任何情况下都不要把 `ring-channel.local.json` 或证书放进 App 包。

## 校验

```bash
shasum -a 256 -c SHA256SUMS.txt   # macOS；Linux/Git Bash 用 sha256sum -c
```
