<p align="center">
  <a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.3.0/M575-Toggle-3.3.0-macOS-universal.zip"><img src="docs/download.svg" width="470" alt="Download M575 Toggle for macOS · 下载 macOS 正式版"></a>
</p>
<p align="center">
  <a href="output/pdf/M575-Toggle-Quick-Start.pdf"><img src="output/pdf/M575-Toggle-Quick-Start.png" width="860" alt="M575 Toggle 3.3.0 · Automatic button setup in Logi Options+ · 自动绑定切速键双语图解"></a>
</p>
<p align="center">
  <a href="output/pdf/M575-Toggle-Quick-Start.pdf"><strong>Open the PDF · 查看双语图解</strong></a> &nbsp;·&nbsp; <a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.3.0/M575-Toggle-3.3.0-macOS-universal.zip">Download v3.3.0 · 下载 ZIP</a> &nbsp;·&nbsp; <a href="https://github.com/AriAlex2033/M575-Toggle/releases/tag/v3.3.0">Release notes</a> &nbsp;·&nbsp; <a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.3.0/M575-Toggle-3.3.0-macOS-universal.zip.sha256">SHA-256</a> &nbsp;·&nbsp; <a href="LICENSE">GPL-3.0-only</a><br>
  macOS 13+ &nbsp;·&nbsp; Apple silicon &amp; Intel &nbsp;·&nbsp; Signed &amp; notarized · 已签名并公证
</p>

<h1 align="center"><img src="Design/M575.png" width="42" alt="" align="absmiddle"> M575 Toggle</h1>
<p align="center">
  <a href="#english-quick-start">English quick start</a> · <a href="docs/Guide.md">Full guide</a> · <a href="#中文快速上手">中文快速上手</a> · <a href="使用说明.md">中文完整教程</a>
</p>

## Why M575 Toggle?

Does **Change pointer speed** in Logi Options+ switch to the first speed and then get stuck? M575 Toggle lets you use one button for both directions. Press once to slow down for a precise selection, then press again to cross the screen at your usual speed. The default pair is **150 and 800 DPI**.

**New in 3.3.0** · Pick the front button, rear button or wheel click in M575 Toggle. The app sets it up in Options+ and checks the saved assignment. No path to copy. Close the window and the app stays ready for faster switching.

