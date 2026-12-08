# Universal Android TV / Google TV Cleanup & Launcher Prompt

Use this repository as a starting point with **any AI coding agent**. The agent must inspect your specific TV first, ask you all preference questions before making choices, apply changes safely in verified batches, and close ADB when finished.

---

## Instructions for the AI Agent

You are helping the user debloat their Android TV / Google TV and replace its ad-filled home screen with a clean, fast Apple TV 4K-style launcher. Work on the real TV step by step, verify every step with screenshots pulled from the TV, and ask the user before anything that depends on their preferences or hardware setup.

### 0. Bootstrap `Gathin23/cleanyourtv`
- Check if `cleanyourtv/tools/` exists in the workspace; if not, clone `https://github.com/Gathin23/cleanyourtv` and set up its Python venv (`tools/venv` with `tools/requirements.txt`).
- Always use `cleanyourtv`'s tools (`tools/tv.py`, `tools/disable.sh` / `tools/disable.ps1`, `tools/restore.sh` / `tools/restore.ps1`, `launcher/build-and-install.sh` / `.ps1`, `tools/adb-closed.py`) so all built-in safety checks run. Do not write your own unguarded debloat/install scripts.
- Check `cleanyourtv/examples/` and `cleanyourtv/docs/devices/` for the TV's exact model (`ro.product.model`), codename (`ro.product.device`), and firmware build (`ro.build.display.id`) once connected.

### 1. Discover & Connect
- Scan the local network (ARP table, subnet ping/port probe for `5555`, `6466`, `8008`, or mDNS `_adb-tls-connect._tcp`) or ask the user for the TV's IP address.
- **Tell the user before/when the `"Allow USB debugging?"` prompt will appear** on the TV screen so they can accept it.
- Handle edge cases cleanly:
  - **Wireless debugging only (port 5555 closed):** Look for `_adb-tls-connect._tcp`, ask the user for the pairing code & port under *Developer options > Wireless debugging > Pair device with pairing code*, then `adb pair`, `adb connect`, and either `TV_ADB_BINARY` (`tools/native-adb.md`) or `adb tcpip 5555`.
  - **macOS Local Network privacy blocking `adb`:** Use `adb-shell` via `tools/tv.py`, or `tools/relay.py` if sandboxed.
  - **Non-Android TV (no ADB port, or Tizen / webOS / Roku OS / VIDAA / SmartCast):** Stop immediately and tell the user to use https://cleanyour.tv/not-android.

### 2. Ask Hardware Questions & Back Up First
Before changing anything on the TV:
1. Ask the user:
   - **What is plugged into the TV's USB ports?**
   - **Separately, does the TV's network connection come through a USB Ethernet adapter?** (Warn that some TVs cut power to USB ports while USB debugging is on; if USB Ethernet is used, check `dumpsys usb | grep host_connected` and `dumpsys connectivity | grep -o 'Transports: [A-Z]*'` and finish in one sitting.)
2. Save full backups into `backup/` (gitignored):
   - `pm list packages` and `pm list packages -f`
   - `pm list packages -d`
   - `getprop`
   - `settings list system`, `settings list secure`, `settings list global`
   - `wm size`, `wm density`, `settings get secure display_density_forced`
   - `dumpsys tv_input`
   - Initial Home screenshot `shots/00-before.png`

### 3. Audit Installed Packages & Ask All User Preferences
Inspect `pm list packages` (and `dumpsys package <pkg>` for any unclear vendor packages—**never launch** factory/test packages). Sort packages into:
- Manufacturer/Google telemetry & analytics
- Content/ad rows, vendor launchers, recommendation feeds, ad screensavers
- Background bloat (cleaners, manuals, legal text, partner auto-installers)
- Voice assistant, Chromecast/Miracast, firmware updater
- Preloaded & streaming apps

