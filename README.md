# Nexa Buddy — Companion App (Flutter)

Companion mobile application UI for **Nexa Buddy**, an AI desk companion designed to protect deep work, manage schedules & Auto-Shield modes, handle meeting recordings/transcripts, and review AI-suggested replies.

Supported platforms: **Android**, **iOS**, and **Web** (preview).

## Screens Included
- **Onboarding**
  - Launch Screen (1080p looping Veo wake-up video + editorial typography + curved CTA)
  - Connect Device (sunlit desk background + animated discovery waves + QR/Bluetooth options)
  - Permissions Required (Bluetooth prompt sheet with privacy note)
- **Main App (Floating Notched Navigation Bar)**
  - **Home** — Today's Progress ring, Focus Modes, Active Session, Quick Actions, AI Replies, Tasks, Latest Meeting Note, Weekly Focus chart
  - **Session** — Focus / Strict / Meeting modes, live countdown timer, Snooze Lock, Allowed Apps rules, Emergency Bypass, Focus Settings, Group Focus, Session History
  - **AI Agent** *(center floating Buddy logo button)* — Draft Replies (WhatsApp/Gmail with Edit/Reject/Approve), Meeting Recordings (play/rename/export/delete), Transcripts (AI Summary, Action Items, Key Decisions, editable transcript)
  - **Itinerary** — Focus Schedule timeline, day selector strip, Calendar Sync, Add Focus Slot, Auto-Shield & Strict filters
  - **Device Hub** — Wi-Fi setup, Find My Phone, Firmware Update check, Permissions & Unpair

## Project Structure

```text
assets/
├── branding/                  # App logo mark & wordmark
├── images/
│   ├── onboarding/            # Onboarding portrait backgrounds
│   └── products/              # Hardware product & lifestyle renders
└── videos/                    # Launch screen video

lib/
├── main.dart
├── core/
│   └── theme/
│       └── buddy_theme.dart   # Colors, typography & centralized asset paths
└── features/
    ├── onboarding/screens/    # Launch, Connect Device, Permissions
    ├── shell/main_shell.dart  # Floating notched navigation bar
    ├── home/screens/          # Home Command Center
    ├── focus/screens/         # Focus Session & History
    ├── ai_agent/screens/      # Replies, Recordings & Transcripts
    ├── itinerary/screens/     # Focus Schedule & Auto-Shield
    └── device/widgets/        # Device Hub & Wi-Fi configuration sheet
```

## Getting Started

```bash
flutter pub get
flutter run
```

For web preview:

```bash
flutter run -d chrome
```

## Verification

```bash
flutter analyze
flutter test
```
