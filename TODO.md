# Hyprland 配置优化清单

整理日期 2026-12-21 · 配置目录 `~/.config/hypr/` · 状态：待评估

本文根据现有 Lua 配置的静态检查整理。所有快捷键均为候选方案，尚未启用。每项完成并通过对应场景的测试后，再勾选复选框。文件路径均相对于配置目录。

## 1. 推荐实施顺序

| 顺序 | 优化目标 | 难度 | 详见 |
|---|---|---|---|
| 1 | 统一当前显示器上的工作区操作 | 中 | §2 |
| 2 | 插件缺失时提供提示和备用操作 | 低 | §3 |
| 3 | 配置检查、重载与错误历史 | 中 | §3 |
| 4 | 多窗口最小化与恢复 | 中 | §4 |
| 5 | 游戏模式与退出恢复 | 中 | §6 |
| 6 | 显示器模式切换菜单 | 中 | §5 |
| 7 | 快速切换最近两个窗口 | 低 | §4 |
| 8 | FreeRDP 动态适配可用区域 | 中 | §5 |
| 9 | 消除布局和主题的重复覆盖 | 低 | §8 |
| 10 | 拆分快捷键配置 | 中 | §8 |

## 2. 多屏工作区

涉及 `conf/keybindings.lua`、`conf/rules/workspace.lua`、`conf/plugins/hyprexpo.lua`。

目前上下切换、滚轮和鼠标侧键按当前显示器寻找相邻工作区，左右移动窗口仍使用全局相对编号，数字键则直接使用全局 ID。

- [ ] **高优先级** 让 `Super + ←/→` 与 `Super + ↑/↓` 共用相邻工作区计算。到达边界后停止，既不循环也不跨屏。
- [ ] **高优先级** 将 `Super + 1～9` 映射到当前屏幕按 ID 排序后的第 N 个工作区。目标不存在时不创建新工作区。
- [ ] 保留 `Super + Tab` 按当前显示器切换最近两个工作区的行为。显式跨屏操作继续使用 Page Up / Page Down 组合键。
- [ ] 增加移动到指定工作区、移动但不跟随两种操作，详见 §9。
- [ ] 优化临时工作区 ID 分配。当前单屏新建的工作区 5 可能与随后接入的第二块屏幕的默认编号重叠。
- [ ] 保持每屏至少 4 个普通工作区。删除当前工作区时优先将窗口移到前一个，没有前一个时移到后一个。保留会话内新增的工作区，重新登录后恢复默认数量。

**相对编号示例**（沿用现有连续编号时）

| 快捷键 | 内屏拥有 1～4 时 | 外屏拥有 5～8 时 |
|---|---|---|
| Super + 1 | 1 | 5 |
| Super + 2 | 2 | 6 |
| Super + 3 | 3 | 7 |
| Super + 4 | 4 | 8 |

可选方案是按稳定输出名称预留 ID 段，例如内屏 1～99、外屏 101～199。采用前先验证 hyprexpo 与 Noctalia 对稀疏编号的显示，避免总览出现大量空格。

**验收**：单屏新增工作区 → 接入外屏 → 两屏分别切换和移动窗口 → 删除中间工作区 → 拔出外屏 → 重载配置。检查焦点、窗口归属、总览数量和编号是否一致。

## 3. 插件容错与排障

涉及 `conf/plugins.lua`、`conf/plugins/`、`conf/autostart.lua`、`conf/keybindings.lua`。

- [ ] **高优先级** 为 hyprexpo、hymission 的快捷键和鼠标入口增加插件及方法检查。插件缺失时通过 Noctalia 提示，并保留其他快捷键。
- [ ] hymission 不可用时，评估回退到 Noctalia 窗口切换器。hyprexpo 不可用时提示检查插件状态。
- [ ] 检查冷启动时 `hyprpm reload` 与插件配置的执行顺序，确保首次登录即应用配色和布局。
- [ ] 将语法检查、Hyprland 配置验证、重载、错误检查和结果通知串联。验证失败时显示文件名和行号。
- [ ] 保存启动和重载产生的错误、警告及弃用提示，按会话或日期归档并限制日志大小。
- [ ] 核实 scrolloverview、hyprcapture 是否仍通过其他入口使用。确认闲置后再考虑停用。

可用于人工排查的命令，需在对应的 Hyprland 会话中执行。

```bash
cd ~/.config/hypr
luac -p hyprland.lua
find conf -name '*.lua' -exec luac -p {} \\;
Hyprland --verify-config -c "$HOME/.config/hypr/hyprland.lua"
hyprctl configerrors
hyprctl plugin list
hyprpm list
```