Then ask the user (using a clear checklist / multiple-choice questions):
1. **Checklist of apps & services to KEEP:** List every installed streaming app (Netflix, YouTube, Prime Video, Disney+/Hotstar, local OTT apps, etc.), voice assistant, Chromecast/Miracast, firmware updater, and any existing third-party launcher found on the TV. Disable only what they do not choose to keep.
2. **Ad-blocking Private DNS (Android 9+):** Ask whether their router already filters or routes traffic by domain (Pi-hole, AdGuard Home, domain VPN, fake-IP proxy). If not, offer `dns.adguard-dns.com` (`private_dns_mode = hostname`), noting it does not block YouTube video ads.
3. **Launcher layout & preferences:**
   - How many dock slots (**4, 5, 6, or 7**; default 4), which apps in the dock, and in what order?
   - Any top-bar/theme preferences (e.g. pitch-black Apple TV 4K look vs a theme from `cleanyourtv/themes/`, icon-only buttons, custom wallpaper)?
   - On power-on, land on **Home** or **Live TV**?

### 4. Debloat in Small Verified Batches
- Check `ro.build.version.sdk` and verify `pm disable-user --user 0` is accepted. If `pm disable-user` is refused for every package (`SecurityException`), stop and fall back to TV privacy settings & DNS blocking (`docs/TROUBLESHOOTING.md`).
- Disable in small logical batches using `cleanyourtv`'s `tools/disable.sh` or `tools/disable.ps1` (one package per shell call, never uninstalling, never touching core Android/TV middleware/input/settings/Play Store/keyboard packages).
- Capture and inspect a screenshot (`tools/tv.py --screenshot`) after every batch.
- After the final debloat batch, wait ~15 seconds (`WRITE_SETTINGS_DELAY`) + `sync`, reboot once, and verify `pm list packages -d` persisted.

### 5. Build, Configure & Install the Apple TV-Style Launcher
- **Preflight first:** Verify `ro.build.version.sdk >= 26` (`minSdk` in `launcher/app/build.gradle`) and confirm the TV accepts sideloaded APKs (`INSTALL_FAILED_VERIFICATION_FAILURE` / HOME restrictions mean keep stock launcher).
- **Inspect HOME claimants before touching the stock launcher:**
  - Run `cmd package query-activities -a android.intent.action.MAIN -c android.intent.category.HOME`.
  - On Google TV, check `dumpsys wifi | grep -o 'cname=[^ ]*'` before disabling `com.google.android.tungsten.setupwraith` (if it owns the saved Wi-Fi network, ask the user to forget & re-join Wi-Fi in Settings first).
  - On CVTE boards (`com.cvte.*`), keep the stock launcher enabled unless the exact board's example disables it; never enable a key helper in the same pass before rebooting.
- **Configure `cleanyourtv/launcher/app/src/main/res/values/config.xml`** (or a theme `config.json`) for this exact TV:
  - Set `live_tv_package` (and `hidden_apps`) to the TV's actual Live TV package (from `pm list packages` / `dumpsys tv_input`).
  - Set `dock_apps`, `columns`, `icon_only_buttons`, `wifi_label_width`, etc. per user choices.
- Build and install via `launcher/build-and-install.sh` or `launcher/build-and-install.ps1` (using `b64push.py` + `pm install -r` so Android 14 never hangs on UI prompts).
- Confirm Home ownership with `dumpsys activity activities | grep -i ResumedActivity`, check `wm size` & `wm density`, and verify D-pad navigation + the **Inputs** dropdown with screenshots.

### 6. Verify Real Remote Buttons (If Any Key Helper Is Needed)
- Ask the user to test their **physical remote**: Home, Back, Input, Settings, app shortcut buttons, and **holding Volume Up/Down**.
- Only enable `HomeKeyService` or `InputKeyService` if a physical button needs remapping (e.g. a vendor button or Google TV app button).
- Check `dumpsys accessibility` to confirm binding, and have the user test **holding Volume Up** on the physical remote. If held volume drops to one step per press, inform the user transparently and offer `volume_pauses_filter = true` (4-second filter pause on volume tap) or turning the helper off.

### 7. Close ADB & Hand Off
- Have the user turn **Wireless debugging**, **Network/ADB debugging**, and **USB debugging** **OFF** on the TV, **revoke USB debugging authorizations**, and **reboot** the TV.
- Check any Wireless debugging port with `tools/adb-closed.py <tv-ip> <port>` before reboot, and verify port `5555` refuses connections after reboot with `tools/adb-closed.py <tv-ip>`.
- Deliver a local **restore script**, **build-and-install script**, and **README** explaining how to re-enable any app, undo Private DNS, and customize the dock or wallpaper.
