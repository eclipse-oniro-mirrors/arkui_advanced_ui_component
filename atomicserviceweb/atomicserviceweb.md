# AtomicServiceWeb 代码背景介绍

## 项目概述

AtomicServiceWeb 是 HarmonyOS 原子化服务的 Web 组件，提供 Web 内容加载和交互能力。

## 目录结构

```
atomicserviceweb/
├── source/
│   └── atomicserviceweb.ets    # Web组件实现
├── interfaces/
│   ├── BUILD.gn
│   ├── atomicserviceweb.js             # 编译后的js侧的代码实现
│   ├── atomicserviceweb.cpp            # native 侧代码实现
│   └── api_policy_adapter.cpp/.h       # API 策略适配
```

## 核心功能

- **Web 内容加载**：使用 `@ohos.web.webview` 加载网页内容
- **协议处理**：支持 tel:/mailto: 协议的处理
- **JS 桥**：向 H5 注入 `window.atomicServiceProxy.invokeJsApi`，注册约 20 个 JS API（router.*、navPathStack.*、asWeb.*、cameraPicker.pick、photoViewPicker.select、filePreview.openPreview、request.*、connection.getNetworkType、location.getLocation、account.login、payment.requestPayment）
- **Web 控制器**：配套 AtomicServiceWebController（getUserAgent/loadUrl/forward/backward/refresh 等）
- **域名黑名单管控**：对 http/https 请求经 WebSchemeHandler + atomicbasicengine 做域名黑名单管控（checkDomainBlockList）
- **权限白名单校验**：onPermissionRequest 摄像头/麦克风权限白名单校验
- **Web 调试**：debug 签名自动开启 Web 调试
- **文件操作**：支持文件选择、上传、预览功能
- **位置服务**：集成地理定位功能
- **网络管理**：支持网络连接状态管理

## 关键技术点

1. **原子化服务引擎集成**：动态加载 `atomicbasicengine` 模块
2. **权限管理**：使用 `abilityAccessCtrl` 处理权限请求
3. **支付服务**：集成 `paymentService` 支付能力（payment.requestPayment）
4. **华为账号登录**：通过 Account Kit（`@kit.AccountKit`）的 `authentication` 模块提供华为账号登录能力（account.login）
5. **行为打点**：使用 hiAppEvent 进行行为打点上报（HiAnalyticsUtil，api_diagnostic 域）

## 支持的协议

- `tel:` - 电话拨打
- `mailto:` - 邮件发送