**验收**：正常启动和插件缺失两种情况下分别测试键盘、侧键及触控板。确认能区分插件已安装、已加载和可调用三种状态。当前启用了自动重载，若要在生效前拦截错误，应先在副本上验证再写入正式配置。

## 4. 窗口管理与特殊工作区

涉及 `conf/keybindings.lua`、`conf/rules/window.lua`、`conf/rules/workspace.lua`、`conf/appearance/animation.lua`。

- [ ] 增加最近两个窗口之间的切换，保留现有 `Alt + Tab` 循环切换和 `Super + Tab` 工作区切换。
- [ ] 改进 `Super + M`。当前检测到 `special:minimized` 存在便进入恢复分支，难以连续最小化多个窗口。建议分离最小化与恢复操作。
- [ ] 按后进先出顺序恢复窗口，记住原显示器、工作区、浮动状态和尺寸。原显示器断开时恢复到当前屏幕。可选用 Noctalia 列出待恢复窗口。
- [ ] 增加浮动窗口居中、左右半屏、上下半屏、四角、居中占屏 70% 和恢复原位置与尺寸。
- [ ] 窗口关闭后清理 `initialWindowSizes` 中对应的记录。验证浮动窗口多次缩放后仍可用 `Super + 0` 恢复。
- [ ] 增加可选的短时状态提示，覆盖布局切换、工作区增删、边界、置顶、浮动及 Waydroid 禁止最大化等场景。

### 可选的专用特殊工作区

| 工作区 | 应用 | 快捷键 | 状态 |
|---|---|---|---|
| `special:magic` | Kitty | Super + S | 已有，保留 |
| `special:files` | Luciole | Super + Ctrl + Y | 优先考虑 |
| `special:monitor` | btop | Super + Ctrl + B | 优先考虑 |
| `special:notes` | Obsidian | Super + Ctrl + N | 可选 |
| `special:chat` | ChatGPT | Super + Ctrl + I | 可选 |
| `special:rdp` | FreeRDP | Super + Ctrl + R | 可选 |

- [ ] 专用工作区按需启动应用，重复切换复用已有窗口，保持向下滑入、向上收回的动画。确认向已有工作区移动窗口不会额外启动终端。

**验收**：连续最小化三个窗口，再逐个恢复。切换特殊工作区数次，检查应用实例数、窗口位置和当前焦点。

## 5. 显示器、合盖与可用区域

涉及 `conf/monitors.lua`、`conf/autostart.lua`、`conf/rules/window.lua` 及 Noctalia Bar 设置。

- [ ] 提供显示器菜单，支持扩展、仅内屏、仅外屏、镜像、演示和恢复默认配置。切换失败时保留可用输出。
- [ ] 合盖策略与 systemd-logind 协调。连接外屏时可关闭内屏，未连接外屏时锁屏并挂起，开盖时恢复内屏。另行测试合盖后拔掉外屏。
- [ ] 将桌面 Kitty 的固定上边距 `40` 改为按所在屏幕实际预留区域计算。
- [ ] 将 FreeRDP 主窗口的 `monitor_w - 4`、`monitor_h - 38` 和位置 `{2, 36}` 改为按可用区域计算。凭据窗口仍单独居中。

**验收**：内屏 1.25 倍、外屏 1 倍分别测试。变更 Bar 高度、隐藏 Bar、跨屏移动、使用 Flameshot 完成或取消截图，检查是否出现遮挡、留白或远程分辨率意外变化。

## 6. 游戏、显卡与缩放

涉及 `conf/environment.lua`、`conf/misc.lua`、`conf/appearance/effect.lua`、`hyprland.lua`。

- [ ] 增加可逆的游戏模式。进入时记录原设置，退出或游戏异常关闭时恢复。按需关闭模糊、阴影、动画和圆角，启用勿扰，抑制空闲动作。评估暂停桌面终端刷新。
- [ ] VRR 按显示器支持情况单独测试。比较相同游戏场景的帧时间和功耗，再决定是否保留。
- [ ] 检查全局 `GBM_BACKEND`、`LIBVA_DRIVER_NAME`、`__GLX_VENDOR_LIBRARY_NAME` 的影响。先确认内外屏连接的 GPU，再评估日常应用使用核显、游戏按需使用独显及视频解码单独配置。
- [ ] 暂时保留 `force_zero_scaling = true`，逐个检查 Electron、ChatGPT、Telegram、JetBrains、VLC 及游戏启动器能否使用原生 Wayland。

列出当前 XWayland 窗口：

```bash
hyprctl clients -j | jq -r '
  .[] | select(.xwayland == true) |
  [.class, .title] | @tsv
'
```

