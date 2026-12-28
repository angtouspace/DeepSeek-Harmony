# DeepSeek HarmonyOS（纯血鸿蒙移植版）

一款面向 **HarmonyOS NEXT（纯血鸿蒙）** 的 DeepSeek 客户端。基于 **ArkTS + ArkUI + ArkWeb** 使用 DevEco Studio 原生构建，产出原生 `.hap` 安装包。通过鸿蒙系统 Web 内核承载 DeepSeek 网页端，并针对移动端交互、全屏安全区与原生体验做了深度定制，**不依赖卓易通或任何安卓兼容环境**。

## 主要特性

- **原生纯血鸿蒙 HAP**：Stage 模型开发，包名 `com.deepseek.harmony`，支持签名侧载安装，图标与应用名称与官方保持一致。
- **移动端 UA 与后台识别**：通过定制 UA 与文档启动前注入（`javaScriptOnDocumentStart`）使网页稳定进入手机端布局；同时 DeepSeek「登录设备管理」后台将本机识别为 **HarmonyOS 6.0**（而非 Android）。
- **全屏与安全区适配**：隐藏原生上下白条，状态栏透明悬浮；侧边栏背景铺满至屏幕顶部不露白边，DeepSeek Logo 与菜单按钮自动避让状态栏。
- **首页 UI 对齐官方移动端**：
  - 大鲸鱼 Logo 与问候语竖排居中展示；
  - 输入卡片整体下移贴近底部，左右窄边距（卡片占屏宽约 93%）；
  - 「深度思考」「智能搜索」恢复为图标 + 文字的胶囊按钮（保留原生开关事件与逻辑）。
- **系统原生选择器**：图片与文件上传直接调用鸿蒙系统自带的原生选择界面，无自定义弹窗、无重复「取消」按钮。
- **简洁首页**：彻底隐藏顶部「下载应用」按钮，其余界面布局与原版保持一致。
- **柔和过渡动画**：调整网页全局过渡时长与缓动曲线，抽屉与弹层动画更自然。

## 已知限制

- **建议浅色主题使用**：网页深色主题下网页内部样式已适配，但原生状态栏系统图标颜色暂未自动反白（在深色背景上看不清）。
- **语音输入**：网页端不提供原生 App 的「按住说话」语音输入能力。
- **Web 性能**：基于 Web 渲染，已通过预热 Web 内核（`initializeWebEngine`）、异步渲染（`RenderMode.ASYNC_RENDER`）、去除高频进度刷新与 Release 混淆优化，但流畅度仍受官方网页端限制。

## 目录说明

```text
AppScope/                 应用全局配置、图标与名称资源
entry/                    主模块源码（EntryAbility 与 Index 页面）
release/                  预编译好的签名 HAP 安装包与更新说明（详见 `release/更新说明.md`）
build-profile.json5       工程配置（已移除签名材料，可一键自动签名）
```

## 如何自己签名并安装到手机

> **重要**：仓库 `release/` 中附带的 HAP 使用的是开发者本人的**调试签名（Debug Profile）**，Profile 中绑定了开发者测试机的 UDID，**直接安装到其他手机上会报签名校验失败（9568320）**。请按下面方法自行签名后安装。

### 方式一：DevEco Studio 自动签名（最简单）

1. 安装 **DevEco Studio 5.0 及以上版本**（支持 HarmonyOS NEXT API 12+）。
2. 用 DevEco Studio 打开本仓库根目录，等待 Sync 完成。
3. 手机开启开发者模式与 USB / 无线调试，并连接电脑（或在华为开发者后台把设备 UDID 加入你的调试设备）。
4. 点击菜单 **File → Project Structure → Project → Signing Configs**，勾选 **Automatically generate signature**，登录你自己的华为开发者账号，点击 **OK** 自动生成调试证书并写回 `build-profile.json5`。
5. 点击右上角 **Run ▶** 直接运行到手机，或用菜单 **Build → Build App(s)/Hap(s) → Build Hap(s)** 生成签名包。

### 方式二：命令行编译

签名配置写好后，可执行：

```bash
hvigorw assembleHap --mode module -p product=default -p buildMode=release
```

产物路径：`entry/build/default/outputs/default/entry-default-signed.hap`。

安装到设备（已开启 hdc 无线/USB 调试）：

```bash
hdc install -r entry-default-signed.hap
```

## 实现原理简述

- **ArkWeb 容器**：单页面 `Web` 组件承载 `https://chat.deepseek.com`，开启 DOM Storage、数据库与文件访问权限，未重写 `onShowFileSelector`，直接使用 ArkWeb 默认的系统原生文件选择器。
- **移动端判定**：DeepSeek 网页在脚本初始化时通过 UA 解析判断 `platform.type` 是否为 `mobile`/`tablet`。本工程使用包含 `OpenHarmony 6.0` 与 `Mobile`/`HUAWEI` 的 UA，同时满足前端 `mobile` 判定与后端 `HarmonyOS` 系统标签解析。
- **样式微调**：通过 `javaScriptOnDocumentStart` 在网页任何脚本执行前注入 UA 覆写逻辑和 `<style>` 规则（借助 `MutationObserver` 保证 `<style>` 常驻），覆盖侧边栏容器定位、安全区内边距与首页输入区布局，无需修改或重打包网页 JS（规避了 SRI 校验问题）。
- **侧滑返回**：拦截 `onBackPress`，在 Web 历史可后退时执行 `backward()`。

## 免责声明

本项目为个人学习与社区技术分享作品，非 DeepSeek 官方出品。DeepSeek 的名称、鲸鱼图标及相关商标归深度求索（DeepSeek）所有，网页服务与数据归原权利人所有。请遵守官方服务条款使用。
