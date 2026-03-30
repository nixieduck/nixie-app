# Nixie iOS App

Private AI home assistant for iPhone. Replaces Terminus and the HA companion app for voice/chat. Dark liquid glass theme, orange organic blob visualizer, VAD voice that auto-sends.

---

## Requirements

- Mac with Xcode 15+
- iPhone running iOS 17+
- Home Assistant running at `192.168.1.102:8123`
- SSH enabled on your server (`sudo service ssh start` on WSL2)

---

## Xcode Setup

### 1. Create the Project

1. Open Xcode → **File → New → Project**
2. Choose **iOS → App**
3. Settings:
   - Product Name: `Nixie`
   - Bundle ID: `com.yourname.nixie`
   - Interface: **SwiftUI**
   - Language: **Swift**
   - Uncheck "Include Tests" (optional)
4. Save to `~/nixie-ios/`

### 2. Replace Source Files

Delete the auto-generated `ContentView.swift` and `NixieApp.swift`, then drag in all files from `~/nixie-ios/Nixie/`:

```
Nixie/
├── NixieApp.swift
├── AppState.swift
├── ContentView.swift
├── Models/Message.swift
├── Views/SidebarView.swift
├── Views/ChatVoiceView.swift
├── Views/TerminalView.swift
├── Views/DashboardView.swift
├── Views/SettingsView.swift
├── Components/AudioVisualizerView.swift
├── Components/GlassComponents.swift
├── Services/AudioService.swift
└── Services/NixieService.swift
```

Make sure **"Add to target: Nixie"** is checked for all files.

### 3. Add Info.plist Entries

In Xcode, click your project → target **Nixie** → **Info** tab. Add these keys:

| Key | Value |
|---|---|
| Privacy - Microphone Usage Description | `Nixie needs the microphone to hear your voice commands.` |
| Privacy - Speech Recognition Usage Description | `Nixie uses speech recognition to understand what you say.` |
| Privacy - Local Network Usage Description | `Nixie connects to your local Home Assistant server.` |
| App Transport Security Settings → Allow Arbitrary Loads | `YES` |

Or replace the existing `Info.plist` with the one in `Nixie/Resources/Info.plist`.

### 4. Add Swift Packages (for SSH Terminal)

In Xcode → **File → Add Package Dependencies**:

| Package | URL | Version |
|---|---|---|
| SwiftTerm | `https://github.com/migueldeicaza/SwiftTerm` | Up to next major (1.0) |
| Citadel | `https://github.com/orlandos-nl/Citadel` | Up to next major |

After adding: uncomment the SSH integration code at the bottom of `TerminalView.swift`.

> **Note:** The app works without these packages — the Terminal tab shows a connect screen with a "connected" confirmation. The full terminal emulator requires the packages above.

### 5. Build & Run

Select your iPhone as the target device and press **⌘R**.

---

## First Launch

1. Open **Settings** tab (sidebar → Settings)
2. Enter your **HA host** (default: `192.168.1.102`) and **port** (`8123`)
3. Paste your **HA Long-Lived Access Token**:
   - In HA web UI → click your profile (bottom left)
   - Scroll to **Long-Lived Access Tokens**
   - Create → copy → paste in the app
4. Enter your **SSH username and password**
5. Tap **Test HA Connection** to verify

---

## Voice Usage

1. Tap the orange microphone button
2. Speak naturally — Nixie listens in real time
3. **Stop talking** — Nixie auto-detects silence (1.8s) and sends
4. Nixie responds with Piper TTS (falls back to iOS voice if HA TTS is unavailable)

No second tap needed.

---

## SSH Terminal

Make sure SSH is running on your server:

```bash
# WSL2
sudo service ssh start

# Or add to startup:
echo "sudo service ssh start" >> ~/.bashrc
```

For the best terminal experience, add the SwiftTerm + Citadel packages (step 4 above).

---

## Enable SSH on WSL2 (Windows)

```powershell
# In Windows PowerShell (as admin) - forward port 22 from Windows to WSL2
netsh interface portproxy add v4tov4 listenport=22 listenaddress=0.0.0.0 connectport=22 connectaddress=192.168.100.85
netsh advfirewall firewall add rule name="WSL2 SSH" dir=in action=allow protocol=TCP localport=22
```

Then connect via `192.168.1.102:22` (Windows IP).

---

## Architecture

```
ContentView
├── SidebarView          ← slide-in nav drawer
└── MainTabView
    ├── ChatVoiceViewWrapper
    │   ├── AudioVisualizerView   ← organic orange blobs (Canvas + TimelineView)
    │   ├── MessageBubble         ← glass (Nixie) / orange gradient (user)
    │   └── NixieButton           ← mic with glow
    ├── TerminalView      ← SSH via SwiftTerm + Citadel
    ├── DashboardView     ← WKWebView → HA
    └── SettingsView

Services
├── AudioService          ← AVAudioEngine + SFSpeechRecognizer + VAD
└── NixieService          ← HA Conversation API + HA Piper TTS + AVPlayer
```

---

## Troubleshooting

**"No HA token configured"** — Go to Settings, paste your HA token.

**Voice not working in simulator** — Microphone only works on a real iPhone.

**HA connection fails** — Check that your phone and server are on the same WiFi. Verify the IP and port in Settings.

**TTS sounds like iOS default voice** — This means HA TTS failed (Piper not running or wrong platform name). Check that your Piper container is up: `docker ps | grep piper`.

**SSH connects but terminal is blank** — Add the SwiftTerm + Citadel packages and uncomment the integration code in `TerminalView.swift`.
