# AtomicServiceTabs 代码背景介绍

## 项目概述

AtomicServiceTabs 是 HarmonyOS 原子化服务的标签页组件，提供统一的标签切换交互体验。

## 目录结构

```
atomicservicetabs/
├── source/
│   └── atomicservicetabs.ets    # 标签页组件实现
├── interfaces/
│   ├── BUILD.gn
│   ├── atomicservicetabs.cpp    # native 侧代码实现
│   └── atomicservicetabs.js     # 标签页组件经过编译后的js侧的代码实现
```

## 核心功能

- **Tab 切换**：支持多标签页的切换功能
- **图标+文字组合**：支持图标+文字的标签展示
- **单图标/文本模式**：支持仅有图标或仅有文字的简洁展示
- **位置定制**：支持左侧/底部标签栏位置

## 组件参数

- `tabBarOptionsArray`：标签栏选项数组
- `tabBarPosition`：标签栏位置（LEFT/BOTTOM，默认 BOTTOM）
- `barBackgroundColor`：标签栏背景色（默认 Color.Transparent）
- `index`：当前选中索引（默认 0）
- `layoutMode`：布局模式（默认 LayoutMode.VERTICAL）
- `tabContents`：TabContent 构建器（@BuilderParam，最多 5 个）
- `barOverlap`：标签栏是否与内容重叠（默认 true）
- `controller`：TabsController 控制器

## 事件

- `onChange`：标签切换事件
- `onTabBarClick`：标签栏点击事件
- `onContentWillChange`：内容即将切换事件

## 样式配置

- 默认栏宽：96vp
- 默认栏高：48vp
- 文字行高：14vp
- 文字字号：自适应（minFontSize(9)~maxFontSize(sys.float.ohos_id_text_size_button3)）
- 文字字重：500
