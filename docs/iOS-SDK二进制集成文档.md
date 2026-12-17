# MATEYOU-SDK iOS 二进制集成文档（XCFramework 0.5.8）

> 适用对象：客户 iOS 开发人员。
> 交付形态：**编译后的二进制 XCFramework**，不含 Swift 实现源码。接口声明以 `.swiftinterface` 暴露，供编译器校验调用。
> 本文自包含：环境、引入、配置、权限、API 速查、错误码、验收清单与常见问题均在内。
> 中英双语文档见包内 `docs/zh-CN/` 与 `docs/en/`（01–10 + README，一一对应）。

---

## 1. 交付物与环境

| 项 | 值 |
|---|---|
| SDK 产品 | `V19Ring` |
| 版本 | 0.5.8（含 0.4.8 及之前的稳定性修复、0.5.0 红光/红外光测量协议、0.5.1 RRI 单值校验收紧、0.5.2 固件地址查询契约与 Q6 固件版本自动回退、0.5.3 Token 链路可靠性修复、0.5.4 OSA 回归确认、0.5.5 OSA 三处修复、0.5.6 写通道忙竞态修复）。**本 0.5.8 XCFramework 已按交接包 Swift 源码真重编并真实编入 OSA 三处修复与 `cancelWrite()` 清槽**（删除指令 `AA EA 00`、分段口径、`reserve=238/9` 体动分流到 `sportRecord/insert`），真机 `arm64` 哈希 `abf872043a13361a706b6dde930d4c26a83c7622622b08f49214ede709b39d42`（旧包 `2e71fe7e…` 未含修复，请勿再用）|
| 交付包 | `v19-ring-sdk-ios-bin-0.5.8.zip`（当前交付）；`v19-ring-sdk-ios-bin-0.5.7.zip` 及更早为历史包 |
| 二进制 | `V19Ring.xcframework`（真机 arm64 + 模拟器 arm64/x86_64） |
| 最低系统 | iOS 15.0（本包 XCFramework 由 Xcode 27.3 构建） |
| Swift tools | 5.9 语言模式（`.swiftinterface` 由 Swift 6.4.4 生成） |
| 第三方依赖 | 无；系统框架 Foundation / CoreBluetooth / CoreFoundation / UIKit |
| 签名 | XCFramework 无签名；最终 IPA 由宿主 App 签名 |

包内结构：

```
v19-ring-sdk-ios-bin-0.5.8/
├── README.md
├── MANIFEST.txt
├── SHA256SUMS.txt
├── V19Ring.xcframework/            ★ 唯一集成入口
├── config/
│   ├── ring-config-ios.json        iOS 推荐配置模板
│   ├── ring-config.json            共享模板
│   └── ring-api-config.json        云端接口非敏感模板
├── docs/
│   ├── iOS-SDK二进制集成文档.md     本文
│   ├── SDK_API对外接口文档.md       完整 API 参考
│   ├── SDK功能清单.md               全端能力清单
│   └── zh-CN/ + en/                中英双语对外文档 01–10 + README
└── examples/ios/RingExample.swift  最小调用示例
```

**校验完整性**（解压后在包根目录执行）：

```bash
shasum -a 256 -c SHA256SUMS.txt
```

包内**不含** Swift 源文件、XCTest、协议向量、渠道密钥与签名证书。请不要把 `ring-channel.local.json` 或任何证书打包进 App。

---

## 2. Xcode 集成

1. 解压交付包，把 `V19Ring.xcframework` 拖入 App 工程的 `Frameworks, Libraries, and Embedded Content`。
2. `Embed` 选择 **Embed & Sign**（XCFramework 是动态库，必须 embed；静态库场景按你们工程约定处理）。
3. 在需要使用的文件 `import V19Ring`。
4. 把 `config/ring-config-ios.json` 拖进 App Target（勾选 Target Membership）。
5. `Info.plist` 增加蓝牙用途描述：

```xml
<key>NSBluetoothAlwaysUsageDescription</key>
<string>用于连接并读取 V19 智能戒指的健康数据</string>
<!-- 兼容 iOS 12 及以下 -->
<key>NSBluetoothPeripheralUsageDescription</key>
<string>用于连接并读取 V19 智能戒指的健康数据</string>
```

> 首次隐私政策弹窗获得用户同意前，**不要**初始化 SDK 或开始扫描。App Privacy 需声明健康数据与蓝牙采集。

---

## 3. 初始化与配置

```swift
guard let url = Bundle.main.url(forResource: "ring-config-ios", withExtension: "json") else {
    fatalError("缺少 ring-config-ios.json")
}
let config = try RingConfig.load(Data(contentsOf: url))
let sdk = try RingSdk(config: config)   // 业务层必须持有 sdk，不要临时创建
```

