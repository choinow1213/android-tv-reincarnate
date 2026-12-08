# Example: Xiaomi MiTV-AXSO0 (`dangal`, Android TV 9, `PI.6036`)

Reference output from a real cleanup session using this repo:
- `debloat.txt`: Packages disabled (`pm disable-user --user 0`) on `MiTV-AXSO0`, keeping Netflix, Prime Video, YouTube, JioHotstar, Chromecast built-in, Mi Cast/Miracast, Play Store, and Live TV (`com.android.tv`).
- `config.xml`: Launcher settings for this TV:
  - 4-column Apple TV-style dock (`Netflix`, `Prime Video`, `YouTube`, `JioHotstar`)
  - `live_tv_package = com.android.tv` (hidden from app grid, listed in **Inputs**)
  - `icon_only_buttons = true` + `wifi_label_width = 200` (gear-only Settings button while Inputs & Wi-Fi keep labels)
  - `app_keys` remapping the Mi/PatchWall button (`scan:400:mute`, `scan:150:mute`) to toggle Mute with `volume_pauses_filter = true`

> Your TV model, Live TV package, remote scancodes, and streaming apps may differ. Always inspect your own TV first—see `PROMPT.md`.
