# M575 Toggle 3.3.0

[English guide](docs/Guide.md) · [Quick start / 双语图解](output/pdf/M575-Toggle-Quick-Start.pdf) · [中文使用说明](使用说明.md)

## 3.3.0 · English

- In **Button setup**, select the front button, rear button or wheel click and choose **Bind in Options+**. The app opens the M575 button page, sets **Open File** and checks the saved path. This replaces the selected global action. Any other speed buttons remain assigned. An app-specific profile can still override the global setting.
- Allow Accessibility for M575 Toggle if you want automatic setup. Leave Options+ in front until it finishes. If setup stops, Options+ may already show **Open File** with no file selected. Finish that assignment via **Manual setup** or restore the previous action in Options+. Switching itself requires no Accessibility permission.
- Closing the window keeps M575 Toggle ready in the background. Reopen it and press **⌘Q** to quit completely. The first press after a full quit starts the app again and can take longer.

## 3.3.0 · 简体中文

- 打开「按键设置」，选前键、后键或滚轮中键，再点「自动绑定」。软件会打开 Options+ 的 M575 按钮页，设置「打开文件」并核对保存的路径。只替换所选按键的全局动作。其他已绑定的切速键会保留，单独为某个应用设置的动作仍可能覆盖全局配置。
- 自动绑定需要为 M575 Toggle 开启「辅助功能」。请等设置完成后再切换窗口。若中途停止，所选键可能已经变成「打开文件」，但仍显示「未选择文件」。这时请通过「手动设置」补全路径，或在 Options+ 中恢复原动作。日常切速无需这项权限。
- 关窗后软件在后台待命。重新打开设置并按 **⌘Q** 可完全退出。完全退出后的第一次按键会重新启动程序，可能较慢。

## 3.2.2 · English

- **Button setup → Copy full path** copies the absolute path to the action file on this Mac. This fixes a case where Options+ kept a literal `~/` and the button appeared assigned but did nothing.
- The diagram flags invalid paths to the action file in the global Options+ profile. M575 Toggle leaves your assignments untouched.
- **Upgrading from 3.2.1?** For each affected button, choose **Open File → Edit** in Options+. Click the black field above **Browse File**, press **⌘A** then **⌘V** to replace the old path with the new copy and click **OK** at the bottom. Press twice to verify. See the [illustrated guide](https://github.com/AriAlex2033/M575-Toggle/blob/v3.2.2/output/pdf/M575-Toggle-Quick-Start.pdf).

## 3.2.2 · 简体中文

- 「按键设置 → 复制完整路径」改为复制这台 Mac 上动作文件的绝对路径，修复 Options+ 原样保存 `~/` 后看似已绑定、按键却没有反应的问题。
- 应用会提示 Options+ 全局配置中的无效动作文件路径，不会自动修改已有绑定。
- **从 3.2.1 升级时**，请重新复制完整路径。在 Options+ 中点失效按键的「打开文件 → 编辑」，点击「浏览文件」上方的黑色输入框，按 **⌘A** 全选、**⌘V** 替换，再点底部「确定」。按两次实体键确认能切回原档。详见[双语图解](https://github.com/AriAlex2033/M575-Toggle/blob/v3.2.2/output/pdf/M575-Toggle-Quick-Start.pdf)。

## 3.2.1 · English

- **Button setup** now uses `~/` for your home folder in both the displayed and copied action file path. Other locations, including `/Applications`, use the actual path on this Mac.
- Use **Copy path** on the Mac where you installed the app, then press **⇧⌘G** in the Options+ file picker and paste. **Show in Finder** lets you select the file visually.
- Install the app in a permanent location. Upgrading at the same path keeps existing button assignments.

## 3.2.1 · 简体中文

- “按键设置”中显示和复制的动作文件路径均用 `~/` 代表当前用户的主目录。安装在 `/Applications` 等其他位置时，应用自动使用本机实际路径。
- 在自己的 Mac 上点击“复制路径”，再到 Options+ 文件选择窗口按 **⇧⌘G** 粘贴。也可以点击“在访达中显示”选取动作文件。
- 首次安装时请将应用放到固定位置。原路径升级无需重新绑定按键。

## 3.2 · English

- The diagram follows the global Logi Options+ assignments for the front button, rear button and wheel click. Multiple buttons can share one action. In Button setup, copy the installed action file path or choose a manual diagram for an app-specific profile.
- Both sliders use a linear scale with 39 positions from 100 to 2000 DPI. The midpoint is 1050 DPI. Arrow keys move one 50 DPI step.
- The app follows the system language by default. The globe menu offers Simplified Chinese, Traditional Chinese, English, Japanese, Korean, French, German and Spanish.
- Existing speed settings are preserved. Keep the app at the same path to keep your bindings. If macOS asks for Input Monitoring again, check the permission for M575 Toggle.

**Compatibility** · macOS 13 or later, one Bluetooth ERGO M575 for Business (046D:B02F), Logi Options+ for button assignments. The diagram does not edit your assignments.

## 3.2 · 简体中文

- 示意图按 Logi Options+ 全局配置高亮前键、后键或滚轮中键，支持多个按键同时绑定。可在“按键设置”中复制动作文件路径。使用应用专属配置时，也能手动指定示意图显示的按键。
- 两个滑条都改为线性刻度。从 100 到 2000 DPI 共有 39 个位置，正中间是 1050 DPI。方向键每次调整 50 DPI。
- 默认跟随系统语言。点右上角地球图标，可切换简体中文、繁体中文、英语、日语、韩语、法语、德语和西班牙语。
- 升级保留两档速度。保持应用安装路径不变即可沿用原有绑定。如果系统再次提示授权，请检查 M575 Toggle 的输入监控权限。

**适用范围** · macOS 13 及以上版本，通过蓝牙连接一只 ERGO M575 商用版（046D:B02F）。实体按键由 Logi Options+ 配置，切换示意图不会更改绑定。
