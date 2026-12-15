# Quick Chat

Quick Chat is a menu-bar app for macOS that opens chatgpt.com in a 420 by 560 floating panel. Press Option+Space anywhere on your Mac, ask a question, and return to the app you were using.

<p align="center">
  <a href="#quick-start" title="Jump to installation and first run"><img src="docs/assets/hero.svg" width="92%" alt="Quick Chat workflow: press Option+Space, open a floating chat, continue where you left off"></a>
</p>

<p align="center">
  <a href="#quick-start" title="Jump to quick start">Quick start</a>
  · <a href="#how-it-works" title="Read the application flow">How it works</a>
  · <a href="#features" title="Explore the features">Features</a>
  · <a href="#install" title="Install Quick Chat">Install</a>
  · <a href="#project-page" title="Open the local project page source">Project page</a>
  · <a href="#license" title="Read the MIT license">License</a>
</p>

Both features start off. Your choices are saved in macOS preferences.

## Quick start

Requirements: macOS 14 or later. The app is a universal build for Apple silicon and Intel.

### Download

1. Download the latest `Quick-Chat-<version>.zip` and matching `.sha256` file from [GitHub Releases](https://github.com/shuaibird/Quick-Chat/releases/latest).
2. Move `Quick Chat.app` to `/Applications`.
3. Open it once. If macOS blocks it, approve it in System Settings under Privacy & Security.
4. Click the menu-bar icon and turn on **Quick Chat**.
5. Press Option+Space to open or close the panel.

Verify a download:

```sh
cd ~/Downloads
shasum -a 256 -c Quick-Chat-<version>.zip.sha256
```

For assistant-guided installation, read [INSTALL.md](INSTALL.md).

### Build from source

Requirements: macOS 14 or later and Swift 6.0 or later. Xcode 16 or later is recommended.

```sh
git clone https://github.com/shuaibird/Quick-Chat.git
cd Quick-Chat
make
make run
```

Other Make targets:

```sh
make install
make install PREFIX=~/Applications
make uninstall
make clean
```

Build options:

```sh
CODESIGN_IDENTITY=- make
UNIVERSAL=1 make
VERSION=1.2.3 make
BUNDLE_ID=dev.example.quickchat make
```

Test keymap handling using temporary files:

```sh
QUICKCHAT_SELFTEST=keymap .build/debug/QuickChat
```

## How it works

<p align="center">
  <a href="Sources/QuickChat/Features/QuickChat/QuickChatFeature.swift" title="Read the global shortcut feature"><img src="docs/assets/workflow.svg" width="92%" alt="Quick Chat application flow"></a>
</p>

<details open>
<summary>Open and close the chat</summary>

The global shortcut is Option+Space by default. The shortcut is registered when **Quick Chat** is enabled and removed when it is disabled.

Press the shortcut, Escape, Command+W, or the close button to hide the panel. The panel stays floating and does not hide when another app is selected.

</details>

<details>
<summary>Keep the web chat focused</summary>

The app loads `https://chatgpt.com/` in a `WKWebView`, applies a compact layout, and focuses the composer. The default page zoom is 100 percent. The zoom range is 65 to 175 percent.

The visible frame, zoom, reset-size shortcut, and maximize shortcut are saved locally. Reopening the panel restores the previous conversation.

</details>

<details>
<summary>Coordinate with the ChatGPT app</summary>

Quick Chat reads `~/.codex/keybindings.json`, or `$CODEX_HOME/keybindings.json`. If its shortcut conflicts with Show Mini, it temporarily writes:

```json
{"command":"openAvatarOverlay","key":null}
```

ChatGPT reads keymap changes only after a restart. Quick Chat offers a restart but never performs it without confirmation. It restores the previous entry when disabled or when the app quits.

If the keymap is invalid JSON, Quick Chat leaves it alone.

</details>

## Features

<p align="center">
  <a href="Sources/QuickChat/Features/QuickChat/" title="Explore the floating chat implementation"><img src="docs/assets/card-chat.svg" width="31%" alt="Floating chat feature card"></a>
  <a href="Sources/QuickChat/Features/QuickChat/Shortcut.swift" title="Read the shortcut implementation"><img src="docs/assets/card-shortcut.svg" width="31%" alt="Shortcut control feature card"></a>
  <a href="Sources/QuickChat/Features/ShowMini/" title="Explore Show Mini coordination"><img src="docs/assets/card-mini.svg" width="31%" alt="Show Mini coordination feature card"></a>
</p>

### Floating chat

- 420 by 560 default size
- Resizable and movable panel
- Size and position remembered
- Command+F maximizes or restores
- Command+O resets the size
- Command+[ and Command+] go back and forward
- Shift+Command+O starts a new chat
- Zoom, reset zoom, and sign-out actions

### Shortcut control

- Option+Space is the default global shortcut
- The shortcut recorder accepts Command, Control, or Option combinations
- Function keys F1 through F20 are valid
- Escape cancels shortcut recording
- Reset window size defaults to Command+O
- Maximize and restore defaults to Command+F

### Show Mini coordination

- The feature is available only when the ChatGPT app is installed
- Quick Chat can free a conflicting Show Mini shortcut
- Disable Show Mini Shortcut can unbind Show Mini independently
- The original keymap entry is restored on disable or quit
- ChatGPT must restart before it reads a keymap change

<details>
<summary>Keyboard shortcuts from chatgpt.com</summary>

The panel also accepts shortcuts implemented by the website:

- Command+K: switch chat
- Shift+Command+O: new chat
- Shift+Command+S: toggle sidebar
- Command+U: attach files
- Shift+Command+Delete: delete chat
- Command+/: show keyboard shortcuts

</details>

<details>
<summary>Project structure</summary>

- `Sources/QuickChat/App/`: menu-bar application setup
- `Sources/QuickChat/Core/`: feature lifecycle and keymap helpers
- `Sources/QuickChat/Features/QuickChat/`: panel, shortcut, and web view
- `Sources/QuickChat/Features/ShowMini/`: Show Mini keymap coordination
- `scripts/`: app assembly and icon scripts
- `Resources/`: application icon assets
- `docs/`: project page and README graphics

</details>

## Build and run

<p align="center">
  <a href="Makefile" title="Read the Makefile"><img src="docs/assets/terminal.svg" width="92%" alt="Real build and run commands"></a>
</p>

```sh
make
make run
make install
make uninstall
make clean
```

Release builds use `scripts/build-app.sh`. It assembles the Swift executable, creates `Info.plist`, applies entitlements, and signs the app.

## Install

`INSTALL.md` contains an assistant-ready installation guide for downloaded releases and source builds.

Keep these details when removing or updating the app:

```sh
tccutil reset Microphone dev.shuaibird.quickchat
tccutil reset Camera dev.shuaibird.quickchat
defaults delete dev.shuaibird.quickchat
rm -rf "$HOME/Library/Application Support/ChatGPTCompanion"
```

## Privacy and permissions

Quick Chat has no servers, analytics, or telemetry. It opens chatgpt.com and sign-in providers inside the app. The sign-in session is stored locally in the web data store.

No Accessibility or Automation permission is requested. macOS may ask for Microphone access for voice input and Camera access for photo or video features.

Downloads are saved to `~/Downloads`. The app changes only the ChatGPT keymap file described above.

## Limitations

- Quick Chat is a web wrapper. Sign-in, passkeys, security keys, and the exact web interface depend on chatgpt.com.
- Google sign-in can depend on its Safari or embedded-browser checks.
- The app cannot guarantee rendering or behavior after chatgpt.com changes.
- Show Mini coordination uses the undocumented `openAvatarOverlay` command id.
- Release builds are ad-hoc signed and are not notarized, so macOS may warn on first launch.
- Microphone and camera grants may be requested again after an ad-hoc rebuild or update.

## Project page

The self-contained project page is at [docs/index.html](docs/index.html). Serve it locally:

```sh
python3 -m http.server 8000 --directory docs
```

Open `http://localhost:8000/`.

## License

[MIT](LICENSE)