**Before downloading** · macOS 13 or later, [Logi Options+](https://www.logitech.com/en-us/software/logi-options-plus) and one **ERGO M575 for Business** connected over **Bluetooth** (`046D:B02F`). The standard M575, M575S and USB receivers are currently unsupported.

## English quick start

1. **Install.** [Download the ZIP](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.3.0/M575-Toggle-3.3.0-macOS-universal.zip), extract it and move `M575 Toggle.app` to Applications before opening it. If prompted, allow M575 Toggle under **System Settings → Privacy & Security → Input Monitoring**. Quit and reopen the app. Look for a DPI reading at the bottom left.
2. **Save two speeds.** Keep the defaults, or try two different values from 100 to 2000 DPI in steps of 50 and click **Save**.
3. **Choose the button.** Open **Button setup** under the trackball. Check the current actions and choose **Front button**, **Rear button** or **Wheel click**. Click **Bind in Options+**. This replaces only the selected button’s action in **All Applications**.
4. **Allow automatic setup.** If prompted, click **Open Accessibility**, allow M575 Toggle and click the bind button again. Keep Options+ in front until you see **Bound in Options+**. Prefer to skip this permission? Use [Manual setup](docs/Guide.md#manual-setup).
5. **Test two presses.** Press the chosen button once, roll the ball, then press again. With the faster default active, the readout should go **800 → 150 → 800 DPI**. Close the window and leave the Options+ background service running. Reopen M575 Toggle and press **⌘Q** to quit completely. The first press after quitting can take longer.

**Upgrading?** Quit the old app and replace it in the same location. Working buttons and saved speeds carry over. If a button stopped working after a move or a previous setup, select it again and click **Bind in Options+** or **Verify or rebind**. An app-specific profile can override the global action.

[Full guide](docs/Guide.md) · [Troubleshooting](docs/Guide.md#if-the-button-does-not-switch-speeds) · [Changelog](CHANGELOG.md) · [Report an issue](https://github.com/AriAlex2033/M575-Toggle/issues/new/choose)

### How it works and what it can access

- **Setup.** When you click Bind, M575 Toggle uses macOS Accessibility to operate the Options+ window. It identifies the M575 and its three buttons, chooses **Open File** and enters the path from this installation. It reads the saved configuration to verify the result. It never writes directly to the Options+ database.
- **Switching.** Options+ handles the button press. M575 Toggle reads the current hardware DPI, writes the other saved speed and checks the result. Input Monitoring lets the app receive the trackball’s responses. Switching works without Accessibility once the button is set up.
- **Privacy.** The app keeps local diagnostics for speed changes. It does not record keystrokes or pointer movement or send telemetry.

### License and source

Copyright © 2026 AriAlex2033. The source and macOS app are distributed under the [GNU General Public License, version 3 only](LICENSE) (`GPL-3.0-only`), without warranty. M575 Toggle is independent of Logitech.

[Source for v3.3.0](https://github.com/AriAlex2033/M575-Toggle/tree/v3.3.0) · [Build and test](docs/Guide.md#build-and-test) · [Release process](RELEASING.md)

---

## 为什么做这个工具？

在 Mac 上使用 Logi Options+ 的「调整指针速度」时，有些 M575 会卡在第一档。按一下能慢下来，精修完选区再按，却切不回原来的速度。M575 Toggle 让同一个按键可以来回切换两档硬件 DPI。默认慢档为 **150 DPI**，快档为 **800 DPI**。

**3.3.0 新功能** · 直接在 M575 Toggle 里选择前键、后键或滚轮中键。软件会自动在 Options+ 中完成设置并核对结果，省去复制粘贴路径的步骤。关闭窗口后，软件会在后台待命，切换更快。

**下载前请确认** · 需要 macOS 13 或更高版本、[Logi Options+](https://www.logitech.com/zh-cn/software/logi-options-plus) 和一只通过**蓝牙**连接的 **ERGO M575 商用版**（`046D:B02F`）。目前不支持普通版 M575、M575S 或 USB 接收器。

## 中文快速上手

1. **安装并连接。** [下载正式版 ZIP](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.3.0/M575-Toggle-3.3.0-macOS-universal.zip)，解压后把 `M575 Toggle.app` 拖进「应用程序」再打开。若提示授权，在「系统设置 → 隐私与安全 → 输入监控」里允许 M575 Toggle，完全退出再重开，确认左下角能看到 DPI 读数。
2. **保存两档速度。** 可以沿用默认值，也可以拖动滑条或直接输入两个不同的数值。范围是 100–2000 DPI，每步 50 DPI。试用满意后点「保存设置」。
3. **选择按键。** 点轨迹球示意图下方的 **「按键设置」**，查看各键当前功能，选前键、后键或滚轮中键，点 **「自动绑定」**。这一步只替换「所有应用程序」中所选按键的功能。
4. **等待自动绑定。** 若提示授权，点「打开辅助功能」，允许 M575 Toggle 后返回，再点一次「自动绑定」。保持 Options+ 在前台，直到看到「绑定成功」。不想开启这项权限，也可以用[手动设置](使用说明.md#手动设置)。
5. **按两次验证。** 按一下所选实体键，滚动轨迹球，再按一下。以默认快档为起点，左下角读数应为 **800 → 150 → 800 DPI**。之后可以关窗，保留 Options+ 后台服务。需要完全退出时，重新打开 M575 Toggle 并按 **⌘Q**。完全退出后的第一次切换会稍慢。

**旧版升级** · 完全退出旧版，在原位置替换应用。已保存的速度和正常工作的按键可以继续用。若移动过应用，或之前绑定的按键失效，重新选中该键，点「自动绑定」或「重新绑定」。如果只在某个应用里失效，请检查 Options+ 中该应用的专属设置。

[完整中文教程](使用说明.md) · [故障排查](使用说明.md#按键没有切换速度时) · [更新记录](CHANGELOG.md) · [反馈问题](https://github.com/AriAlex2033/M575-Toggle/issues/new/choose)

### 工作原理与权限

- **自动绑定。** 只有点击绑定按钮后，M575 Toggle 才会通过 macOS 辅助功能操作 Options+ 窗口。软件识别 M575 和三个按键，选择「打开文件」，填写本机安装位置对应的路径，再读取已保存的配置核对结果。软件不会直接写入 Options+ 数据库。
- **日常切速。** Options+ 响应按键。M575 Toggle 读取鼠标当前的硬件 DPI，写入另一档速度，再读回数值确认。输入监控用于接收轨迹球的响应。绑定完成后，切速本身无需辅助功能权限。
- **隐私。** 软件在本机保留切换诊断记录，不记录键盘输入或指针轨迹，不发送遥测数据。

### 许可与源码

版权所有 © 2026 AriAlex2033。源代码及 macOS 应用按 [GNU 通用公共许可证第 3 版](LICENSE)（仅限第 3 版，`GPL-3.0-only`）发布，不提供任何担保。M575 Toggle 为独立项目，与罗技无隶属关系。

[v3.3.0 对应源码](https://github.com/AriAlex2033/M575-Toggle/tree/v3.3.0) · [从源码构建和测试](使用说明.md#从源码构建和测试) · [发布指南](RELEASING.md)
