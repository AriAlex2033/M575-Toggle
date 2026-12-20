<p align="center">
  <a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.2/M575-Toggle-3.2.2-macOS-universal.zip"><img src="docs/download.svg" width="470" alt="Download M575 Toggle for macOS · 下载 macOS 正式版"></a>
</p>
<p align="center">
  <a href="output/pdf/M575-Toggle-Quick-Start.pdf"><img src="output/pdf/M575-Toggle-Quick-Start.png" width="860" alt="M575 Toggle quick start · 双语图解｜800 → 150 → 800 DPI"></a>
</p>
<p align="center">
  <a href="output/pdf/M575-Toggle-Quick-Start.pdf"><strong>Open the PDF · 查看双语图解</strong></a> &nbsp;·&nbsp; <a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.2/M575-Toggle-3.2.2-macOS-universal.zip">Download v3.2.2 · 下载 ZIP</a> &nbsp;·&nbsp; <a href="https://github.com/AriAlex2033/M575-Toggle/releases/tag/v3.2.2">Release notes</a> &nbsp;·&nbsp; <a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.2/M575-Toggle-3.2.2-macOS-universal.zip.sha256">SHA-256</a> &nbsp;·&nbsp; <a href="LICENSE">GPL-3.0-only</a><br>
  macOS 13+ &nbsp;·&nbsp; Apple silicon &amp; Intel &nbsp;·&nbsp; Signed &amp; notarized · 已签名并公证
</p>

<h1 align="center"><img src="Design/M575.png" width="42" alt="" align="absmiddle"> M575 Toggle</h1>
<p align="center">
  <a href="#english-quick-start">English quick start</a> · <a href="docs/Guide.md">Full guide</a> · <a href="#中文快速上手">中文快速上手</a> · <a href="使用说明.md">中文完整教程</a>
</p>

## Why M575 Toggle?

On some Macs, the **Change pointer speed** action in Logi Options+ switches to the first speed and gets stuck there. That leaves you opening settings to return to normal speed after a precise edit.

M575 Toggle lets Options+ handle the button press. It reads the trackball’s current hardware DPI, sets the other speed and checks the result. With the defaults, one press takes you from **800 to 150 DPI** for a precise selection. Press again to return to **800 DPI**.

