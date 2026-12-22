# AtomicServiceSearch 代码背景介绍

## 项目概述

AtomicServiceSearch 是 HarmonyOS 原子化服务的搜索组件，提供统一的搜索交互体验。

## 目录结构

```
atomicservicesearch/
├── source/
│   └── atomicservicesearch.ets    # 搜索组件实现
├── interfaces/
│   ├── BUILD.gn
│   ├── atomicservicesearch.cpp          # native 侧代码实现
│   ├── atomicservicesearch.versionscript
│   └── atomicservicesearch.js    # 搜索组件经过编译后的js侧的代码实现
```

## 核心功能

- **搜索框组件**：提供统一的搜索输入框样式
- **下拉选择器**：系统 Select 单选组件的参数透传与默认样式
- **操作项菜单**：支持搜索操作项的展示和交互
- **文本选择**：支持文本选择和粘贴功能

## 接口定义

- `InputFilterParams`：输入过滤参数配置
- `SearchButtonParams`：搜索按钮参数配置
- `MenuAlignParams`：菜单对齐参数配置
- `SelectParams`：下拉选择参数配置
- `SearchParams`：搜索核心参数（30+ 字段）
- `OperationParams`：操作项参数配置

## 组件属性

- `value`：搜索输入值
- `placeholder`：占位提示文本
- `select`：下拉选择配置
- `search`：搜索构建器
- `operation`：操作项构建器
- `controller`：控制器

## 样式配置

- 搜索框高度：40vp
- 选择器高度：36vp
- 边框圆角：20vp
- 图标大小：24vp
- 搜索 icon：16vp（ICON_SIZE）
- 分隔线高度：20（ATOMIC_DIVIDER_HEIGHT）
