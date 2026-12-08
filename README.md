# android-tv-reincarnate

**Turn any slow, ad-filled Android TV or Google TV into a fast, clean, Apple TV 4K-style home screen using any AI coding agent.**

This repository is a brand-neutral boilerplate and universal AI-agent playbook built on top of [`Gathin23/cleanyourtv`](https://github.com/Gathin23/cleanyourtv). Clone it, point your preferred AI agent at it, and the agent will automatically discover your TV, ask you the right preference questions, safely disable bloatware (never uninstalling), build and install a lightweight native Apple TV-style launcher, verify everything with live TV screenshots, and lock ADB back down when done.

> [!CAUTION]
> **DISCLAIMER — USE AT YOUR OWN RISK**
> By using this repository, prompts, or scripts, you acknowledge that you are making changes to your own TV at your own risk. **I (`choinow1213`) will not be held responsible or liable if anything goes wrong**, including boot loops, bricked devices, broken apps/inputs, lost settings, or voided warranties. Always back up first, never uninstall system packages, and never disable core Android or TV middleware packages.

---

## Quick Start (Works With Any AI Agent)

1. **Enable Debugging on Your TV**
   - Go to **Settings > System / Device Preferences > About** and press OK on **Build** 7 times to unlock **Developer options**.
   - Open **Developer options** and turn **USB debugging** (or **Wireless debugging**) **ON**.
   - Keep your computer and TV on the same Wi-Fi/LAN.

2. **Clone This Repo & Launch Your AI Agent**
   ```bash
   git clone https://github.com/choinow1213/android-tv-reincarnate
   cd android-tv-reincarnate
   ```
   Open this folder in **any AI coding agent**:
   - **Claude Code** reads [`CLAUDE.md`](CLAUDE.md) → [`AGENTS.md`](AGENTS.md) + [`PROMPT.md`](PROMPT.md)
   - **Gemini CLI / Antigravity** reads [`GEMINI.md`](GEMINI.md) → [`AGENTS.md`](AGENTS.md) + [`PROMPT.md`](PROMPT.md)
   - **Codex / Cursor / Copilot / OpenCode** reads [`AGENTS.md`](AGENTS.md) + [`PROMPT.md`](PROMPT.md)
   - **Any other chat/CLI agent:** tell it *"Read `PROMPT.md` and clean up my Android TV."*

3. **Answer the Agent's Questions & Verify**
   - Accept **"Allow USB debugging?"** on your TV when prompted.
   - Answer which streaming apps/services (Netflix, YouTube, Prime Video, Chromecast, voice assistant, updates, etc.) you actually use, whether you want AdGuard Private DNS, and how many dock slots (4–7) you want.
   - When finished, turn **USB / Wireless debugging OFF**, revoke authorizations, and reboot—the agent verifies port `5555` is closed with `adb-closed.py`.

---

## What's Inside

| Path | Purpose |
|---|---|
| [`PROMPT.md`](PROMPT.md) | Universal step-by-step playbook telling the AI agent how to inspect your TV, what questions to ask you, how to debloat safely, build the launcher, test remote keys, and close ADB |
| [`AGENTS.md`](AGENTS.md) | Non-negotiable safety rules & guardrails for any AI agent |
| [`CLAUDE.md`](CLAUDE.md) / [`GEMINI.md`](GEMINI.md) | Entrypoints so Claude Code, Gemini CLI, and Antigravity pick up the rules automatically |
| [`templates/debloat-template.txt`](templates/debloat-template.txt) | Starter template for sorting packages from `pm list packages` on any TV brand |
| [`scripts/apply.ps1`](scripts/apply.ps1) | Generic Windows PowerShell helper that bootstraps `cleanyourtv`, runs `tools/disable.ps1`, optionally enables Private DNS, and builds/installs the launcher |
| [`scripts/restore.ps1`](scripts/restore.ps1) | Generic restore helper to re-enable packages, restore the stock launcher, and optionally reset Private DNS |
| [`examples/xiaomi-mitv-axso0/`](examples/xiaomi-mitv-axso0/) | Real tested reference output from a Xiaomi Mi TV (`MiTV-AXSO0`, Android TV 9, `PI.6036`) |

---

## Built-In Safety Principles

- **Disable, never uninstall:** Uses `pm disable-user --user 0` so every disabled app can be re-enabled anytime without factory resetting.
- **Uses `Gathin23/cleanyourtv`'s safety guards:** Protects core Android packages, TV input hardware drivers (`TV_INPUT_HARDWARE`), Settings/HDMI handlers, `setupwraith` Wi-Fi ownership, and stock Home fallback.
- **No blind guessing:** The agent inspects `pm list packages`, `dumpsys package`, `dumpsys tv_input`, and `ro.build.version.sdk` on your exact TV before touching anything.
- **Visual verification:** Pulls real screenshots (`tools/tv.py --screenshot`) after every batch, launcher install, D-pad check, and reboot.
- **Leaves ADB closed:** Never leaves plaintext ADB (`5555`) or Wireless debugging open after setup.

---

## Credits & License

- Built on [**Gathin23/cleanyourtv**](https://github.com/Gathin23/cleanyourtv) (MIT License) — all core ADB tooling, debloat safety guards, and the lightweight Apple TV-style launcher come from that project.
- Licensed under the [MIT License](LICENSE).
