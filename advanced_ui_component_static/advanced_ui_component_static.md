# Advanced UI Component Static 代码背景介绍

## 项目概述

本模块提供 HarmonyOS 原子化服务高阶组件的静态版本，用于支持静态集成场景的原子化服务开发。

## 目录结构

```
advanced_ui_component_static/
├── BUILD.gn                            # 顶层 group：advanced_ui_component_static
├── advanced_ui_component_static.md     # 本文档
└── fullscreenlaunchcomponent/
    ├── BUILD.gn                        # 静态库构建与安装 target
    └── @ohos.arkui.advanced.FullScreenLaunchComponent.ats  # 全屏嵌入式组件静态版
```

## 核心功能

- **FullScreenLaunchComponent**：FullScreenLaunch全屏嵌入式组件的静态版本（ArkTS 1.2标准），支持在静态集成场景下拉起原子化服务
- 与动态版本保持 API 兼容，提供一致的开发者体验（注：静态版与动态版存在同步时滞，以动态版为准）

## 构建与集成

- 顶层 group 名：`advanced_ui_component_static`（见 advanced_ui_component_static/BUILD.gn）；入口 target：`fullscreenlaunchcomponent:fullScreenLaunch`
- 构建链：`generate_static_abc("full_screen_launch_ets_abc")` 编译 ArkTS 源文件生成产物 `modules_static.abc`，经 `ohos_copy("copy_full_screen_launch_ets_abc")` 复制后，由 `ohos_prebuilt_etc("full_screen_launch_ets_abc_etc")` 安装到镜像 `/system/framework/full_screen_launch_ets_abc.abc`（`module_install_dir = "framework"`，subsystem 为 arkui，part 为 advanced_ui_component）
- 静态集成前提：ArkTS 1.2 / 系统镜像预置
