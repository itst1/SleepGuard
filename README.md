# SleepGuard

**Keep your MacBook awake with the lid closed** — a tiny, free menu bar app.

[日本語](README.ja.md)

<img src="docs/screenshot-en.png" width="340" alt="SleepGuard menu">

Most "keep awake" apps (Caffeine, KeepingYouAwake, …) only prevent sleep while the lid is open.
SleepGuard flips macOS's own `pmset disablesleep` switch, so your Mac keeps running **with the lid closed — no external display, keyboard or charger required.**

## Features

- Pick a duration from the menu bar: **30 min / 1 h / 2 h / 4 h / 8 h / indefinitely**
- Automatically goes back to normal when the time is up (or choose **Turn off** at any time)
- The icon turns into ☕ and shows the remaining time while active
- Shows battery level and warns you when you are not on power
- Launch at login
- Universal binary (Apple silicon & Intel), macOS 13 Ventura or later
- English / Japanese UI

## Install

1. Download `SleepGuard.zip` from the [latest release](https://github.com/itst1/SleepGuard/releases/latest) and unzip it.
2. Move `SleepGuard.app` to `/Applications`.
3. The app is not notarized by Apple, so macOS blocks it the first time. Either
   - open **System Settings → Privacy & Security** and click **Open Anyway**, or
   - run once in Terminal:
     ```bash
     xattr -dr com.apple.quarantine /Applications/SleepGuard.app
     ```

You will be asked for your password each time you switch, because changing the sleep setting requires administrator rights.

## Build from source

Requires the Xcode Command Line Tools (`xcode-select --install`).

```bash
git clone https://github.com/itst1/SleepGuard.git
cd SleepGuard
./build.sh            # creates ~/Applications/SleepGuard.app
```

## How it works

| Action | Command run as administrator |
|---|---|
| Start | `pmset -a disablesleep 1`, then a background timer runs `pmset -a disablesleep 0` after the chosen time |
| Turn off | stops the timer and runs `pmset -a disablesleep 0` |

The helper script is [`sleepguard.sh`](sleepguard.sh); the app itself is a single file, [`main.swift`](main.swift).

## Notes

- A closed MacBook gets warm. Don't put it in a bag while it is running.
- If you restart before the timer ends, the timer is lost. Choose **Turn off**, or run `sudo pmset -a disablesleep 0`.

## License

[MIT](LICENSE)
