<p align="center">
  <a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.1/M575-Toggle-3.2.1-macOS-universal.zip"><img src="docs/download.svg" width="470" alt="Download M575 Toggle for macOS · 下载 macOS 正式版"></a>
</p>
<p align="center">
  <a href="output/pdf/M575-Toggle-Quick-Start.pdf"><img src="output/pdf/M575-Toggle-Quick-Start.png" width="860" alt="M575 Toggle quick start · 双语图解｜800 → 150 → 800 DPI"></a>
</p>
<p align="center">
  <a href="output/pdf/M575-Toggle-Quick-Start.pdf"><strong>Open the PDF · 查看双语图解</strong></a> &nbsp;·&nbsp; <a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.1/M575-Toggle-3.2.1-macOS-universal.zip">Download v3.2.1 · 下载 ZIP</a> &nbsp;·&nbsp; <a href="https://github.com/AriAlex2033/M575-Toggle/releases/tag/v3.2.1">Release notes</a> &nbsp;·&nbsp; <a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.1/M575-Toggle-3.2.1-macOS-universal.zip.sha256">SHA-256</a> &nbsp;·&nbsp; <a href="LICENSE">GPL-3.0-only</a><br>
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

1. **Install.** [Download the ZIP](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.1/M575-Toggle-3.2.1-macOS-universal.zip), unzip it and move `M575 Toggle.app` to Applications before opening it. If prompted, allow M575 Toggle under **System Settings → Privacy & Security → Input Monitoring**, then reopen it.
2. **Choose two speeds.** Drag the sliders or enter two different values from 100 to 2000 DPI in steps of 50. Try each speed, then click **Save**.
3. **Copy the path.** Choose **Button setup → Copy path**, then **Open Options+**. The path comes from the installation on your Mac. Paste the leading `~` as shown.
4. **Assign the button.** In Options+, select the trackball and **All Applications**. Pick the front button, rear button or wheel click. Choose **Open File**. Press <kbd>⇧</kbd> + <kbd>⌘</kbd> + <kbd>G</kbd> in the file picker, paste the path and press Return. Select `M575 Toggle.dpi575` and click **Open**.
5. **Test it.** Press twice and watch the DPI reading at the bottom left change and return. You can now close the settings window. Keep the Options+ background service running.

> **Does the settings window open on every press?** Check whether you selected **Open Application**. Silent switching uses **Open File** with the `.dpi575` file. The diagram detects global bindings automatically. Manual selection only changes the diagram.

[Full guide and troubleshooting](docs/Guide.md) · [Changelog](CHANGELOG.md) · [Report an issue](https://github.com/AriAlex2033/M575-Toggle/issues/new/choose)

## Privacy and license

Input Monitoring lets the app receive DPI responses from the trackball. M575 Toggle reads Options+ button assignments without modifying them. It does not record keystrokes or pointer movement or send telemetry.

Copyright © 2026 AriAlex2033. M575 Toggle, including the source code and the v3.2.1 macOS app, is free software licensed under the [GNU General Public License, version 3 only](LICENSE) (`GPL-3.0-only`). It comes without warranty.

[Source for v3.2.1](https://github.com/AriAlex2033/M575-Toggle/tree/v3.2.1) · [Build and test](docs/Guide.md#build-and-test) · [Release process](RELEASING.md)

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

1. **安装。** [下载正式版 ZIP](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.1/M575-Toggle-3.2.1-macOS-universal.zip)，解压后将 `M575 Toggle.app` 拖进「应用程序」再打开。若提示等待授权，在「系统设置 → 隐私与安全 → 输入监控」里允许 M575 Toggle，重新打开应用。
2. **选速度。** 拖动滑条或直接输入两个不同的值，范围为 100–2000 DPI，每步 50 DPI。分别试用，满意后点「保存设置」。
3. **复制路径。** 在 M575 Toggle 中点「按键设置 → 复制路径」，再点「打开 Options+」。路径根据本机安装位置生成，开头的 `~` 可以原样粘贴。
4. **绑定按键。** 在 Options+ 选择轨迹球和「所有应用程序」，选前键、后键或滚轮中键。指定 **「打开文件」**，在文件选择框按 <kbd>⇧</kbd> + <kbd>⌘</kbd> + <kbd>G</kbd>，粘贴路径并按回车，选中 `M575 Toggle.dpi575` 后点「打开」。
5. **验证。** 按两次绑定的键，查看左下角 DPI 是否来回切换。确认后可以关闭设置窗口，保留 Options+ 后台服务即可。

> **按键弹出了设置窗口？** 检查是否选成了「打开应用程序」。要静默切速，请选择「打开文件」并指向 `.dpi575`。示意图默认识别全局绑定，手动切换示意图只改变显示。

[完整中文教程与故障排查](使用说明.md) · [更新记录](CHANGELOG.md) · [反馈问题](https://github.com/AriAlex2033/M575-Toggle/issues/new/choose)

## 隐私与许可

输入监控权限用于接收轨迹球的 DPI 响应。应用只读查询 Options+ 按键配置，不记录键盘输入或指针轨迹，不发送遥测数据。

版权所有 © 2026 AriAlex2033。M575 Toggle 的源代码和 v3.2.1 macOS 应用均按 [GNU 通用公共许可证第 3 版](LICENSE)（仅限第 3 版，`GPL-3.0-only`）发布，不提供任何担保。

[v3.2.1 对应源码](https://github.com/AriAlex2033/M575-Toggle/tree/v3.2.1) · [从源码构建和测试](使用说明.md#从源码构建和测试) · [发布指南](RELEASING.md)

M575 Toggle 是独立开发的工具，与罗技无隶属关系。
