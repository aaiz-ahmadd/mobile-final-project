# ASL Coms — frontend preview

ASL Coms is an American Sign Language translation and accessibility app for
deaf and hard-of-hearing users. This repository is the **frontend-only
preview** of the app, built for our Mobile Application Development course.

**Group 18:** Muhammad Bilal (BSCS25073), Aaiz Ahmad (BSCS25083),
Ahmar Hammad (BSCS25097).

## What this build contains

- The app shell: the dark teal page header with **Quick help** and **Profile**,
  and a six-tab bottom bar (Connect, Translate, Learn, Dictionary, SOS, Alerts).
  The app opens on the **Dictionary** tab.
- The full **Dictionary** page: search, the All / Alphabet / Words / Favorites
  chips, the Hands filter, a three-column grid of 46 signs (A–Z plus 20 words),
  the sign detail page with its frame viewer and favorites, the Compare page
  with look-alike presets, and the Find by camera page.
- The full **Profile** page: the summary card, a validated form (name, hearing
  status, ID badge text with a live preview, emergency contact), the speech
  settings, developer mode, save and reset, and the About card with our credits.
- One unit test file for the dictionary filter.

There are **no outside packages** in this build: only the Flutter SDK and the
built-in Material icons. All data is kept in memory, so everything goes back to
its default values when the app is restarted.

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

## What is still a placeholder

- The **Connect, Translate, Learn, SOS and Alerts** tabs show a short
  "Coming soon" page.
- **Sign images** are styled placeholder cards, because our own photos are not
  ready yet.
- **Sign notes and steps** are short placeholder lines, and the hands values of
  the 20 words still need to be checked by our team.
- **Find by camera** explains the feature but does not open a camera.
- **Try this sign**, **Send to chat** and the account row show a short message
  saying the feature is coming later.
- Nothing is saved to disk, and there is no login, camera, sound detection,
  text-to-speech or network code in this build.

The full plan for the finished app, including the machine learning and Firebase
work, is described in `ASL_Coms_Claude_Code_Prompt.md`.
