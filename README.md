# Nexus AI

**Autonomous Multi-Agent Android Workspace** — powered by the **Antigravity AI Engine**.

Built with Flutter (strictly **Light Theme** edition) featuring smooth `24px` rounded cards, soft Indigo/Lavender gradients (`#6366F1` → `#8B5CF6`), Hindi & English Text-to-Speech, Speech-to-Text voice commands, an integrated Code Terminal & File Viewer, Dev Stack Connectors, and a persistent Memory Bank.

## Download APK

Pre-built universal release APKs are published automatically via GitHub Actions on every push to `main`:

- **Latest Release:** Download **`Nexus-AI-release.apk`** from the [GitHub Releases](https://github.com/lyfarhan823/nexus-ai-app/releases/latest) page.

## Core Screens

1. **Auth & Onboarding:** Nexus AI gradient `N` branding, Google/GitHub/Email sign-in, and the dedicated **Connect Antigravity Engine** configuration sheet.
2. **Main AI Chat & Agent Workspace:** Model/agent switcher, live agent execution cards with `[View Terminal]`, **Copy** and prominent **Read Aloud (TTS)** audio player bar with animated waveform under every AI response, multi-attachment picker (Photo/Camera, PDF/Document, Code files), and live **Mic (Speech-to-Text)** voice commands.
3. **Navigation Side Drawer:** Gradient `+ New Chat` button, conversation search, recent chat list, quick screen links, and pinned `Sync: Antigravity Hub (Connected)` status footer.
4. **Code Terminal & File Viewer:** Tabbed `Terminal (>_)` and `File Explorer` views with a light-themed monospace console and mobile shortcut chip bar (`Tab`, `Ctrl+C`, `git push`, `ls`, `cd`, `↑`, `↓`).
5. **Plugins & Connectors Hub:** Searchable marketplace with category filter chips (`All`, `Code`, `Deploy`, `Database`, `Custom`), pre-listed **GitHub**, **Vercel**, **Render**, and **Heroku** cards, plus **`+ Add Custom Connector`** for custom API keys, Webhook URLs, and MCP Server endpoints.
6. **Memories & Voice Settings:** Toggleable, editable, and deletable Memory Bank cards alongside Hindi/English TTS language selection, Male/Female voice picker, Speech Speed slider (`0.8x`–`2.0x`), Wake-word preference, and a **Listen Sample** button.

## Architecture

```text
lib/
├── main.dart                         # App entrypoint, light theme, auth gate & shell
├── theme/app_theme.dart              # Strictly Light Theme colors, radii, shadows & typography
├── models/app_models.dart            # Domain models & JSON serialization
├── services/
│   ├── antigravity_service.dart      # Dedicated Antigravity API/agent client + sandbox fallback
│   ├── storage_service.dart          # SharedPreferences local persistence
│   ├── tts_service.dart              # flutter_tts wrapper (Hindi & English)
│   ├── stt_service.dart              # speech_to_text + mic permission wrapper
│   └── attachment_service.dart       # image_picker & file_picker wrapper
├── state/nexus_provider.dart         # ChangeNotifier reactive state controller
├── widgets/                          # Reusable Nexus logo, waveform, TTS bar, drawer & sheets
└── screens/                          # All 6 core screens + Account & Settings
```

## Plugging in a Live Antigravity Endpoint

Open **Connect Antigravity Engine** from the Auth screen or **Account & Settings**, toggle off **Sandbox / Demo Session**, and enter:
- **Endpoint URL:** Your Antigravity agent HTTP endpoint (`POST`)
- **API Key / Session Token:** Sent as `Authorization: Bearer <token>`
- **Session ID:** Active agent session identifier

All settings, API keys, connectors, chats, and memories persist locally on-device using `shared_preferences`.

## Local Development

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release
```

## CI/CD

[`.github/workflows/build-apk.yml`](.github/workflows/build-apk.yml) runs on push to `main`, version tags (`v*`), and manual `workflow_dispatch`:
1. Sets up Java 17 and stable Flutter.
2. Runs `flutter pub get`, `flutter analyze`, and `flutter test`.
3. Builds `flutter build apk --release` and renames it to `Nexus-AI-release.apk`.
4. Uploads the APK as a workflow artifact and publishes/updates the GitHub Release.
