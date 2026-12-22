# InnerFullScreenLaunchComponent 代码背景介绍

## 项目概述

InnerFullScreenLaunchComponent 是 HarmonyOS 元服务的内部全屏启动组件，支持在应用内部以全屏模式拉起元服务。嵌入分支为 `bindContentCover(ModalTransition.NONE, enableSafeArea: true)` 全屏模态覆盖，窗口模式跟随 `FOLLOW_HOST_WINDOW_MODE`。

## 目录结构

```
innerfullscreenlaunchcomponent/
├── source/
│   └── innerfullscreenlaunchcomponent.ets    # Inner全屏嵌入式启动组件实现
└── interfaces/
    ├── innerfullscreenlaunchcomponent.cpp    # NAPI 注册
    ├── innerfullscreenlaunchcomponent.js     # Inner全屏嵌入式启动组件经过编译后的js侧的代码实现
    └── BUILD.gn
```

## 核心功能

- **内部全屏启动**：在宿主应用内部以全屏模式拉起元服务
- **控制器模式**：通过 LaunchController 控制启动行为
- **生命周期管理**：提供 onTerminated 回调处理终止事件
- **事件通信**：支持 onReceive 接收元服务回传事件

## 组件参数

- `appId?: string`：元服务 App ID，默认 `''`
- `options?: AtomicServiceOptions`：启动选项配置
- `content?: Callback<void>`：自定义内容构建器（@BuilderParam，缺省 doNothingBuilder）
- `controller?: LaunchController`：启动控制器
- `onReceive?: Callback<Record<string, Object>>`：接收元服务回传事件
- `onError?: ErrorCallback`：错误回调
- `onTerminated?: Callback<TerminationInfo>`：终止事件回调

## LaunchController

- `launchAtomicService: (appId: string, options?: AtomicServiceOptions) => void`：启动元服务的箭头函数属性
- 控制器实例由外部创建并传入组件；组件 `aboutToAppear` 时将自身实现绑定到该属性上

## 关键技术点

- **启动链路**：先通过 `abilityManager.queryAtomicServiceStartupRule` 鉴权；允许嵌入时经 `bindContentCover` 全屏覆盖 UIExtensionComponent 承载元服务；不允许时经 `context.openAtomicService` 弹出式拉起
- **onReceive 白名单过滤**：仅透出 key 含 `ohos.atomicService.window.` 前缀的键，剔除内部键（如 `...function=setStatusBarColor`、`...param.color.numeric`，供状态栏颜色联动内部消费）
- **状态栏内容色联动**：元服务下发 `setStatusBarColor` 时调用 NAPI 更新宿主状态栏；`onWillDisappear` 时复位
- **公共事件订阅**：订阅 `COMMON_EVENT_DISTRIBUTED_ACCOUNT_LOGOUT`，账号登出时自动置 `isShow=false` 收起嵌入窗口；`aboutToDisappear` 时反订阅
- **API 版本检测和能力适配**、**系统应用标识检测**

## 启动参数注入

`resetOptions` 强制注入启动参数：

- `showMode=1`（EMBEDDED_FULL）
- `launchType='EMBED_INNER_FULL'`
- `isFollowHostWindowMode`（apiVersion>=20 时生效）
- `hostType`、`hostAppId`、`isSystemApp` 等宿主信息

## 降级与错误行为

- `isOpenAllowed=false` → 回调 `onError(16000012)`
- `isEmbeddedAllowed=false` → 调用 `popUp()`（`openAtomicService`）弹出式拉起；`query` 抛错同样走 `popUp()`
- `openAtomicService` 失败或同步抛错时回调 `onError`
- 双重忙守卫：`checkAbilityBusy` + `isShow` 防止重入
