# Nixie iOS — Xcode Setup Guide

## Requirements
- Xcode 26 (or latest beta supporting iOS 26 SDK)
- macOS Sequoia or later
- An Apple Developer account (free or paid)

---

## Step 1 — Create New Xcode Project

1. Open Xcode → **File → New → Project**
2. Choose **iOS → App**
3. Configure:
   - **Product Name:** `Nixie`
   - **Team:** Your developer team
   - **Organization Identifier:** `com.nixieduck` (or your preferred reverse domain)
   - **Bundle Identifier:** `com.nixieduck.nixie`
   - **Interface:** SwiftUI
   - **Language:** Swift
   - **Storage:** None (we use SwiftData directly)
   - **Include Tests:** Optional
4. Save to: `/Users/YourName/Developer/nixie-ios/`

---

## Step 2 — Remove Default Files

Delete the auto-generated files Xcode creates:
- `ContentView.swift`
- `NixieApp.swift` (we have our own)
- Any generated test files you don't need

---

## Step 3 — Import Source Files

Drag the entire `Nixie/` folder from this repo into the Xcode project navigator.

When prompted:
- ✅ **Copy items if needed** — YES
- ✅ **Create groups** — YES
- ✅ **Add to target: Nixie** — YES

Your project should have these groups:
```
Nixie/
├── NixieApp.swift
├── Theme/
├── Models/
├── Services/
├── ViewModels/
├── Views/
│   ├── Sidebar/
│   ├── Dashboard/
│   ├── Chat/
│   ├── Home/
│   ├── Terminal/
│   ├── Status/
│   ├── Settings/
│   └── Components/
├── Utilities/
└── Resources/
```

---

## Step 4 — Configure Info.plist

1. In project settings → select the **Nixie** target → **Info** tab
2. Verify these keys exist (they're in the provided `Info.plist`):
   - `NSMicrophoneUsageDescription`
   - `NSSpeechRecognitionUsageDescription`
   - `NSLocalNetworkUsageDescription`
   - `UIBackgroundModes` → `audio`
   - `NSAppTransportSecurity` → `NSAllowsArbitraryLoads: YES`

---

## Step 5 — Set Deployment Target

1. Select the **Nixie** target → **General** tab
2. Set **Minimum Deployments** to **iOS 17.0** (SwiftData + @Observable require iOS 17)
3. If targeting iOS 26 beta: set to **iOS 18.0** or the current SDK minimum

---

## Step 6 — Add SwiftTerm (SSH Terminal — Optional)

For full SSH terminal emulation in the Terminal → SSH tab:

1. **File → Add Package Dependencies**
2. Enter URL: `https://github.com/migueldeicaza/SwiftTerm`
3. Choose: **Up to Next Major Version** from `1.0.0`
4. Add to target: **Nixie**

Then in `SSHTab.swift`, uncomment the SwiftTerm implementation section.

---

## Step 7 — Build & Run

1. Select your device or simulator (iPhone 15 Pro recommended)
2. **Cmd+R** to build and run
3. On first launch, approve microphone and speech recognition permissions

---

## Step 8 — Configure Settings

On first launch, navigate to **Settings** and configure:

**Connection:**
- Base URL: `http://<your-tailscale-ip>:42617`
- Bearer Token: your ZeroClaw token (from `.env`)

**SSH:**
- Host: your WSL2 host (Tailscale IP or local IP)
- Port: `22`
- Username: `nixieduck`

---

## Build Errors Checklist

| Error | Fix |
|-------|-----|
| `Cannot find type 'ConnectionMonitor'` | Ensure all files are added to the target |
| `Module 'SwiftData' not found` | Deployment target must be iOS 17+ |
| `@Observable not found` | Deployment target must be iOS 17+ |
| `Missing 'audio' background mode` | Check Info.plist UIBackgroundModes |
| `SwiftTerm not found` | Add SwiftTerm via SPM (Step 6) |

---

## Wake Word Testing

1. Run on a **physical device** (on-device speech recognition not available in Simulator)
2. Say **"Nixie"** clearly
3. The orb should transition to Listening state with haptic feedback
4. Speak your command — Nixie responds after ~1.5s silence

---

## Architecture Notes

- All sensitive credentials (Bearer token, SSH password) are stored in **iOS Keychain**
- Chat history is persisted via **SwiftData** — survives app restarts
- The app follows **system color scheme** — no manual dark/light toggle
- Wake word detection runs as a **background audio session** — works from any page