**验收**：测试全屏游戏中的总览快捷键、鼠标移动和退出后焦点恢复。显卡相关调整一次只测一项，并验证冷启动和双屏输出。

## 7. 触控板、鼠标和外接键盘

涉及 `conf/gestures.lua`、`conf/input.lua`、`conf/keybindings.lua`。

- [ ] 当前三指和双指缩放均为 `pinchout`。考虑统一成四指捏合放大、四指展开缩小，保留单键重置缩放。
- [ ] 保留双指滚动、三指拖选文本、四指左右切换工作区、四指上滑 hyprexpo、四指下滑 hymission。检查四指缩放与滑动是否互相误触。
- [ ] 根据触控板实际支持的手指数简化目前 4～9 指的重复注册。
- [ ] 保留 Piper 侧键映射，测试 §9 中的候选鼠标操作。
- [ ] 核实 NuPhy PrtSc 实际发送的按键。若发送的是 `Super + Shift + S`，先调整键盘映射，保留移动窗口到特殊工作区的快捷键。

**验收**：分别使用实体键盘、外接键盘、鼠标和触控板测试，确认截图不会移动窗口，文本输入框不会收到意外字符。

## 8. 配置覆盖与维护

涉及 `hyprland.lua`、`noctalia.lua`、`conf/layouts.lua`、`conf/appearance/`、`conf/keybindings.lua`。

| 检查项 | 当前观察 | 建议 |
|---|---|---|
| smart_split | layouts.lua 设置 true，入口文件随后设置 false | 明确最终偏好，只保留一处 |
| 活动窗口边框 | effect.lua 设置 Mauve/Lavender 渐变，Noctalia 随后设置纯色 | 明确由哪一方管理，避免修改自动生成文件 |
| 字体与默认布局 | 模块与入口文件重复声明 | 分别归入 fonts.lua 和 layouts.lua |
| 应用备用命令 | `exec kitty -e nvim || code` 等在 exec 成功后无法处理内部程序失败 | 启动前检查目标程序和备用命令 |
| 资源监视器 | 静态检查时未找到 `resource` 命令 | 选择实际安装的备用程序或提示缺失 |
| 快捷键描述 | 方向描述拼接时缺少空格 | 统一英文描述并检查 Noctalia Cheatsheet |

- [ ] 消除重复覆盖，检查 Noctalia 重新生成主题后边框和配色是否符合预期。
- [ ] 新建可选的 `conf/applications.lua`，集中维护 Kitty、Zen、Luciole、Neovim、VS Code、Flameshot、btop 和 Noctalia 启动命令。
- [ ] 拆分约 683 行的快捷键文件，保留统一入口。按需要采用以下目录结构。

```text
conf/
├── applications.lua
├── keybindings.lua
└── keybindings/
    ├── variables.lua
    ├── functions.lua
    ├── general.lua
    ├── applications.lua
    ├── windows.lua
    ├── workspaces.lua
    ├── monitors.lua
    ├── multimedia.lua
    ├── mouse.lua
    └── plugins.lua
```

**验收**：拆分前后对比绑定数量、快捷键、描述和 Noctalia Cheatsheet，确认没有丢失或重复注册。模拟主程序缺失并检查备用路径。

## 9. 候选快捷键速查

启用前检查 Hyprland、Noctalia、应用和键盘固件的按键冲突。特殊工作区的候选键见 §4。

| 候选快捷键 | 功能 |
|---|---|
| Super + Space | 切换最近两个窗口 |
| Super + Shift + 1～9 | 移动窗口到当前屏幕指定工作区 |
| Super + Ctrl + ←/→ | 移动窗口到相邻工作区且不跟随 |
| Super + R | 检查并重载配置 |
| Super + Shift + R | 重新加载插件 |
| Super + X | 居中当前浮动窗口 |
| Super + Shift + F | 切换为浮动并居中 |
| Super + Shift + T | 在当前目录打开 Kitty |
| Super + Ctrl + M | 恢复最近最小化的窗口 |
| Super + Shift + P | 打开显示器模式菜单 |
| Super + Ctrl + L | 关闭显示器输出（DPMS），需先验证唤醒方式 |
| Super + Ctrl + G | 切换游戏模式 |
| Super + Shift + B | 显示或隐藏 Noctalia Bar |
| Super + Ctrl + Z | 重置桌面缩放 |
| Print | 调用 Flameshot |
| Super + 鼠标中键 | 关闭当前窗口 |
| Super + Shift + 滚轮 | 调整窗口尺寸 |
| Super + Ctrl + 滚轮 | 调整桌面缩放 |
| Super + Alt + 滚轮 | 调整当前窗口透明度 |
