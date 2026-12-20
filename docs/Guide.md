<p align="center"><a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.1/M575-Toggle-3.2.1-macOS-universal.zip"><img src="download.svg" width="440" alt="Download M575 Toggle 3.2.1 for macOS"></a></p>
<p align="center">
  <a href="../output/pdf/M575-Toggle-Quick-Start.pdf"><img src="../output/pdf/M575-Toggle-Quick-Start.png" width="860" alt="M575 Toggle quick start · 双语图解｜800 → 150 → 800 DPI"></a>
</p>

# M575 Toggle 3.2.1

[Home](../README.md) · [简体中文](../使用说明.md)

If the pointer speed action in Logi Options+ gets stuck on the first preset, M575 Toggle restores two-way switching on the ERGO M575 for Business. Assign the action file once and press the same button to switch back. The defaults are **150 DPI** for precise movements and **800 DPI** for everyday use.

Logi Options+ opens a small action file on each press. M575 Toggle reads the current DPI from the trackball, sets the other speed and checks the result. You can close the settings window and leave M575 Toggle out of your login items.

## Compatibility

- M575 Toggle targets macOS 13 or later. Button shortcuts also require a compatible version of [Logi Options+](https://www.logitech.com/en-us/software/logi-options-plus). Keep its background service running.
- Connect **one ERGO M575 for Business over Bluetooth** (vendor ID `046D`, product ID `B02F`). Version 3.2.1 only addresses that device ID. USB receivers, the standard M575 and the M575S are outside its supported scope.
- If the app requests permission, enable **M575 Toggle** in **System Settings → Privacy & Security → Input Monitoring**, then reopen it.

## Install or upgrade

[Download the signed and notarized macOS ZIP](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.1/M575-Toggle-3.2.1-macOS-universal.zip) and double-click to extract it. On the release page, choose the file ending in `macOS-universal.zip`. The “Source code” archives contain the project files.

Put `M575 Toggle.app` in Applications or another permanent location before assigning buttons. When upgrading, replace the previous copy at the same location with the same name. This keeps your saved speeds and button assignments. Moving or renaming the app requires updating the file path for each assigned button.

## Assign a button

1. Open the installed copy of M575 Toggle on the Mac where you use the trackball.
2. Choose **Button setup → Copy path**. Use the path copied on this Mac. A path from a screenshot or another Mac may point to a different installation.
3. Click **Open Options+**. Select the trackball, open **Buttons** and choose the global **All Applications** profile.
4. Select the front button, rear button or wheel click. Choose **Open File**. In the macOS file picker, press **⇧⌘G**, paste with **⌘V** and press **Return**. Confirm the selected file is `M575 Toggle.dpi575`, then click **Open**.
5. Return to M575 Toggle and click the connection status at bottom left to refresh. Press the assigned button once, wait for the displayed DPI to change, then press it again. With the defaults, the readings should alternate between 150 and 800 DPI.

**Why does the path start with `~/`?** When the app is inside your home folder, both the displayed path and the clipboard use `~/` for that folder. Paste it as shown. If you installed the app elsewhere, such as in `/Applications`, M575 Toggle uses the actual installation path automatically.

**Prefer to select the file visually?** Choose **Button setup → Show in Finder**, then drag the selected `M575 Toggle.dpi575` file into the Options+ file picker and click **Open**.

You can assign the same file to multiple buttons. They share one pair of speeds. To undo a binding, restore that button’s previous action in Options+.

**Auto · Options+ global** is the default under **Button setup**. The diagram highlights buttons assigned to this copy’s action file in the global profile. A manual choice only changes the diagram. App-specific profiles can override the global action, so check the profile for the foreground app if a shortcut works only in some apps.

## Set and try speeds

- Drag a slider or click its number to enter DPI. The scale is linear from **100 to 2000 DPI** in steps of **50**. Choose two different values.
- Click **Try speed 1** or **Try speed 2** and roll the ball. Closing without saving restores the pre-preview speed if the mouse is still at the preview setting. Pressing the assigned physical button ends the preview and uses the saved pair.
- Click **Save** or press **⌘S**. To return to 150 and 800 DPI, choose **Reset to defaults** and save. If you save while disconnected, reconnect and press the assigned button.
- The globe menu at the top right offers **Follow System**, English, Simplified Chinese, Traditional Chinese, Japanese, Korean, German, French and Spanish.

## If the button does not switch speeds

If the app still asks for Input Monitoring after an upgrade, quit it, remove only the old M575 Toggle entry from Input Monitoring, add and enable your installed copy, then reopen the app.

First try both speeds in the settings window. If neither works, check the Bluetooth model, connection and Input Monitoring permission above. If both work, check the assignment in Options+. **Open App** launches the settings window. **Change pointer speed** uses Logitech’s own switching behavior. The action for this utility is **Open File** with the bundled `.dpi575` file.

## Local data

M575 Toggle uses a shared HID++ connection to read and set the trackball’s DPI. It does not record keystrokes or pointer movement, send telemetry or modify the Options+ database. macOS stores the language and diagram choices in the app’s local preferences.

| Local file | Purpose |
| --- | --- |
| `~/Library/Application Support/M575 Toggle/speeds.json` | Saved DPI values |
| `~/Library/Logs/M575Toggle.log` | Toggle time, result and duration. The log resets after roughly 16 KB. |
| `~/Library/Application Support/LogiOptionsPlus/settings.db` | Read-only lookup of global button assignments for the diagram |

## Build and test

With Xcode or the Xcode Command Line Tools installed, run these commands from the project directory on a Mac.

```sh
./test.sh
./build.sh
```

The local build produces `build/M575 Toggle.app` with an ad hoc signature. Move it to its intended location before assigning buttons. Automated tests run without a trackball. Verify the physical shortcut separately using the steps above. For universal builds, distribution signing and notarization, see [RELEASING.md](../RELEASING.md).

To regenerate the [one-page guide](../output/pdf/M575-Toggle-Quick-Start.pdf) and its PNG preview on macOS, install ReportLab for Python 3 and Poppler, then run `python3 -B docs/quickstart.py` from the project directory. These tools are optional for building the app.
