# AGENTS.md

Instructions for any AI coding agent (Claude Code, Codex, Gemini CLI, Antigravity, Cursor, Copilot, OpenCode, etc.) running in this repository to clean up an Android TV / Google TV and replace its launcher.

**Read and follow [PROMPT.md](PROMPT.md) step by step on the real TV.**

## Non-Negotiable Safety Rules

1. **Always clone and use [`Gathin23/cleanyourtv`](https://github.com/Gathin23/cleanyourtv)** for ADB (`tools/tv.py`), guarded debloating (`tools/disable.sh` / `tools/disable.ps1`), restore (`tools/restore.sh` / `tools/restore.ps1`), launcher building (`launcher/build-and-install.sh` / `.ps1`), and closing checks (`tools/adb-closed.py`). Never bypass those scripts' safety guards with ad-hoc uninstalls or custom scripts.
2. **Disable, never uninstall.** Always use `pm disable-user --user 0 <pkg>`, one package per shell call. Never run `pm uninstall`, never root, never flash.
3. **Back up first.** Save `pm list packages`, `pm list packages -d`, `getprop`, `settings list system/secure/global`, `wm size`, `wm density`, `dumpsys tv_input`, and an initial screenshot into `backup/` and `shots/` before changing anything.
4. **Never disable core Android or TV middleware packages** (`android`, `com.android.systemui`, `com.android.shell`, `com.android.phone`, `com.android.settings`, `com.android.tv.settings`, `permissioncontroller`, `packageinstaller`, `ext.services`, `ext.shared`, `modulemetadata`, `overlay.modules*`, `com.android.providers.*` except calendar/contacts/userdictionary/blockednumber, `com.android.location.fused`, `com.cltv.mal`, `com.mediatek.tis`, `com.mediatek.tv.service`, `com.mediatek.tv.agent`, or packages holding `TV_INPUT_HARDWARE` / Settings / input handlers).
5. **Never launch factory/test packages** (`*factory*`, `*fac*`, `com.cvte.tv.*fac*`, `mediatek.factorymenu.ui`, etc.)—not even to inspect them. Use `dumpsys package <name>` instead.
6. **Ask the user before deciding personal preferences.** Before disabling streaming apps, voice assistant, Chromecast/Miracast, firmware updater, existing third-party launchers, Private DNS, or picking dock slots/apps/remote button remaps, ask the user explicitly.
7. **Check compatibility before promising the launcher.**
   - Non-Android TV (Tizen, webOS, Roku OS, VIDAA, SmartCast, or no ADB port): stop and direct the user to https://cleanyour.tv/not-android.
   - `ro.build.version.sdk < 26`: do debloat only; do not promise or install the launcher (`minSdk 26`).
   - `INSTALL_FAILED_VERIFICATION_FAILURE` or HOME signature lock: stop launcher attempts and keep the stock launcher.
   - `pm disable-user` refused for every package (`SecurityException`): stop retrying; fall back to TV privacy toggles and DNS blocking (`cleanyourtv/docs/TROUBLESHOOTING.md`).
8. **Verify visually with screenshots** (`tools/tv.py --screenshot`) after every batch, launcher install, D-pad test, and reboot.
9. **Test real remote buttons** if any accessibility key helper (`HomeKeyService` / `InputKeyService`) is used, and always warn the user if a bound helper breaks held-volume repeat (offer `volume_pauses_filter` or keeping helpers off).
10. **Close ADB when finished.** Turn off Wireless debugging / Network ADB / USB debugging, revoke USB debugging authorizations, reboot, and confirm with `tools/adb-closed.py <tv-ip>` that port `5555` (and any Wireless debugging port) refuses connections.
11. **Protect user privacy.** Never commit `backup/`, `shots/`, `tools/adbkey/`, personal IPs, Wi-Fi SSIDs, MAC addresses, or account info.

## Disclaimer

All scripts, configurations, and agent prompts in this repository are provided "as is" without warranty. Modifying system packages or launchers on a TV is done **at the user's own risk**; the repository author is not responsible for boot loops, broken features, lost settings, or voided warranties.