`RingConfig` 关键字段（完整表见 `SDK_API对外接口文档.md`）：

| 字段 | 类型 | 说明 |
|---|---|---|
| `serviceUuid` | String | GATT 服务 UUID（36 字符） |
| `writeCharacteristicUuid` | String | 写特征 UUID |
| `notifyCharacteristicUuid` | String | 通知特征 UUID |
| `scanServiceUuid` | String? | 扫描过滤广播 UUID；**与 GATT 服务 UUID 是两个不同值**，为空时回退为 `serviceUuid` |
| `writeType` | String | `write` / `writeNoResponse` |
| `timeoutMs` | Double | 普通命令超时 1000～300000 |
| `measurementTimeoutMs` | Double | 测量命令超时 30000～300000 |
| `maxWriteBytes` | Int | 单包最大字节 3～20 |
| `historyLayout` / `historyLengthMode` | String | 历史数据解析布局，`raw`/`byte-length`、`payload`/`total` |

校验失败抛 `RingError`，`message` 为 `CONFIG_UUID_REQUIRED` / `INVALID_CONFIG` / `INVALID_CONFIG_LIMITS` / `INVALID_CONNECT_TIMEOUT` / `INVALID_CONNECT_RETRIES` / `INVALID_HISTORY_CONFIG`。

**UUID 请按实际硬件核对**，模板值仅作占位。

---

## 4. API 速查

完整方法签名与返回结构见 `docs/SDK_API对外接口文档.md`，这里只列门面常用入口。

### 4.1 连接与生命周期

| 方法 | 说明 |
|---|---|
| `open(_ done:)` | 初始化 BLE 中心，回调就绪状态 |
| `scan(_ done:)` | 扫描戒指；结果含名称、deviceId、RSSI |
| `connect(deviceId, _ done:)` | 连接指定外设；`deviceId` 是**系统外设 UUID**，不是 MAC |
| `isReady` / `disconnect` | 会话状态 / 主动断开并清空等待任务 |
| `onBluetoothStateChange(_:_:)` | 订阅系统蓝牙开关，注册后立即回调一次 |
| `requestEnableBluetooth(_:)` | 跳系统设置页；仅表示跳转成功，不代表蓝牙已开启 |

### 4.2 设备信息与版本

| 方法 | 说明 |
|---|---|
| `getFirmwareVersion` | 读 0x64 命令的 4 段固件版本，返回 `RingFirmwareInfo`（`version` / `segments` / `serial` / `source`）。**Q6：固件段全 0 时 SDK 自动回退 GATT DIS 0x2A26，此时 `source='DIS'`，固件版本以该返回为准**；`source='0x64'` 为私有命令原值 |
| `getDeviceInfoStrings` | 直读 GATT DIS `0x2A26/0x2A27/0x2A28` 固件/硬件/软件版本字符串 |
| `getDeviceTime` / `getDeviceTimeAlt` | 设备时间；主命令超时后可走备选命令 |

> 已知固件边界：部分产品 `AA 73 01` 返回拒绝帧（`errorCode 254 / 0xFE`），此时请以 DIS 软件版本字符串为准，不要当成 App 解析错误。Q6 场景下 `getFirmwareVersion` 已自动处理全 0 回退，无需调用方额外判断。

### 4.3 测量与数据流

| 方法 | 说明 |
|---|---|
| `measureHeartRate` / `measureSpo2` / `measureTemperature` 等 | 单次测量，部分命令需等待设备回包 |
| `startOsaRealtime` / `stopOsaRealtime` | OSA 持续监测（10h 自动关闭，逐秒回调） |
| `startRealtime` / `stopRealtime` | 0x85 实时流；**部分固件需先进入 OSA 模式才确认 0x85**，否则超时 |
| `startGreenLight(hz)` / `stopGreenLight` | 绿光原始 ADC 流，支持 25 / 50 / 100 Hz |
| `startRedInfraredLight` / `stopRedInfraredLight` | 红光/红外光测量（0.5.0 新增，固件 ≥ 01.08.06；停止后需重连） |
| `getRealtimeSnapshot` | 同步读最新一帧 realtime 缓存，未开启或断连后返回 nil |

**不提供**：呼吸率、HRV、触摸检测、血糖完整编排与云端算法查询也不在原生 SDK 内。

### 4.4 历史与云端

| 方法 | 说明 |
|---|---|
| `syncHistory` 系列 | 历史数据同步与重组 |
| `RingCloud` | 云端绑定、Token 注入、上传 |
| `RingCloud.getFirmwareDownloadPath(deviceMac:versionNum:)` | 查询固件升级包地址（0.5.2 契约：Header 带 `devMac`、Body 仅 `versionNum`；`firmwareUrl` 为空表示无可用升级包） |
| `setUserToken` | 客户登录后注入用户 Token；不要把渠道密钥打进 App |

