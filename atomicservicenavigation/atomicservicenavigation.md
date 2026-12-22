# AtomicServiceNavigation 代码背景介绍

## 项目概述

AtomicServiceNavigation 是 HarmonyOS 原子化服务的导航组件，提供统一的导航框架和交互能力。

## 目录结构

```
atomicservicenavigation/
├── source/
│   └── atomicservicenavigation.ets    # 导航组件arkts侧的代码实现
├── interfaces/
│   ├── BUILD.gn
│   ├── atomicservicenavigation.cpp    # native 侧代码实现
│   └── atomicservicenavigation.js     # 导航组件经过编译后的js侧的代码实现
```

## 核心功能

- **统一导航框架**：提供原子化服务统一的导航能力
- **标题栏定制**：支持多种样式的标题栏配置（背景渐变、透明度等）
- **侧边栏支持**：LG 断点使用 SideBarContainerType.Embed 嵌入布局；SM/MD 为 Overlay 悬浮于内容区之上并带点击遮罩
- **响应式布局**：支持 SM/MD/LG 断点适配
- **menubar 避让**：智能处理系统导航栏区域的避让

## 关键技术点

1. **背景渐变**：支持 rgb/白色/浅灰三种背景色的渐变效果
2. **透明度控制**：支持 0.15/0.15/0.4/0.6/0.8 等多种透明度级别
3. **模糊效果**：背景层使用 Canvas backdropBlur(500)；标题栏使用 BlurStyle.COMPONENT_THICK（backgroundBlurStyle）
4. **避让计算**：动态计算 menubar 区域的避让偏移量

## 接口定义

- `GradientAlpha`：渐变透明度（OPACITY_20=1 / OPACITY_60=2 / OPACITY_80=3 / OPACITY_100=4）
- `MixMode`：混合模式
- `BackgroundTheme`：背景主题
- `TitleBarType`：标题栏类型（SQUARED_ICON / ROUND_ICON / DRAWER）
- `SideBarOptions`：侧边栏配置项
- `TitleOptions`：标题栏配置项
- `GradientBackground`：渐变背景配置
- `NavDestinationBuilder`：导航目的页构建器

## 组件属性

- `navPathStack`：导航路径栈
- `title`：标题
- `titleOptions`：标题栏配置
- `hideTitleBar`：是否隐藏标题栏
- `navBarWidth`：导航栏宽度
- `mode`：导航模式
- `navBarWidthRange`：导航栏宽度范围
- `minContentWidth`：内容区最小宽度
- `sideBarOptions`：侧边栏配置
- `menus`：菜单项
- `stateChangeCallback`：状态变化回调
- `modeChangeCallback`：模式变化回调
- `navigationContent`（@BuilderParam）：导航内容构建器
- `sideBarContent`（@BuilderParam）：侧边栏内容构建器
- `navDestinationBuilder`（@BuilderParam）：导航目的页构建器
