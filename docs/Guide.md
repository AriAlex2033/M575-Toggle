<p align="center"><a href="https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.2/M575-Toggle-3.2.2-macOS-universal.zip"><img src="download.svg" width="440" alt="Download M575 Toggle 3.2.2 for macOS"></a></p>
<p align="center">
  <a href="../output/pdf/M575-Toggle-Quick-Start.pdf"><img src="../output/pdf/M575-Toggle-Quick-Start.png" width="860" alt="M575 Toggle quick start · 双语图解｜800 → 150 → 800 DPI"></a>
</p>

# M575 Toggle 3.2.2

[Home](../README.md) · [简体中文](../使用说明.md)

If the pointer speed action in Logi Options+ gets stuck on the first preset, M575 Toggle restores two-way switching on the ERGO M575 for Business. Assign the action file once and press the same button to switch back. The defaults are **150 DPI** for precise movements and **800 DPI** for everyday use.

Logi Options+ opens a small action file on each press. M575 Toggle reads the current DPI from the trackball, sets the other speed and checks the result. You can close the settings window and leave M575 Toggle out of your login items.

## Compatibility

- M575 Toggle targets macOS 13 or later. Button shortcuts also require a compatible version of [Logi Options+](https://www.logitech.com/en-us/software/logi-options-plus). Keep its background service running.
- Connect **one ERGO M575 for Business over Bluetooth** (vendor ID `046D`, product ID `B02F`). Version 3.2.2 only addresses that device ID. USB receivers, the standard M575 and the M575S are outside its supported scope.
- If the app requests permission, enable **M575 Toggle** in **System Settings → Privacy & Security → Input Monitoring**, then reopen it.

## Install or upgrade

[Download the signed and notarized macOS ZIP](https://github.com/AriAlex2033/M575-Toggle/releases/download/v3.2.2/M575-Toggle-3.2.2-macOS-universal.zip) and double-click to extract it. On the release page, choose the file ending in `macOS-universal.zip`. The “Source code” archives contain the project files.

Move `M575 Toggle.app` to Applications or another permanent location, then open it. To upgrade, quit the app and replace the old copy in the same location. Your saved speeds will carry over. If you move or rename the app, update each button assignment.

> **Already using 3.2.1?** If Options+ saved a path beginning with `~/`, it may show the right file name but fail to open the file. Version 3.2.2 copies the full path. It leaves your existing Options+ settings untouched. Follow [Assign a button](#assign-a-button) once for each affected button. Working assignments can stay as they are.

## Set and try speeds

- Drag a slider or click its number to enter DPI. The scale is linear from **100 to 2000 DPI** in steps of **50**. Choose two different values.
- Click **Try speed 1** or **Try speed 2** and roll the ball. Closing without saving restores the pre-preview speed if the mouse is still at the preview setting. Pressing the assigned physical button ends the preview and uses the saved pair.
- Click **Save** or press **⌘S**. To return to 150 and 800 DPI, choose **Reset to defaults** and save. If you save while disconnected, reconnect and press the assigned button.
- The globe menu at the top right offers **Follow System**, English, Simplified Chinese, Traditional Chinese, Japanese, Korean, German, French and Spanish.

## Assign a button

### 1. Copy the path in M575 Toggle

On the Mac connected to the trackball, choose **Button setup → Copy full path**. Click **Open Options+**. The copied path points to the action file inside this installation. If it contains your Mac account name, that is normal. Copy a fresh path on each Mac.

### 2. Choose the action in Logi Options+

1. Select the **M575** and open **Buttons**. Choose **All Applications** at the top (four circles).
2. Click the marker on the **front button**, **rear button** or **wheel**. Only the button you choose will change.
3. Choose **Open File**. If the marker already says **Open File** and shows `M575 Toggle.dpi575`, click **Edit** to inspect the saved path.

### 3. Paste into the black field and click OK

1. On the right, click **inside the black field above Browse File**. For this method, leave the file browser closed.
2. Press **⌘A** to select the entire old path, then **⌘V** to replace it. Keep all spaces. Do not add quotation marks or backslashes.
3. Check that the first character is `/` and the file name at the end is `M575 Toggle.dpi575`. Common starting folders are `/Applications/` and `/Users/`. If the path starts with `~/`, copy it again from the installed 3.2.2 app. Deleting just the `~` could point to the wrong folder.
4. **Click the turquoise OK button at the bottom of the panel.** The label on the mouse diagram alone does not confirm that the file opens.

**If you prefer the macOS file picker**, click **Browse File**. Once the picker opens, press **⇧⌘G**, paste the full path with **⌘V** and press **Return**. Select `M575 Toggle.dpi575`, click **Open**, then click **OK** in Options+. The **⇧⌘G** shortcut is only for the macOS file picker.

### 4. Check both directions

Return to M575 Toggle. Click the connection status at the bottom left to refresh. Press the assigned button, roll the ball and wait for the DPI reading to change. Press again to go back. Starting at the faster default, you should see **800 → 150 → 800 DPI**. If you saved a different pair, use your own readings.

You can now close the settings window. Keep the Options+ background service running. You can bind the same file to more buttons by repeating the steps. To undo a binding, restore that button’s previous action in Options+.

**Auto · Options+ global** under **Button setup** highlights global assignments for this installation. Choosing a button manually changes the diagram only. To change the actual shortcut, use Options+.

## If the button does not switch speeds

| What happens | What to check |
| --- | --- |
| Both **Try** buttons work, but the physical button does nothing | Open the button’s **Edit** panel in Options+. Replace the entire path with a new copy and click **OK**. Check that Options+ is running. |
| Pressing the button opens the settings window | Choose **Open File** and the bundled `.dpi575` file. **Open Application** launches the settings window. |
| Only one speed works | Check that the two saved speeds differ and that the button uses **Open File**. **Change pointer speed** uses Logitech’s own switching behavior. |
| Switching fails in only one app | Check whether that app has its own Options+ profile overriding **All Applications**. |
| Neither **Try** button works | Check the Bluetooth connection, device ID and Input Monitoring permission under [Compatibility](#compatibility). |

If the app still asks for Input Monitoring after an upgrade, quit it, remove only the old M575 Toggle entry from Input Monitoring, add and enable your installed copy, then reopen the app.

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