> **关于 0.5.3 Token 链路修复**：0.5.3 为 Token 请求新增传输层重试、SDK 侧超时兜底与并发 `authorize()` 单飞，这些改动**作用于 uni-app x 共享层（UTS）及其生成物**。iOS 原生门面（`RingCloud.swift`）的 Token 请求本就具备 15 秒超时、且无并发抢占机制，不受该问题影响。若集成方在 iOS 侧使用 UTS 插件（而非本 XCFramework），请按插件 0.5.3 文档调整宿主 `RingHttpPost` 的超时兜底阈值。

> **关于 0.5.4 / 0.5.5 OSA 修复（本 XCFramework 已含）**：0.5.5 针对客户整夜 OSA 反馈修复三处，均已移植到 **iOS 原生 Swift 门面并编入本 XCFramework**：①上传成功后删除指令由 `AA 62 EE` 改为专帧 `AA EA 00`（`options.osaLegacyDeleteCommand=true` 可回退）；②`RingOsaHistory.batches()` 分段口径对齐正式 App（丢全 255 填充点、`hr==255` 切段、仅保留 `count>3`）；③`reserve=238/9` 体动样本拆到 `sportDetailList`，经 `RingCloud.uploadSport()` 走 `POST /api/ruoyi-system/sportRecord/insert`（`options.uploadSportDetail`，默认 true）。
>
> 新增编排入口 `RingOsaHistorySync`（读 0xEB → 映射 → OSA 上传 → 体动上传 → 成功才删），依赖注入与 UTS 真相源一致：
>
> ```swift
> let sync = RingOsaHistorySync(commands: sdk.commands, request: sdk.request, cloud: cloud)
> var opts = RingOsaSyncOptions()
> opts.mac = "AA:BB:CC:DD:EE:FF"   // 设备 MAC
> opts.deviceName = "Smart Ring"
> opts.firmwareVersion = "01.08.05"
> // 先 setUserToken 后再调用；回调在主队列
> sync.run(opts) { result in
>   // result.success / result.uploaded / result.sportUploaded / result.deleted
> }
> ```
>
> 删除门禁：任一分批上传失败即中止且**不删除**设备数据（失败保留）；删除失败也不撤销已上传数据。`deleteAfterUpload` 默认 true，可关。旧包（哈希 `2e71fe7e…`）不含以上编排，需升级到本包。

---

## 5. 错误码与恢复

| 码 | 含义 | 处理 |
|---|---|---|
| 254 / `0xFE` | 设备拒绝（未执行） | 检查功能是否开启、固件版本；**不是 App 解析错误** |
| `COMMAND_TIMEOUT` | 命令等满超时 | 核对固件状态；0x85 场景先走 OSA；SDK 侧为会话软复位，GATT 连接通常保持 |
| `NOT_READY_OR_GREEN_STREAM_ACTIVE` | 会话未就绪或被绿光流占用 | 停止绿光流或等待会话释放 |
| `CONFIG_*` | 配置校验失败 | 按第 3 节字段表修正配置 |

设备侧问题优先抓 `RingLogEntry` 日志和原始帧（十六进制），再与固件同事对齐，不要仅凭 UI 文案判断。

**关于"戒指测完就被动断连、且不自动恢复"**：这是 0.4.4 及更早 XCFramework 的已知缺陷（SDK-API-2026-017）。根因是 iOS 原生门面把 `COMMAND_TIMEOUT` / `PROTOCOL_ERROR` / 历史分页失败走物理断连，且断连回调的 `wasReady` 已被提前清零，自动重连不触发。0.4.5 源码已修复（会话级异常改软失败、保留 GATT 与 ready；传输级异常仍物理断连），0.4.6 又补齐 `0x5C` 呼吸率长测量超时，0.4.7 补齐 `RingCloud` 渠道凭证注入。上述修复均已随 **0.4.8 XCFramework 一并交付**，排查时确认包内 `V19Ring` 二进制构建时间即可。UTS 插件路径（uni-app x）自 0.4.4 起已具备软失败，不受此问题影响。

**关于"OSA 持续测量期间周期性收到断连事件"**：0.4.6 及更早版本在 `autoReconnect` 开启时，退避重连的每一轮连接失败都会通过 `onState` 上报一次 `disconnected`，宿主在 OSA 监测期间会周期性收到断连提示。**0.4.8 已修复**：重连循环中的单次连接失败不再上报 `disconnected`，宿主状态保持 `reconnecting`，仅真实物理断连或重连次数耗尽时才上报。同时写看门狗在 `timeoutMs` 之上增加 2500ms 余量（与 Android 对齐），避免命令超时与 GATT 超时同时触发物理断连。若仍见周期性断连，请核对包内 `V19Ring` 二进制版本（0.4.8+ 含 `duplicate disconnected suppressed during reconnect` 标记）。

