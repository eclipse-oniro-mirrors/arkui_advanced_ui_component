# HalfScreenLaunchComponent 代码背景介绍

## 项目概述

HalfScreenLaunchComponent 是 HarmonyOS 元服务的半屏启动组件，支持以半屏弹窗模式拉起和展示元服务。

## 目录结构

```
halfscreenlaunchcomponent/
├── source/
│   └── halfscreenlaunchcomponent.ets    # 半屏嵌入式组件实现
├── interfaces/
│   ├── BUILD.gn
│   ├── halfscreenlaunchcomponent.js     # 半屏嵌入式组件经过编译后的js侧的代码实现
│   ├── halfscreenlaunchcomponent.cpp    # NAPI 注册（atomicservice.HalfScreenLaunchComponent）
│   └── halfscreenlaunchcomponent.versionscript
```

## 核心功能

- **半屏弹窗**：以半屏嵌入式模式拉起元服务
- **生命周期管理**：提供 onTerminated 回调处理元服务终止事件
- **事件通信**：支持 onReceive 接收元服务回传事件（带白名单过滤）
- **错误处理**：提供 onError 回调处理启动失败
- **状态栏内容色控制**：接收 setStatusBarColor 事件后设置状态栏文字颜色，并在内嵌退出时恢复

## 组件参数

- `appId`：元服务 App ID
- `options`：启动选项配置
- `content`：自定义内容构建器

## 回调事件

- `onError`：启动错误回调，汇入四条错误源——① query 鉴权不通过（code 16000012、name `atomic_service_open_fail`）；② openAtomicService Promise reject（name `open_atomic_service_fail`）；③ openAtomicService 同步抛出（name `open_atomic_service_sync_fail`）；④ 内嵌 UIExtensionComponent.onError 透传
- `onTerminated`：元服务终止回调（转发自 UIExtensionComponent）
- `onReceive`：接收事件回调，白名单过滤：仅转发键名含 `ohos.atomicService.window` 的项，剔除状态栏颜色内部键（`...function` 值为 setStatusBarColor、`...param.color.numeric`），全被剔除时不回调；半屏无 requestComponentTerminate 处理（与全屏差异）。数据来自外部元服务原样透传（WantParams 通道，值为 number/boolean/object 等任意基本类型组合），组件只做键名白名单过滤、不校验 value 内容，宿主须自行防御解析风险

## 嵌入式模式

- `EMBEDDED_HALF_MODE (2)`：半屏嵌入式模式

## 关键技术点

- 点击后经 `abilityManager.queryAtomicServiceStartupRule()` 鉴权：允许内嵌时走 `bindContentCover` 内嵌 `UIExtensionComponent` 展示；不允许内嵌或 query 抛错时降级 `context.openAtomicService(appId, options)` 拉起（query 抛错走乐观降级弹窗拉起，而非报错阻断）
- 半屏机制：启动参数 `ohos.extra.param.key.showMode = EMBEDDED_HALF_MODE(2)`、launchType='EMBED_HALF'；组件固定 WindowModeFollowStrategy.FOLLOW_HOST_WINDOW_MODE；模态 modalTransition: ModalTransition.NONE、enableSafeArea: true，外层 Column ignoreLayoutSafeArea(SYSTEM, TOP/BOTTOM)
- 状态栏内容色控制：收到 setStatusBarColor 事件后调 WindowManager.setStatusBarColor(mainWindowId, color)（参数校验 0~0xffffffff），内嵌退出时 clearStatusBarColor 恢复；napi 实现在 interfaces/*.cpp，ArkTS 源码中 WindowManager 为桩实现
- 降级拉起为 fire-and-forget + .then/.catch，busy 守卫不被 await 绑架
- 半屏特有双守卫：① isShow 已展示时再点击 = 关闭内嵌窗（点击切换开/关语义）；② checkAbilityBusy 跳过忙期间重复点击
- 公共事件订阅处理分布式账号登出
- 系统应用标识检测；宿主信息用 getBundleInfoForSelfSync 同步获取，无 API 版本分叉（与全屏差异）
