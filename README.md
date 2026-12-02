# ASL Coms — frontend preview

ASL Coms is an American Sign Language translation and accessibility app for
deaf and hard-of-hearing users. This repository is the **frontend-only
preview** of the app, built for our Mobile Application Development course.

**Group 18:** Muhammad Bilal (BSCS25073), Aaiz Ahmad (BSCS25083),
Ahmar Hammad (BSCS25097).

## What this build contains

All **six tabs** are built. The app opens on the Dictionary tab.

| Tab | What works |
|---|---|
| **Connect** | Sign-in and create-account forms with validation, contact search, Chats and Calls tabs, add a contact by email, a chat with replies, copy, shared sign cards and saved phrases, and the call screen with its timer, draft sharing, captions, in-call chat and call transcript |
| **Translate** | Mode and situation chips, the demo letter strip, Accept letter and the look-alike Alternative, Space and Del, word suggestions, the confirmed message with Undo, Clear, Show large, Save and Share to chat, situation phrases, and the reply card with Show in ASL |
| **Learn** | Lessons as swipeable pages, a five-question quiz in two difficulties with answer colouring, the result page with Review mistakes, Retry and Open dictionary, the camera practice letter stepper, and the progress numbers with Reset progress |
| **Dictionary** | Search, the All / Alphabet / Words / Favorites chips, the Hands filter, a three-column grid of 46 signs (A–Z plus 20 words), the sign detail page with its frame viewer and favorites, Compare with look-alike presets, Try this sign and Send to chat |
| **SOS** | The red I AM DEAF badge from your profile, the message canvas with Flip 180° and Full screen, Show in ASL, quick phrases in six categories, Save phrase, and the Emergency sheet |
| **Alerts** | Start and Stop listening, the sound level meter, a switch per sound, the vibration and flash settings, a test alert that opens the flashing full-screen alert, and the log of recent alerts |

The **Profile** page (the button in every page header) holds the name, hearing
status, ID badge text with a live preview, the emergency contact, the speech
settings, developer mode, the account card with Sign out, and our team credits.

There are **no outside packages** in this build: only the Flutter SDK, the
built-in Material icons, `dart:async` (`Timer`), `dart:math` (`Random`) and
`package:flutter/services.dart` (`Clipboard`, `HapticFeedback`). All data is
kept in memory, so everything goes back to its default values when the app is
restarted.

## How to run it

```bash
flutter pub get
flutter run            # pick a connected Android device or an emulator
```

Other useful commands:

```bash
dart format .
flutter analyze        # expected: no issues
flutter test           # expected: all tests pass
```

## What is a demo, a preview or a placeholder

Everything that cannot work without a package, a camera or a server is
labelled on screen. Nothing pretends to be real.

- **Demo letter strip** (Translate) and the **Draft field** (call screen) carry
  a `Demo` tag. They replace the camera until the sign model is added.
- **Sound detection** (Alerts) carries a `Preview` tag. The level meter stays
  flat instead of showing invented levels, and the flashlight switch is greyed
  out with the reason written under it.
- **Sign-in** (Connect) says on screen that any valid email and password work,
  because there is no account server yet.
- **Contacts, messages, call captions and the sample caption** carry a
  `Sample data` or `Sample caption` label.
- **Sign images** are styled placeholder cards, because our own photos are not
  ready yet. Sign notes and steps are short placeholder lines, and the hands
  values of the 20 words still need to be checked by our team.
- Buttons for features that need a package show a short message instead of
  pretending to work: **Speak** and **Read aloud** ("Speaking aloud is coming
  soon"), **Call 1122 / Call 15** ("Calling is coming soon"), **Text contact**
  ("Texting is coming soon"), **Flip camera** ("Camera is coming soon") and the
  reply **microphone** ("Speech to text is coming soon").

## What still needs a backend, a model or a package

- **Camera and sign recognition:** the `camera` package plus our MobileNetV2
  model as TensorFlow Lite, for the Translate page, Find by camera and Camera
  Practice.
- **Sound recognition:** the `record` package plus YAMNet, for the Alerts page,
  along with `vibration` and `torch_light` for stronger alerts.
- **Text-to-speech and speech-to-text:** `flutter_tts` and `speech_to_text`.
- **Accounts, contacts and real chat:** Firebase Auth and Cloud Firestore.
- **Real voice and video calls:** `flutter_webrtc` with Firestore signalling.
- **Saving to disk:** `shared_preferences`, so the profile, favorites, saved
  phrases, quiz progress and sound log survive a restart.
- **Calling and texting from the SOS page:** `url_launcher` for `tel:` and
  `sms:`.

## Future work

- The reverse quiz question ("Which sign is the letter K?" with four picture
  options) is not built yet, because the placeholder pictures cannot be told
  apart. It needs our own sign photos first.
- Word-level signing stays disabled ("Words (soon)") because the model only
  knows the 26 letters.
- Background sound monitoring and push notifications for incoming calls are out
  of scope for this version.

## Tests

```bash
flutter test
```

162 tests, all passing. The test folder covers:

| File | What it checks |
|---|---|
| `sign_filter_test.dart` | the dictionary filter, as pure logic |
| `quiz_builder_test.dart` | five questions, four unique answers, the correct one always present, look-alike answers on Intermediate |
| `word_suggester_test.dart` | prefix matching, situation words first, the limit of three, the empty case |
| `sos_screen_test.dart` | the ID badge, the canvas, Flip, Full screen, Show in ASL, saving and deleting phrases, the emergency sheet |
| `learn_screen_test.dart` | the lessons, a full quiz in both difficulties, the result page, the progress numbers and the letter stepper |
| `live_translator_screen_test.dart` | spelling HELLO with the demo strip, Accept, Alternative, Space, Del, Undo, Clear, suggestions, Save and Share to chat |
| `sound_alerts_screen_test.dart` | the switches, the sliders, a test alert for all six categories, the flashing, the buzzing and the log |
| `connect_screen_test.dart` | sign-in and register validation, contacts, adding a contact, the chat with replies, copy, sign cards and Sign out |
| `call_screen_test.dart` | the call timer, the draft becoming a caption, the in-call chat, and the call record and transcript a call leaves behind |
| `profile_screen_test.dart` | the form validators, the live badge preview, Save, Reset and the team credits |
| `app_smoke_test.dart` | starts the real app, walks all six tabs and opens and closes every pushed screen |
| `disposal_test.dart` | every screen with a `Timer` cancels it when it closes |
| `layout_test.dart` | draws every screen on a small, a normal and a large phone, at the two largest system text sizes and with the keyboard open, and fails on any layout error |

`MANUAL_TEST_CHECKLIST.md` lists the things a test on a real phone has to check
by hand, such as the flashing alert screen, the vibration and the keyboard.

The full plan for the finished app, including the machine learning and Firebase
work, is described in `ASL_Coms_Claude_Code_Prompt.md`.