**关于"固件版本读到 0.0.0.0"**：0.5.2 已实现 Q6 自动回退——`getFirmwareVersion` 检测到 0x64 应答固件段全 0 时，自动直读 GATT DIS `0x2A26` 并以 `source='DIS'` 返回真实版本。若仍返回全 0，说明 DIS 直读也失败，请抓日志并确认硬件 DIS 服务可读。

---

## 6. 线程、生命周期与常见坑

- SDK 状态回主队列维护；回调默认在主线程，耗时解析避免在回调里做。
- App 进后台前主动 `disconnect` 或让系统 suspension 处理；回到前台重新检查 `isReady`。
- **iOS 的 `deviceId` 是系统外设 UUID，不是 MAC**；云端绑定要真实 MAC 时须由宿主另取可信来源，不要从 `deviceId` 推断。
- 模拟器 CoreBluetooth 不可用：模拟器只能验证**编译与接口调用**，BLE 真机能力必须用真机调试（需 Apple Developer 账号）。
- SDK 不提供"静默开启蓝牙"；`requestEnableBluetooth` 只能跳设置页。
- 二进制包无源码调试符号；如需定位实现问题，请提供复现步骤与日志，由 SDK 方内部排查后出新版本。

---

## 7. 集成验收清单

- [ ] `shasum -a 256 -c SHA256SUMS.txt` 全部 OK
- [ ] `V19Ring.xcframework` 已 Embed & Sign，真机与模拟器均可 Command+B
- [ ] Info.plist 蓝牙用途描述齐全，首次权限弹窗正常
- [ ] 按硬件核对并写入 3 个 GATT UUID + 广播 UUID
- [ ] `open` → `scan` → `connect` 流程可连上戒指
- [ ] 读到固件版本与 DIS 版本字符串，能区分 `254/0xFE` 含义；固件段全 0 时 `getFirmwareVersion` 返回 `source='DIS'` 的真实版本
- [ ] （0.5.2）红光/红外光测量可在固件 ≥ 01.08.06 启动并有裸流样本（低固件返回 `FIRMWARE_TOO_OLD_FOR_RED_INFRARED`）
- [ ] （0.5.2）固件升级地址查询返回正确的 `firmwareUrl`（Header `devMac` / Body `versionNum`）
- [ ] 一次单次测量（心率/血氧/温度）有结果回显
- [ ] OSA 持续监测逐秒回调，能手动停止
- [ ] 绿光 50Hz / 100Hz 能启动并收到原始样本，能停止
- [ ] 历史同步与云端上传（Token 注入）联调通过
- [ ] （0.5.8）版本号与修复核对：包内 `MANIFEST.txt` / 集成文档标题均为 0.5.8；真机 `V19Ring` 二进制 SHA256 为 `abf872043a13361a706b6dde930d4c26a83c7622622b08f49214ede709b39d42`（**非**旧版 `2e71fe7e…` / `817c1792…`）；本包按 0.5.8 源码真重编，已含 OSA 三处修复与 `cancelWrite()` 清槽；`strings V19Ring | grep sportRecord/insert` 命中；`.swiftinterface` 可见 `RingOsaHistorySync` / `RingOsaHistory.batches` / `uploadSport` / `cancelWrite`
- [ ] （0.5.8）双语文档核对：`docs/zh-CN/` 与 `docs/en/` 各含 01–10 + README，基线标注为 SDK 0.5.8
- [ ] 隐私政策同意前未初始化 SDK / 未扫描；App Privacy 声明完整

---

## 8. FAQ

**Q：能不能给源码方便我们改？**
A：本次商务交付为二进制 XCFramework，仅通过 `.swiftinterface` 暴露接口。定制需求请反馈给 SDK 方，由 SDK 方评估后出新版本。

**Q：为什么 `startRealtime` 会超时？**
A：已实测固件 `01.08.05` 仅在 OSA 模式下确认 `AA 85 01`。请改用 `startOsaRealtime` 获取实时数据，或先进入 OSA 模式。

**Q：`getDeviceInfoStrings` 和 `getFirmwareVersion` 结果不一致？**
A：两者来源不同（GATT DIS 字符串 vs 0x64 命令 4 段整数），不要混用。0x64 被拒绝时以 DIS 为准。

**Q：绿光原始 ADC 值为什么不是心率？**
A：绿光流是传感器原始采样，不是心率/血氧结果；心率等由 SDK 的测量流程输出。

**Q：客户 Xcode 报 module 版本不匹配？**
A：构建时未开启 `Build Libraries for Distribution`，缺 `.swiftinterface`，需 SDK 方重新出包。
