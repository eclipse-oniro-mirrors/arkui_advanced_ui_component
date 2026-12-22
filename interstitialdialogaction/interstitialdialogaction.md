# InterstitialDialogAction 代码背景介绍

## 项目概述

InterstitialDialogAction 是 HarmonyOS 原子化服务的插页式对话框组件，提供临时性、任务型的弹窗交互体验。

## 目录结构

```
interstitialdialogaction/
├── source/
│   └── interstitialdialogaction.ets    # 弹框组件实现
└── interfaces/
    ├── interstitialdialogaction.cpp    # NAPI 注册
    ├── interstitialdialogaction.js     # 弹框组件经过编译后的js侧的代码实现
    └── BUILD.gn
```

## 核心功能

- **插页式对话框**：提供临时任务型弹窗
- **图标样式定制**：支持深色/浅色图标模式
- **标题与副标题**：支持主标题和副标题展示
- **前景图片**：支持展示图片内容
- **关闭按钮**：提供关闭交互

## 样式配置

- 对话框圆角：使用系统默认中圆角
- 对话框内边距：16vp
- 对话框最大宽度：480vp
- 阴影半径：16vp
- 关闭按钮图标大小：16vp
- 关闭按钮热区大小：32vp

## 组件类型

- `IconStyle`：图标样式枚举（DARK/LIGHT），仅影响关闭图标颜色映射（DARK → `sys.color.ohos_id_color_tertiary`，LIGHT → `sys.color.ohos_id_color_primary_contrary`）；图标为系统资源 `sys.symbol.xmark_circle_fill`
- `TitlePosition`：标题位置枚举（TOP=0 / BOTTOM=1），控制标题位于内容上/下方，经 ColumnReverse 实现
- `BottomOffset`：底部偏移枚举（OFFSET_FOR_BAR=0 / OFFSET_FOR_NONE=1），决定对话框底部偏移量

## 接口

- `DialogOptions`：
  - `uiContext`：必填，UI 上下文
  - 可选项：`title`/`subtitle`（ResourceStr）、`titleColor`/`subtitleColor`（ResourceStr|Color）、`backgroundImage`/`foregroundImage`、`iconStyle`、`titlePosition`、`bottomOffsetType`、`onDialogClick`、`onDialogClose`

## API 用法

```ts
const dialogAction = new InterstitialDialogAction({ uiContext, /* DialogOptions */ });
dialogAction.openDialog();
dialogAction.closeDialog();
```

- 基于 `ComponentContent` + `getPromptAction().openCustomDialog` 实现
- `isModal: false`（非模态）、`autoCancel: false`（点击遮罩不关闭）、`DialogAlignment.Bottom` 底部对齐

## 点击路径与回调语义

- 点击对话框本体 → 先触发 `onDialogClick`，再默认关闭
- `backgroundImage` 模式下点击背景图 → 触发 `onDialogClose` 并关闭
- 点击关闭按钮 → 触发 `onDialogClose` 并关闭

## 关键技术点

- 使用 `ComponentContent` 实现节点内容
- **动画内置固定，不可配置**（DialogOptions 无动画参数）：出现 = OPACITY 150ms（Sharp）+ scale 0.85→1 interpolatingSpring(0,1,228,24)；消失 = OPACITY 250ms（Sharp）+ scale Friction 250ms
- **底部偏移无自动避让**，由调用方经 `bottomOffsetType` 二选一：`OFFSET_FOR_BAR` → -88vp；其余/缺省 → -44vp（未传按 `OFFSET_FOR_NONE` 处理）

## 深浅色与背景渲染

- 缺省底色固定 `#EBEEF5`，不走系统深浅色资源
- 传入 `backgroundImage` 时容器全透明，`Image` 以 offset(-100%, 0) 垫底（zIndex 0）