**Requirements** · macOS 13 or later, one **ERGO M575 for Business** connected over Bluetooth (`046D:B02F`) and [Logi Options+](https://www.logitech.com/en-us/software/logi-options-plus). The standard M575, M575S and USB receivers are currently unsupported.

## English quick start

1. **Install.** [Download the ZIP](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.2/M575-Toggle-3.2.2-macOS-universal.zip), unzip it and move `M575 Toggle.app` to Applications before opening it. If prompted, allow M575 Toggle under **System Settings → Privacy & Security → Input Monitoring**, then reopen it.
2. **Choose two speeds.** Drag the sliders or enter two different values from 100 to 2000 DPI in steps of 50. Try each speed, then click **Save**.
3. **Copy the full path on this Mac.** In M575 Toggle, click **Button setup → Copy full path**, then **Open Options+**.
4. **Choose a button.** In Logi Options+, select **M575 → Buttons → All Applications**. Pick the front button, rear button or wheel click. Choose **Open File**. If the button already shows **Open File**, click **Edit**.
5. **Replace the path and confirm.** Click the black field above **Browse File** on the right. Press <kbd>⌘A</kbd> to select all, then <kbd>⌘V</kbd> to paste. The path must start with `/` and end in `M575 Toggle.dpi575`. Leave spaces intact and omit quotation marks. **Click OK at the bottom of the panel.**
6. **Test it.** Return to M575 Toggle. Press the assigned button once, wait for the DPI reading at the bottom left to change, then press again. It should return to the starting speed. You can close the settings window and leave the Options+ background service running.

> **Upgrading from 3.2.1?** Options+ can save a path starting with `~/` without resolving it. Even if the button shows the right file name, it may do nothing. After upgrading, repeat steps 3–6 for each affected button. M575 Toggle leaves existing Options+ assignments untouched.

[Full guide and troubleshooting](docs/Guide.md) · [Changelog](CHANGELOG.md) · [Report an issue](https://github.com/AriAlex2033/M575-Toggle/issues/new/choose)

## Privacy and license

Input Monitoring lets the app receive DPI responses from the trackball. M575 Toggle reads Options+ button assignments without modifying them. It does not record keystrokes or pointer movement or send telemetry.

Copyright © 2026 AriAlex2033. M575 Toggle, including the source code and the v3.2.2 macOS app, is free software licensed under the [GNU General Public License, version 3 only](LICENSE) (`GPL-3.0-only`). It comes without warranty.

[Source for v3.2.2](https://github.com/AriAlex2033/M575-Toggle/tree/v3.2.2) · [Build and test](docs/Guide.md#build-and-test) · [Release process](RELEASING.md)

M575 Toggle is an independent project and is not affiliated with Logitech.

---

## 为什么做这个工具？

在 Mac 上把 Logi Options+ 的「调整指针速度」分配给轨迹球按键后，有时第一次能切到速度 1，再按却一直停在那里。比如你想先用低速修一条蒙版边缘，修完后还得打开设置才能把指针调快。

M575 Toggle 让 Options+ 负责响应按键。每次按下时，它读取轨迹球的**实际硬件 DPI**，切到另一档，再向设备确认结果。用默认设置从快档开始，连按两次就能完成这轮切换。

| 操作 | 指针速度 | 适合场景 |
| --- | ---: | --- |
| 开始 | 800 DPI | 在窗口间快速移动 |
| 按一下 | 150 DPI | 对齐边缘、精修选区 |
| 再按一下 | 800 DPI | 回到日常移动速度 |

**适用范围** · macOS 13 或更高版本，通过蓝牙连接一只 **ERGO M575 商用版**（`046D:B02F`），并安装 [Logi Options+](https://www.logitech.com/zh-cn/software/logi-options-plus)。目前不支持普通版 M575、M575S 或 USB 接收器连接。

## 中文快速上手

1. **安装。** [下载正式版 ZIP](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.2/M575-Toggle-3.2.2-macOS-universal.zip)，解压后将 `M575 Toggle.app` 拖进「应用程序」再打开。若提示等待授权，在「系统设置 → 隐私与安全 → 输入监控」里允许 M575 Toggle，重新打开应用。
2. **选速度。** 拖动滑条或直接输入两个不同的值，范围为 100–2000 DPI，每步 50 DPI。分别试用，满意后点「保存设置」。
3. **在本机复制完整路径。** 在 M575 Toggle 中点「按键设置 → 复制完整路径」，再点「打开 Options+」。
4. **选键。** 在 Logi Options+ 中选择「M575 → 按钮 → 所有应用程序」。点前键、后键或滚轮中键，选择 **「打开文件」**。如果按键已显示「打开文件」，点「编辑」。
5. **替换路径并确认。** 点击右侧「浏览文件」上方的黑色输入框，按 <kbd>⌘A</kbd> 全选，再按 <kbd>⌘V</kbd> 粘贴。路径应以 `/` 开头、以 `M575 Toggle.dpi575` 结尾。保留空格，不加引号。**最后点面板底部的「确定」。**
6. **验证。** 回到 M575 Toggle，按一下刚绑定的实体键，等左下角 DPI 变化后再按一下。读数应回到起始值。之后可以关闭设置窗口，保留 Options+ 后台服务即可。

> **从 3.2.1 升级？** Options+ 可能原样保存以 `~/` 开头的路径，导致按键上显示的文件名正确，按下去却没反应。升级不会自动修改 Options+ 的绑定。请对每个受影响的按键重新执行第 3–6 步。

[完整中文教程与故障排查](使用说明.md) · [更新记录](CHANGELOG.md) · [反馈问题](https://github.com/AriAlex2033/M575-Toggle/issues/new/choose)

## 隐私与许可

输入监控权限用于接收轨迹球的 DPI 响应。应用只读查询 Options+ 按键配置，不记录键盘输入或指针轨迹，不发送遥测数据。

版权所有 © 2026 AriAlex2033。M575 Toggle 的源代码和 v3.2.2 macOS 应用均按 [GNU 通用公共许可证第 3 版](LICENSE)（仅限第 3 版，`GPL-3.0-only`）发布，不提供任何担保。

[v3.2.2 对应源码](https://github.com/AriAlex2033/M575-Toggle/tree/v3.2.2) · [从源码构建和测试](使用说明.md#从源码构建和测试) · [发布指南](RELEASING.md)

M575 Toggle 是独立开发的工具，与罗技无隶属关系。
