<p align="center"><a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.3.0/M575-Toggle-3.3.0-macOS-universal.zip"><img src="download.svg" width="440" alt="Download M575 Toggle 3.3.0 for macOS"></a></p>
<p align="center">
  <a href="../output/pdf/M575-Toggle-Quick-Start.pdf"><img src="../output/pdf/M575-Toggle-Quick-Start.png" width="860" alt="M575 Toggle quick start · Choose two speeds, bind a button and press twice to test"></a>
</p>

# M575 Toggle 3.3.0

[Home](../README.md) · [简体中文](../使用说明.md) · [Illustrated PDF](../output/pdf/M575-Toggle-Quick-Start.pdf) · [Release notes](https://github.com/AriAlex2033/M575-Toggle/releases/tag/v3.3.0) · [SHA-256](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.3.0/M575-Toggle-3.3.0-macOS-universal.zip.sha256)

If **Change pointer speed** in Logi Options+ gets stuck on the first speed, M575 Toggle lets you press the same button to switch back. Choose two hardware DPI values and a button in M575 Toggle. **Automatic setup fills in the file path and saves the assignment in Options+ for you.**

[Install or upgrade](#install-or-upgrade) · [Assign a button](#assign-a-button) · [Troubleshooting](#if-the-button-does-not-switch-speeds) · [Manual setup](#manual-setup)

## Compatibility

- Use macOS 13 or later on an Apple silicon or Intel Mac with [Logi Options+](https://www.logitech.com/en-us/software/logi-options-plus) installed. Its background service handles button presses.
- Connect **one ERGO M575 for Business over Bluetooth** (device ID `046D:B02F`). The standard M575, M575S and USB receivers are currently unsupported.

## Install or upgrade

1. [Download the signed and notarized ZIP](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.3.0/M575-Toggle-3.3.0-macOS-universal.zip) and double-click to extract it. On GitHub, choose the file ending in `macOS-universal.zip`. The “Source code” downloads are for developers.
2. Move `M575 Toggle.app` to **Applications** before opening it. **Upgrading?** Open the old app, quit with **⌘Q** and replace it in the same location. Your saved speeds and working assignments can stay as they are. If you moved or renamed the app, [rebind each affected button](#assign-a-button).
3. Look for **Bluetooth connected** and a DPI reading at the bottom left. If you see **Permission needed**, go to **System Settings → Privacy & Security → Input Monitoring**, enable M575 Toggle, quit it with **⌘Q** and reopen it. Click the connection status to refresh.

## Set and try speeds

1. Drag the two sliders or click the numbers to type. Pick two different speeds from **100 to 2000 DPI** in steps of **50**. The defaults are **150 DPI** for precise selections and **800 DPI** for everyday movement.
2. Click **Try speed 1** and roll the ball. Repeat with **Try speed 2**. Click **Save** or press **⌘S** when both feel right. If you keep the defaults, go straight to button setup.

Closing without saving ends the preview and restores the previous speed if the mouse is still at the preview setting. The physical button uses the saved pair. To go back to 150 and 800 DPI, choose **Reset to defaults** and save.

The globe menu at the top right offers **Follow System**, English, Simplified Chinese, Traditional Chinese, Japanese, Korean, German, French and Spanish.

## Assign a button

1. In M575 Toggle, click **Button setup** beneath the trackball. Choose **Front button**, **Rear button** or **Wheel click**. Check the current action under the button name before continuing.
2. Check that the button name matches your choice and click **Bind in Options+**. If the button is already assigned, click **Verify or rebind**. This replaces the selected button’s action in **All Applications**. Other buttons keep their assignments.
3. If prompted, click **Open Accessibility** and allow M575 Toggle under **System Settings → Privacy & Security → Accessibility**. Return to M575 Toggle and click the bind button again. Only automatic setup needs this permission. You can use [manual setup](#manual-setup) without it.
4. **Leave Options+ in front** while it opens the M575 button page, selects **Open File** and saves the path. Wait for **“Bound in Options+. Press twice to test.”**
5. Press the assigned physical button once and roll the ball. Watch the DPI reading at the bottom left, then press again. Starting at the faster default, you should see **800 → 150 → 800 DPI**. With custom speeds, check for your own pair.

You can bind more than one button to the same two speeds. To move switching to a different button, bind the new one, then restore the old button’s previous action in Options+. An app-specific profile can override **All Applications**.

## Close the window or quit

Click **Close** or press **⌘W**. M575 Toggle stays ready in the background for faster switching. Keep the Options+ background service running. To quit completely, reopen M575 Toggle and press **⌘Q**. The next assigned button press starts it again and may take longer.

## If the button does not switch speeds

| What happens | What to check |
| --- | --- |
| Neither **Try** button works | Check the [model and Bluetooth connection](#compatibility), then Input Monitoring. If permission still fails after an upgrade, quit M575 Toggle, remove only its old entry, add and enable the installed copy, then reopen it. |
| Automatic setup asks you to finish editing or open the button page | Finish any open edit in Options+, clear the action search and return to **M575 → Buttons**. Refresh the connection status in M575 Toggle and retry. |
| Setup stopped or could not confirm the assignment | Inspect the chosen button in Options+ first. It may already show **Open File** with no file selected. Complete [manual setup](#manual-setup) or restore the previous action. |
| Both previews work but pressing the button does nothing | Check that Options+ is running. [Bind the button again](#assign-a-button) if you moved the app or an older assignment used a path starting with `~/`. |
| A press opens settings or only switches one way | Check that the two saved values differ. Rebind the button to replace **Open Application** or Logitech’s **Change pointer speed** with **Open File**. |
| The button fails in only one app | Check that app’s own button assignments in Options+. |

If the issue persists, [report it](https://github.com/AriAlex2033/M575-Toggle/issues/new/choose) with the macOS and Options+ versions, the button you chose and any error code shown. Hide personal paths in screenshots.

## Manual setup

Use this fallback if you prefer to leave Accessibility off or if a change in the Options+ interface prevents automatic setup.

1. In **M575 Toggle → Button setup → Manual setup**, click **Copy full path**, then **Open Options+**. Copy the path on the Mac where the app is installed.
2. In **Options+ → M575 → Buttons**, select **All Applications** (four circles). Choose the front button, rear button or wheel click. Select **Open File**, or **Edit** if already assigned.
3. Click the black field **above Browse File**. Press **⌘A**, then **⌘V**. The full path starts with `/` and ends with `M575 Toggle.dpi575`. Keep spaces intact and omit quotation marks. A personal Applications folder may include your Mac username.
4. Click **OK** at the bottom. Return to M575 Toggle, click the connection status to refresh and press the physical button twice to check both directions.

In **Manual setup**, the **Button shown** menu changes only the diagram. **Auto · Options+ global** highlights buttons assigned to this installation in the global profile.

## How it works and what stays on your Mac

- **Automatic setup** uses macOS Accessibility to operate the foreground Options+ window after you click the bind button. It checks the button layout and the saved assignment. Options+ saves the change. M575 Toggle opens its database read-only.
- **Everyday switching** uses the action file that Options+ opens on each press. M575 Toggle reads the current DPI over a shared HID++ connection, sets the other speed and checks the result. Input Monitoring lets it receive hardware responses. It does not record keystrokes or pointer movement or send telemetry.
- macOS stores the language and diagram choices in local app preferences.

| Local file | Purpose |
| --- | --- |
| `~/Library/Application Support/M575 Toggle/speeds.json` | Saved DPI values |
| `~/Library/Logs/M575Toggle.log` | Toggle time, result and device timings. The log resets after roughly 16 KB. |
| `~/Library/Application Support/LogiOptionsPlus/settings.db` | Read-only lookup of global assignments for the diagram and verification |

## Build and test

With Xcode or the Xcode Command Line Tools installed, run these commands from the project directory on a Mac.

```sh
./test.sh
./build.sh
```

The local build produces `build/M575 Toggle.app` with an ad hoc signature. Move it to its intended location before assigning buttons. The automated tests run without a trackball. Check automatic setup and the physical button separately using [Assign a button](#assign-a-button). For universal builds, distribution signing and notarization, see [RELEASING.md](../RELEASING.md).
