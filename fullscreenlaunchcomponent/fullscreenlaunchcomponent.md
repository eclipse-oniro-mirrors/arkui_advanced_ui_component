# FullScreenLaunchComponent 代码背景介绍

## 项目概述

FullScreenLaunchComponent 是用于全屏启动原子化服务（Atomic Service）的组件，适用于第三方应用和原子化服务，不属于系统接口。宿主应用通过 `appId` 和 `options` 属性配置启动参数并触发启动：默认以 `bindContentCover` 全屏模态内嵌展示，不允许内嵌时通过 `openAtomicService` 以独立窗口启动。与系统接口 InnerFullScreenLaunchComponent（仅系统应用可用，通过 `LaunchController.launchAtomicService` 启动）的区别见其组件文档。

## 目录结构

```
fullscreenlaunchcomponent/
├── source/
│   ├── fullscreenlaunchcomponent.ets             # 全屏嵌入式组件实现
│   └── fullscreenlaunchcomponent_preview.ets    # 预览器空实现（不支持预览，仅打日志）
├── interfaces/
│   ├── BUILD.gn
│   ├── fullscreenlaunchcomponent.js              # 全屏嵌入式组件经过编译后的js侧的代码实现
│   ├── fullscreenlaunchcomponent.cpp             # NAPI 注册实现
│   ├── fullscreenlaunchcomponent.versionscript
│   └── fullscreenlaunchcomponent_preview.cpp/.js
```

## 核心功能

- **全屏启动**：支持内嵌（bindContentCover 全屏模态）与独立窗口拉起两种展示形态
- **生命周期管理**：提供 onTerminated 回调处理原子化服务终止事件
- **事件通信**：支持 onReceive 接收原子化服务回传事件（带白名单过滤）
- **错误处理**：提供 onError 回调统一处理启动失败的多种错误源
- **状态栏内容色控制**：接收 setStatusBarColor 事件后设置状态栏文字颜色，并在内嵌退出时恢复
- **防抖保护**：busy 忙守卫跳过重复点击

## 组件参数

- `appId`：原子化服务 App ID
- `options`：启动选项配置
- `content`：自定义内容构建器

## 回调事件

- `onError?: ErrorCallback`：启动错误回调，汇入四条错误源——① query 鉴权不通过（code 16000012、name `atomic_service_open_fail`）；② openAtomicService Promise reject（name `open_atomic_service_fail`）；③ openAtomicService 同步抛出（name `open_atomic_service_sync_fail`）；④ 内嵌 UIExtensionComponent.onError 透传
- `onTerminated?: Callback<TerminationInfo>`：原子化服务终止回调（转发自 UIExtensionComponent）
- `onReceive?: Callback<Record<string, Object>>`：接收事件回调，白名单过滤：仅转发键名含 `ohos.atomicService.window` 的项，剔除状态栏颜色内部键（`...function` 值为 setStatusBarColor、`...param.color.numeric`），全被剔除时不回调。数据来自外部元服务原样透传（WantParams 通道，值为 number/boolean/object 等任意基本类型组合），组件只做键名白名单过滤、不校验 value 内容，宿主须自行防御解析风险

## 关键技术点

- 点击后经 `abilityManager.queryAtomicServiceStartupRule()` 鉴权：允许内嵌时置 isShow=true，走 `bindContentCover` 全屏模态内嵌 `UIExtensionComponent` 展示；不允许内嵌或 query 抛错时降级 `context.openAtomicService(appId, options)` 独立窗口拉起（query 抛错走乐观降级弹窗拉起，而非报错阻断）
- 状态栏内容色（文字颜色）控制：收到 setStatusBarColor 事件后调 WindowManager.setStatusBarColor(mainWindowId, color)（参数校验 0~0xffffffff），bindContentCover onWillDisappear 时 clearStatusBarColor 恢复；napi 实现在 interfaces/*.cpp，ArkTS 源码中 WindowManager 为桩实现
- 重复点击防抖：checkAbilityBusy 布尔忙守卫，busy 期间重复点击直接跳过，finally 复位
- `ohos.param.key.requestComponentTerminate` 事件触发主动关闭内嵌（仅全屏组件有此处理）
- resetOptions() 强制注入启动参数：showMode=1、IsNotifyOccupiedAreaChange、IsModal、isFollowHostWindowMode（API≥20 判定并决定 WindowModeFollowStrategy 二选一）、launchType='FULL_SCREEN_LAUNCH'、isSystemApp、hostType、hostAppId
- 公共事件订阅处理分布式账号登出：登出时自动关闭内嵌窗（isShow=false，aboutToDisappear 反订阅）
- API 版本检测和能力适配
- 系统应用标识检测
