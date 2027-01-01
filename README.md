# Autism Support

Capstone project: an iOS application for children with autism and their families, built with Flutter.
One application works in two modes. A family can switch between them on one phone, or give the
child a phone of their own.

The application opens in English; Turkish can be chosen on the first screen or in the settings.
Code comments, test names and commit messages are written in Turkish.

## Features

**Parent mode** — bottom menu: Home · Location · Walkie · Settings

| Feature | Description |
| --- | --- |
| Login and Face ID | Log in once with a password, then Face ID is enough. Without Face ID a PIN is used. The parent area locks again after 2 minutes in the background or when the phone changes mode. Logging out removes the child pairing stored on the phone. |
| Connecting the child's phone | "Pair device" gives a code that is valid for 10 minutes and works once. When the child's phone enters it, both screens show the same number and the parent approves. A connected phone can be removed in the same place. |
| Live status | Which section the child is in, when the child was last seen, and the stars earned |
| Switch to child mode | A switch on the home page: the phone goes to child mode and the parent area locks |
| Call for help | When the child presses "Help", the parent gets a notification and a large alert. "I saw it, I'm coming" appears on every child screen as "Your family is coming". If the child cancels, the alert closes and says that Help was pressed by mistake. |
| Help notifications | On first login the reason is explained and permission is requested. While notifications are off, a warning card stays on the home page. |
| Help number | Entered on the home page or in the settings. If a call for help cannot be sent without internet, or stays unanswered for 1 minute, the button "Call my family" on the child's screen dials this number. |
| Walkie | Live push-to-talk (WebRTC): parent and child hold the button and talk while both are on the Walkie screen. If no connection is made within 20 seconds, the screen says so and keeps trying. The parent is notified when the child arrives; the child sees "Your family is on the walkie" when the parent is there. |
| Location | Apple map inside the application: the child's position and address, updated live while the parent is looking; step-by-step directions by car or on foot; saved places such as home or school with notices on leaving and arriving; an optional lock for games, videos and chat while the child is outside; recent movements |
| Child profile | Name, age, picture and interests can be edited later. About 170 interests can be scrolled or searched, and missing ones can be typed in. The game "Find the Same" uses these pictures. |
| Forms | Invalid characters cannot be typed (name, phone, email, schedule title). Save is active only after a change, and leaving with unsaved changes asks first. |
| Limits, schedule, reports | Screen time (only Games, Videos and Let's Talk count, separately for each child), allowed hours, open sections, difficulty and "Sounds" (Cloudy, instructions and videos become silent, Cards still speak); a picture-based daily schedule; a 7-day report with a feelings diary |

**Child mode** — the **Help** button is in the same place on every screen

| Section | Description |
| --- | --- |
| How do you feel today? | Cloudy, the cloud character, asks on the home screen. The chosen feeling starts the conversation and is added to the parent's report. |
| Let's Talk (Cloudy) | A companion with a slow, soft voice; picture answers for children who do not speak; breathing together |
| Games | Find the Same, Colours, Feelings, Let's Count, In Order, Memory. A wrong answer has no penalty. |
| Videos | Five educational videos: washing hands, brushing teeth, feelings, breathing, greeting |
| My Day, Cards, Walkie | Visual schedule, communication cards (AAC), live push-to-talk with the family |
| Calm (Cloudy) | Cloudy starts to talk, listens to the child and continues according to the answer: breathing, three stories that change with the child's choices, finding colours, animals, counting. The light around Cloudy moves while speaking and grows with the child's voice while listening. If the child stays silent, Cloudy tells a story and then only breathes. Touching Cloudy stops the voice at once. When opened from Help, it keeps the child company until the family arrives. |
| Closed section | Cloudy does not suggest a section that the parent has closed, and it cannot be opened by its address either. Even when Walkie is closed, it opens from Help and when the family calls. |
| Break screen | Shown when the time is used up or outside the allowed hours. My Day, Cards, Walkie, Calm and Help stay open here. |
| Help | Without internet the call waits on the phone and is sent by itself when the connection returns. Opening Help again within 5 minutes does not send a second alarm. |
| Parent | A small button that leads back to parent mode: with Face ID on the parent's phone, with the exit PIN chosen during setup on the child's own phone |

## Running the application

```bash
flutter pub get
flutter run                                   # demo data, no setup needed
flutter run --dart-define=BACKEND=firebase    # the real Firebase project (otizm-destek)
flutter test
```

> **Target platform:** only **iOS** for now. Development and checks are done on the iPhone simulator.
> The `android/` and `web/` folders are kept for later and are not maintained.

In VS Code the same two options are in the **Run and Debug** menu:
"Autism Support (Firebase)" and "Autism Support (Demo data)".

In demo mode the application starts with the same sample data every time:

| | |
| --- | --- |
| Parent login | `demo@otizm.app` / `123456` |
| Pairing code for the child's phone | `123456` |
| Parent PIN | There is no ready-made PIN: you choose one after the first login on the phone |

**Face ID on the simulator:** choose **Features → Face ID → Enrolled** in the simulator menu. When
the application asks for Face ID, confirm with **Features → Face ID → Matching Face**
(**Non-matching Face** shows a failed attempt).

**Screen tour:** takes a picture of every screen on the simulator

```bash
flutter drive --driver=test_driver/integration_test.dart \
  --target=integration_test/screenshot_tour_test.dart -d <simulator-id>
```

The pictures are saved in `build/screenshots/`. `flutter drive` removes the application from the
simulator when it finishes; add `--keep-app-running` to keep it.

## Project structure

The code is divided into two main folders. One rule holds: **the backend never imports the frontend.**

```
otizm_destek/
├── lib/
│   ├── main.dart            Entry point
│   ├── backend/             Data and business logic, no interface code
│   └── frontend/            Screens and appearance; reaches data through backend/state
├── test/
│   ├── backend/             Tests of the business rules
│   └── frontend/            Tests of the application flow
├── firebase/                Firestore security rules and indexes
├── firebase.json            Firebase CLI configuration
└── android/ ios/ ...        Platform files (generated by Flutter)
```

### `lib/backend/` — data and business logic

```
backend/
├── config/          AppConfig: demo or Firebase, length of PIN and code
├── content/         Content shipped with the application (videos, cards, interests, calming scenes)
├── models/          ParentUser, ChildProfile, ChildStatus, VoiceMessage, EmergencyAlert, ...
├── repositories/    Abstract contracts and the choice of implementation
├── mock/            In-memory demo implementation
├── firebase/        Firebase Auth and Firestore implementation
├── local/           Settings of this phone only (pairing, Face ID preference, time, language)
├── state/           Riverpod: session, parent lock, mode switch, location reporting, live data streams
├── logic/           Pure rules (tested):
│   ├── companion_brain.dart   Let's Talk: conversation rules and the breathing exercise
│   ├── calm_guide.dart        Calm: moves between prepared scenes according to the answer
│   ├── child_words.dart       Word recognition shared by both
│   ├── games/                 Rules of the 6 games
│   ├── screen_time_policy.dart, help_call_policy.dart, place_tracker.dart, report_summary.dart, ...
├── services/        Device services (interface, device implementation, test fake):
│                    Face ID, calm speech output, speech recognition, recording and playback,
│                    live walkie (WebRTC), notifications, location, telephone calls
└── utils/           Error type, id generator, safe reading of records
```

### `lib/frontend/` — screens and appearance

```
frontend/
├── app.dart, router.dart, routes.dart
├── theme/           Colours, parent and child themes, sizes
├── widgets/         Components shared by both modes (exported by widgets.dart), walkie, voice message
├── utils/           Formatting of time and distance, opening spoken directions
└── screens/
    ├── entry/       Child or parent (first screen), login, sign-up, password reset, pairing
    ├── parent/      Shell (bottom menu), lock, walkie, reports, limits, schedule
    │   ├── child_form/   Adding a child, editing the profile, interests
    │   ├── home/         Home page
    │   ├── location/     Location tab, saved places, directions
    │   ├── settings/     Settings, "Update my details" and its forms
    │   └── widgets/      Parts used by several screens (help alert, listeners, pairing, ...)
    └── child/       Shell (theme, time, Help bar), home screen and the sections
        ├── calm/         Calm: the talking and listening Cloudy and its light
        ├── companion/    Conversation with Cloudy
        ├── games/        List of games and 3 game views (choice, order, memory)
        └── widgets/      Child interface kit (ChildPage, ChildDock, ChildButton, ...)

tools/videos/        Script that produces the educational videos
integration_test/    Screen tour and walkie test on the simulator
```

In the code Cloudy is called `Bulut`, the Turkish word for cloud.

### How the layers work together

```
Screen (frontend/screens)
   │  ref.watch(...) / ref.read(...)
   ▼
State (backend/state)            ← session, mode, pairing, live data streams
   │
   ▼
Repository contract (backend/repositories)
   │
   ├── backend/mock       (default)
   └── backend/firebase   (--dart-define=BACKEND=firebase)
```

Screens never touch Firebase directly: they read live data from the providers in `backend/state`
and write changes through a repository contract. Only
[repository_providers.dart](lib/backend/repositories/repository_providers.dart) decides which data
layer is used, so the tests and the demo run without Firebase.

### Texts and languages

New texts are written in both languages from the start: [app_tr.arb](lib/l10n/app_tr.arb) (template)
and [app_en.arb](lib/l10n/app_en.arb). Run `flutter gen-l10n` after adding a text.

- On screens use `context.strings.cancel`; in `initState`, in listeners and outside screens use `ref.read(stringsProvider).cancel`
- The language is kept in `languageProvider` in [language.dart](lib/backend/local/language.dart); Cloudy's voice and hearing follow it
- `language_test.dart` checks that every text exists in both languages

The chosen language stays on that phone. Some content is kept in two languages outside the ARB
files: the calming scenes (`calm_scenes_tr/en.dart`), the words used to understand the child
(`child_words_tr/en.dart`), the videos (`assets/videos/tr`, `en`) and the permission texts of the
iPhone (`Info.plist`, `tr.lproj/InfoPlist.strings`). `english_test.dart` opens the screens in English
and fails if Turkish text remains. Most other tests use the Turkish texts.

### Navigation

Every time it opens, the application asks who is using it; the choice is not stored. The child enters
directly: through pairing on their own phone, or through the open session on the parent's phone. After
logging in once, the parent needs only Face ID or the PIN; on the child's own phone only the PIN is
accepted. [router.dart](lib/frontend/router.dart) decides where the user may be:

| Choice | Condition | Destination |
| --- | --- | --- |
| None yet (every start) | | `/welcome` |
| Parent | Not logged in | `/login`: email and password, phone and SMS code, sign-up, password reset |
| Parent | Logged in, locked | `/parent-lock` (Face ID or PIN; without either, log in again while the session stays open) |
| Parent | Unlocked | `/parent`, `/parent/location`, `/parent/walkie`, `/parent/settings` |
| Child | Not paired | `/pair` |
| Child | Paired | `/child/...` |

## Interface

### Sizes and design language

Numbers are not written into the screens; [ui_constants.dart](lib/frontend/theme/ui_constants.dart) is used:

| Class | Content |
| --- | --- |
| `AppSpacing` | `xs 4 · sm 8 · md 16 · lg 24 · xl 32` |
| `AppRadius` | `sm 12 · md 16 · lg 24 · xl 32` |
| `ChildUi` | smallest touch area (64), most cards on the home screen (6), height of the bottom bar, breathing cycle |

The parent side is calm and informative: light grey background, white cards with a thin border, one
accent colour (indigo), clear headings and a bottom menu. The child side is soft and predictable: warm
cream background, pastel cards with low saturation, large pictures, and the Help button in the same
place on every screen. Cloudy is drawn in code.

### Shared components

| Component | Location | Purpose |
| --- | --- | --- |
| `AsyncValueView` | `widgets/` | Loading, error and data states |
| `EmptyState` | `widgets/` | Message for an empty list |
| `PrimaryButton` | `widgets/` | Form button with a loading indicator |
| `ErrorText` | `widgets/` | Form error message |
| `FormSubmit` | `widgets/form_submit.dart` | Shared behaviour of forms: waiting, error, time-out |
| `SaveBar`, `UnsavedGuard` | `widgets/save_bar.dart` | Save button at the bottom; question before leaving with unsaved changes |
| `Typing`, `PhoneField`, `EmojiField` | `widgets/` | Characters allowed in each kind of field (rules: `backend/logic/typing_rules.dart`) |
| `LanguageSwitch` | `widgets/language_switch.dart` | English / Turkish |
| `SectionHeader` | `widgets/` | Section heading |
| `PinPad`, `showParentPinDialog` | `widgets/` | PIN entry and parent verification |
| `AppCard`, `AvatarBadge`, `StatusPill` | `widgets/` | Card surface, emoji avatar, status label |
| `BigCode`, `CopyButton` | `widgets/` | A code to carry to another phone, and the "Copy" button |
| `PinEntry`, `NewPinEntry`, `confirmAccount` | `widgets/` | Asking for the PIN, choosing a new one, and confirming with the account password after "I forgot my PIN" |
| `verifyParent` | `widgets/` | Face ID first (only on the parent's own phone), otherwise the PIN |
| `LiveWalkie`, `LiveTalkButton` | `widgets/live_walkie.dart` | Live walkie connection and talk button for both sides |
| `TalkButtonFace` | `widgets/talk_button.dart` | Shared appearance of the two talk buttons |
| `PushToTalkButton`, `VoiceMessageBubble` | `widgets/voice_message.dart` | Recording and playing voice messages (for the planned Messages section) |
| `StatCard`, `ChildPresencePill` | `screens/parent/widgets/` | Report card, live status |
| `ChildPage` | `screens/child/widgets/` | Frame of every child screen (back, title, activity tracking) |
| `BulutCharacter` | `widgets/` | Cloudy with facial expressions and breathing |
| `ChildDock` | `screens/child/widgets/` | Help bar at the bottom |
| `BigCardButton`, `ChildButton`, `ChildMessage` | `screens/child/widgets/` | Large card, wide button, status screen |
| `ParentSwitchButton` | `screens/child/widgets/` | Return to parent mode |

### Design principles of the child interface

| Principle | Implementation |
| --- | --- |
| Calm colours | [app_colors.dart](lib/frontend/theme/app_colors.dart): pastel palette, no bright red |
| Few stimuli | [app_theme.dart](lib/frontend/theme/app_theme.dart): no touch ripple; the parent can turn animations off |
| Large touch areas | `ChildUi.minTouchSize = 64` |
| Few choices | At most 6 cards on the home screen; one clear button on every status screen |
| Predictability | Title and back button always in the same place (`ChildPage`), "Now → Next", a fixed colour for each activity |
| No penalty | "Let's try again" after a wrong answer, no error sound |
| Controlled exit | The "Parent" button asks for Face ID or the PIN; going back is disabled on the home screen |
| Calm voice | Cloudy and the instructions speak more slowly and slightly lower than normal, with pauses between sentences |
| Communication without speech | Picture answers in the conversation with Cloudy; the Cards section (AAC) |
| Help at all times | The Help button is on every screen, including the break screen |

### Adding a child section

1. Add a value to `ActivityType` in [activity_type.dart](lib/backend/models/activity_type.dart)
   (and to `homeTiles` if it should appear on the home screen).
2. Write the screen in `lib/frontend/screens/child/` with `ChildPage.activity(...)`.
3. Add its route below `/child` in [router.dart](lib/frontend/router.dart).
4. Give it a colour and a description in [activity_style.dart](lib/frontend/screens/child/widgets/activity_style.dart).

### Producing the educational videos again

```bash
python3 tools/videos/generate_videos.py          # all videos
python3 tools/videos/generate_videos.py en       # one language
python3 tools/videos/generate_videos.py en nefes # one video
```

The script needs macOS `say` (voices "Samantha" for English and "Yelda" for Turkish), ffmpeg and
Pillow. The scripts of the videos are inside it, and the output goes to `assets/videos/<language>/`.
If a length changes, update [video_catalog.dart](lib/backend/content/video_catalog.dart).

## Firebase

The project is set up and connected:

| | |
| --- | --- |
| Project | `otizm-destek`, free Spark plan |
| Sign-in methods | Email/Password (parent), Anonymous (child's phone) |
| Firestore | `eur3` (Europe) |
| Applications | Android `com.ornek.otizm_destek`, iOS `com.ornek.otizmDestek` |

To upload the security rules after a change:

```bash
firebase deploy --only firestore --project otizm-destek
```

The rules become active immediately. Try them on the local emulator first (needs Java):

```bash
firebase emulators:exec --only firestore --project demo-kurallar \
  "python3 firebase/test/kural_testi.py"
```

### Setup for another Firebase project

1. Create a project in the [Firebase console](https://console.firebase.google.com).
2. Under **Authentication → Sign-in method**, enable **Email/Password** and **Anonymous**
   (the child's phone uses an anonymous session).
3. Create a **Firestore Database** (region `eur3` or `europe-west1`).
4. In the project folder:

   ```bash
   firebase login
   flutterfire configure --project=<project-id> --platforms=android,ios \
     --out=lib/backend/firebase/firebase_options.dart
   firebase deploy --only firestore --project <project-id>
   ```

### Firestore structure and security

```
parents/{uid}
pairingCodes/{code}          { childId, parentId, createdAt, usedBy }
children/{childId}           profile, settings, help number (helpPhone)
  devices/{deviceUid}        the child's phones { code, pairedAt, approved, check }
  live/status                current state (activity, location, stars)
  schedule/{itemId}          steps of the visual schedule
  sessions/{id}              activity sessions
  emotions/{id}              feelings diary
  walkie/{id}                voice message (sound inside the document, at most about 400 KB)
  walkieLive/channel         live walkie: who is here (heartbeat), WebRTC offer and answer
    parentCandidates/{id}    connection candidates of the parent
    childCandidates/{id}     connection candidates of the child
  alerts/{id}                call for help (active → acknowledged / cancelled)
```

[firebase/firestore.rules](firebase/firestore.rules) opens the data of a child only to the parents in
the `parentIds` list and to the phones they have approved. When the child's phone enters the pairing
code, it opens an anonymous session and writes an unapproved request to `devices/{uid}`. The rule
accepts the request only if the code is fresh (10 minutes) and unused, and the phone sees no data until
the parent approves it. The child's phone can change only the "done" field of the schedule; it cannot
change the settings or anything else the parent has written. The name, type and size of every written
field are checked as well. A record that cannot be read is skipped and does not block the application.

## Known limits

| Topic | Current state | Solution |
| --- | --- | --- |
| Notifications while the application is closed | Calls for help and walkie notices arrive while the parent's application is open or in the background | FCM with Cloud Functions (Firebase Blaze plan) and APNs with an Apple Developer account |
| "Call my family" | The simulator cannot make calls, so the button shows the number. Not yet tried on a physical iPhone. Only Turkish mobile numbers are accepted | Test on a physical iPhone |
| Location | In child mode the position is followed continuously and sent after 10 m of movement, at most every 5 seconds (`LocationReporter`). On the child's own phone this continues in the background; the iPhone shows its blue location sign and uses more battery. It stops if the application is swiped away. Leaving, arriving and movements of 100 m are calculated on the child's phone by `place_tracker.dart` and reach the parent through `placeEvents` in `live/status`. If the parent's application is fully closed, no notification arrives; the events appear in the card "While you were away" at the next start. Map, address, search and route come from MapKit in Swift (`ios/Runner/NativeMap.swift`) and need no key or payment. Not yet tried on a physical iPhone | Longer trial on a physical iPhone |
| Cloudy in Calm | Every sentence is prepared in advance in `backend/content/calm_scenes_en.dart` and `calm_scenes_tr.dart`; new stories are added there. Microphone access is requested only when the child touches "Tap to talk"; after that Cloudy listens by itself. The simulator cannot turn speech into text on the device, so pictures are used there. Not yet tried with a voice on a physical iPhone | New stories, trial with real voices |
| Conversation with Cloudy | Based on rules and keywords. Speech is turned into text only on the phone; if the phone does not support this, the microphone is hidden and the child uses pictures | More words and topics |
| Live walkie | Connects only while both sides are on the Walkie screen, so that the iOS audio session does not conflict with other sections; not available when one phone is shared. It uses STUN without a TURN server, so a connection may fail on restricted networks such as company Wi-Fi | An own TURN server (for example coturn) or a paid service |

## Next steps

1. Try location, calls, speech and the walkie on physical iPhones (background use, battery)
2. Notifications while the application is closed (FCM)
3. Messages between child and family, several adults for one child, a repeating schedule with reminders
4. Colour themes for children who are sensitive to certain colours
5. Cards and schedule steps with the family's own photographs
