# android-tv-reincarnate

A clean, debloated Xiaomi Mi TV (`MiTV-AXSO0` / `dangal`, Android TV 9, `PI.6036`) setup with an Apple TV 4K-style home screen, built on top of [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv).

## What This Setup Changes

### 1. Debloat (`debloat.txt`)
All packages are safely **disabled** for user 0 (`pm disable-user --user 0`), never uninstalled, so every change is reversible:
- **Telemetry & analytics:** `com.miui.tv.analytics`, `com.xiaomi.statistic`, `com.google.android.feedback`, `com.google.android.tv.bugreportsender`
- **PatchWall, ads & recommendations:** `com.mitv.tvhome.atv`, `com.mitv.tvhome.mitvplus`, `com.xm.webcontent`, `com.xiaomi.floatingframe`, `com.google.android.tvrecommendations`, `com.google.android.leanbacklauncher.recommendations`, `android.autoinstalls.config.xioami.dangal`
- **Unused background services & preloads:** `com.xiaomi.mitv.tvmanager`, `com.xiaomi.mitv.handbook`, `com.xiaomi.mitv.updateservice`, `com.xiaomo.tv.milegal`, `com.google.android.katniss`, `com.google.android.speech.pumpkin`, `com.xiaomi.mimusic2`, `com.google.android.videos`, `com.mitv.gallery`, `com.sonyliv`
- **Kept enabled:** Netflix, Prime Video, YouTube, JioHotstar, Chromecast built-in (`com.google.android.apps.mediashell`), Mi Cast/Miracast/SmartShare, Google Play Store & Play Services, Live TV (`com.android.tv`), and all HDMI/AV/Bluetooth drivers.

### 2. Apple TV-Style Launcher (`launcher-config/config.xml`)
Customizations over `cleanyourtv`'s reference launcher (`com.gathin.tvhome`):
- **4-column pitch-black dock:** Netflix, Prime Video, YouTube, and JioHotstar in a frosted dock band with ambient glow and large focus label.
- **Live TV & Inputs:** `live_tv_package` set to `com.android.tv` (hidden from the app grid, accessible from the **Inputs** dropdown alongside `HDMI1`–`HDMI3` and `AV`).
- **Minimal top bar:** `icon_only_buttons = true` with `wifi_label_width = 200` — **Settings** renders as a round gear-only icon while **Inputs** and the Wi-Fi network pill keep their labels.
- **Mi / PatchWall button remapped to Mute:** `app_keys` maps scancodes `400` and `150` (`scan:400:mute`, `scan:150:mute`) via `HomeKeyService`, with `volume_pauses_filter = true` so held Volume Up/Down still ramps smoothly.

### 3. Optional AdGuard Private DNS
Sets `private_dns_specifier = dns.adguard-dns.com` and `private_dns_mode = hostname` (optional `-EnablePrivateDns` flag; note that Private DNS does not block YouTube video ads and bypasses router-level DNS filtering).

## Usage

### Apply Setup
Enable **USB debugging** on your TV, connect over your local network, and run:

```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\apply.ps1 -TvHost <tv-ip> -EnablePrivateDns
```

When done:
1. Switch **USB debugging** **OFF** in **Settings > Device Preferences > Developer options**.
2. Tap **Revoke USB debugging authorisations**.
3. Restart the TV and verify port `5555` is closed with `cleanyourtv\tools\adb-closed.py <tv-ip>`.

### Re-enable Any App or Restore Stock Launcher
To re-enable a single app:
```powershell
$env:TV_HOST = '<tv-ip>'
..\cleanyourtv\tools\venv\Scripts\python.exe -I ..\cleanyourtv\tools\tv.py "pm enable --user 0 <package.name>"
```

To restore all disabled apps, switch Home back to `com.google.android.tvlauncher`, and reset Private DNS:
```powershell
powershell -ExecutionPolicy Bypass -File .\scripts\restore.ps1 -TvHost <tv-ip> -ResetDns
```

### Customize Dock Order or Wallpaper
- **On the TV:** Highlight any tile and long-press **OK** -> **Move** (or long-press the **Settings** gear icon -> **Reorder**).
- **Via theme/wallpaper:** Push any theme from `cleanyourtv\themes\` (or your own folder with `config.json` and `wallpaper.jpg`) using `cleanyourtv\tools\theme.ps1 -TvHost <tv-ip> <theme-folder>`.

## Credits & License
Built on [Gathin23/cleanyourtv](https://github.com/Gathin23/cleanyourtv) (MIT License).
