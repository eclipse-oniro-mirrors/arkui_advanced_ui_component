# advanced_ui_component

## 介绍
advanced_ui 是基于使用场景设计，为应用提供高效的UI组合，接口封闭、风格一致，开箱即用的组件接口；使用ArkTS语言开发，依赖系统的public API

## 软件架构
**图 1**  advanced_ui和ArkUI架构关系

![](figures/advanced_ui.png "advanced_ui和ArkUI架构关系")

**图 2**  advanced_ui架构设计

![](figures/advanced_ui_sub.png "advanced_ui架构设计")

## 目录
目录结构如下图所示：

```
arkui_advanced_ui_component
├── atomicservicetabs                   # 标签页组件
│   ├── source                          # 组件实现（.ets）
│   ├── interfaces                      # 接口（.js/.cpp/BUILD.gn）
│   └── atomicservicetabs.md            # 组件使用说明
├── atomicservicenavigation             # 导航框架组件
│   ├── source                          # 组件实现（.ets）
│   ├── interfaces                      # 接口（.js/.cpp/BUILD.gn）
│   └── atomicservicenavigation.md      # 组件使用说明
├── atomicservicesearch                 # 搜索框组件
│   ├── source                          # 组件实现（.ets）
│   ├── interfaces                      # 接口（.js/.cpp/BUILD.gn）
│   └── atomicservicesearch.md          # 组件使用说明
├── atomicserviceweb                    # 原子化服务Web容器组件
│   ├── source                          # 组件实现（.ets）
│   ├── interfaces                      # 接口（.js/.cpp/BUILD.gn）
│   └── atomicserviceweb.md             # 组件使用说明
├── customappbar                        # 原子化服务菜单栏组件
│   ├── source                          # 组件实现（.ets）
│   ├── interfaces                      # 接口（.js/.cpp/BUILD.gn）
│   ├── atomicservicemenubar            # 菜单栏子组件
│   └── customappbar.md                 # 组件使用说明
├── fullscreenlaunchcomponent           # 全屏拉起组件
│   ├── source                          # 组件实现（.ets）
│   ├── interfaces                      # 接口（.js/.cpp/BUILD.gn）
│   └── fullscreenlaunchcomponent.md    # 组件使用说明
├── halfscreenlaunchcomponent           # 半屏拉起组件
│   ├── source                          # 组件实现（.ets）
│   ├── interfaces                      # 接口（.js/.cpp/BUILD.gn）
│   └── halfscreenlaunchcomponent.md    # 组件使用说明
├── innerfullscreenlaunchcomponent      # 内全屏拉起组件
│   ├── source                          # 组件实现（.ets）
│   ├── interfaces                      # 接口（.js/.cpp/BUILD.gn）
│   └── innerfullscreenlaunchcomponent.md # 组件使用说明
├── interstitialdialogaction            # 插屏对话框组件
│   ├── source                          # 组件实现（.ets）
│   ├── interfaces                      # 接口（.js/.cpp/BUILD.gn）
│   └── interstitialdialogaction.md     # 组件使用说明
├── advanced_ui_component_static        # 高阶组件静态集成
├── figures                             # 文档图片
└── patches                             # 补丁文件

```

## 组件清单

| 组件 | 用途 |
| ---- | ---- |
| AtomicServiceTabs | 标签页 |
| AtomicServiceNavigation | 导航框架 |
| AtomicServiceSearch | 搜索框 |
| AtomicServiceWeb | 原子化服务 Web 容器 |
| CustomAppBar | 原子化服务菜单栏 |
| FullScreenLaunchComponent | 全屏启动（第三方应用和原子化服务可用） |
| HalfScreenLaunchComponent | 半屏拉起 |
| InnerFullScreenLaunchComponent | 应用内全屏启动（系统接口，仅系统应用可用） |
| InterstitialDialogAction | 插屏对话框 |
| advanced_ui_component_static | 静态库集成 |

## 使用场景<a name="section171384529150"></a>

advanced_ui框架提供了丰富的、ui设计统一的、高效的UI组合组件、样式定义，组件之间相互独立，随取随用，也可以在需求相同的地方重复使用。开发者可以高效的使用，节省大量的工作量。

## 使用说明
> 各组件使用说明见组件目录内同名 .md 文件（如 customappbar/customappbar.md）；静态库集成见 advanced_ui_component_static/advanced_ui_component_static.md。

## 演进方向
三个拉起组件（FullScreenLaunchComponent、HalfScreenLaunchComponent、InnerFullScreenLaunchComponent）是本仓的主要演进方向。
