# Browser Torero

<img src="../resources/icons/icon128x128.png" width="64" align="right" alt="Browser Torero logo">

Browser Torero sits where Windows expects your default browser. Every link you click, in Outlook, Slack,
WhatsApp, a PDF or anywhere else, comes to it first, and it sends the link on to the right browser and
profile: your work account for the company wiki, your private profile for the bank, a throwaway container
for the shop. Rules decide where a link goes; when no rule fits, or when you hold a hotkey, a small picker
opens right under the mouse and you choose with a click or a digit.

<img src="picker.png" alt="The Browser Torero picker: one tile per browser profile, with the profile name and the signed-in account">

## What it does

- **Rules route links by themselves.** Match on the host, part of the URL, a regular expression, the title
  of the window you clicked in, or the program it belongs to. Lua scripts handle anything stranger.
- **The picker is quick and keyboard friendly.** It opens in about 35 ms, with the first profile under the
  mouse. Arrow keys and digits pick, Esc closes. Hold Shift, or press R, and your choice becomes a rule.
- **Profiles are found for you.** Chrome, Edge, Brave and the other Chromium browsers, Firefox with its
  profiles and containers: Browser Torero discovers them, shows each profile under its own name with the
  account signed in to it, and notices when you add or rename one. Profiles you rarely use stay hidden,
  one click away under the picker's More button.
- **Links arrive clean.** Tracking parameters are stripped with the ClearURLs rules, and short links can
  be expanded before they are routed.

## Install

Download the MSI from the [latest release](https://github.com/coezbek/browsertorero/releases/latest) and
run it; it installs per user and needs no administrator rights. Then make Browser Torero your default
browser in the Windows settings. It runs quietly in the background from then on, with an optional tray
icon for the settings.

Browser Torero installs over Browser Tamer and keeps its configuration (`%APPDATA%\Browser Tamer`) and
its default-browser registration, so an existing setup carries over unchanged.

## Command line

- `bt.exe <url>` routes a link, `bt.exe pick <url>` always shows the picker.
- `bt.exe` opens the settings.
- `bt.exe --background` starts the background instance, `bt.exe --exit` stops it.
- `bt.exe browser list | get default | set default <browser>.<profile>` works from a console.

## Where it comes from

Browser Torero is a fork of [Browser Tamer](https://www.aloneguid.uk/projects/bt/) by Ivan G, under the
same Apache 2.0 licence. The routing, the rules, the browser discovery and the link cleanup are his work,
and his manual remains the best guide to rules and scripting.

Ivan has since withdrawn Browser Tamer from GitHub; he does not want AI tools used on his work. This fork
was started when Ivan did not want to even look at a fix for Ctrl+Clicks that sometimes opened a link only
in the background, in particular on Windows 11. Since then the UI has been substantially revamped and the
project has moved to plain Win32.

What the fork changed:

- **Native Win32.** Picker, toast and settings are plain Win32 windows; ImGui and DirectX are gone, and
  the build targets Windows only.
- **Much faster.** The picker used to take 160 to 300 ms to appear and now takes about 35 ms, measured
  from launching `bt.exe` to the picker on screen on the same machine. Browser Torero stays resident, so
  a click only hands over the link.
- **Reliable focus.** The picker comes to the front even while a modifier key is held or the app you
  clicked in holds on to the focus, and the browser a link opens in comes to the front instead of only
  flashing in the taskbar.

The [release notes](release-notes.md#700) list every change.

## Building

Releases are built on GitHub Actions with MSVC and vcpkg, which also produce the MSI. For quick local
work, `scripts/zig` cross-compiles `bt.exe` and the unit tests from Linux or WSL with Zig:

```sh
scripts/zig/fetch-deps.sh               # once: third-party sources at the pinned versions
make -f scripts/zig/Makefile -j         # out/zig/bt.exe and out/zig/test1.exe
make -f scripts/zig/Makefile test       # run the unit tests (WSL can start the .exe)
```
