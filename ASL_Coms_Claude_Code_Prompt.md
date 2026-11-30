# ASL Coms — Complete Build Brief for Claude Code

> Read this entire file before writing any code. It is the single source of truth for the project.

---

## 0. How to work on this project (read first)

You are acting as an expert **Flutter/Dart mobile architect and developer**. The features are advanced, but **the code must stay simple and easy to explain — read Section 3 carefully, it overrides your usual habits.** You are building **ASL Coms**, a university group project for a Mobile Application Development course. The code will be **explained line by line during an academic evaluation**, so clarity matters more than cleverness.

**Working rules**
1. Build in the **phases listed in Section 12**. After each phase:
   - run `dart format .` and `flutter analyze` (fix every error and warning),
   - re-check all new code against **Section 3 (simple coding style)** and fix anything that breaks it,
   - make sure the app builds and runs,
   - give me a short summary (what was built, files added, how to test it, anything I must do),
   - name the 2–3 most important files from this phase that our team should study, each with a 3–5 line plain-English explanation of how it works,
   - then **stop and wait** for me to say **"next"**.
2. If something needs me (model files, sign images, a Firebase project, a second phone), **stop and ask**. Do not invent placeholder credentials or fake data that looks real.
3. Use the latest stable versions of packages via `flutter pub add <package>`. Before using a package API, check its current pub.dev docs/README — several APIs (record, tflite_flutter, flutter_tts) changed between major versions. Follow each package's Android/iOS setup steps exactly.
4. Add packages **only in the phase that needs them**, so the app keeps building at every step.
5. Primary target is **Android on a real device** (camera, mic, ML and calls don't work properly on emulators). iOS should compile but is secondary.
6. Git: initialize a repo in Phase 0 and commit at the end of each phase with a clear message. **Do not add Claude as a co-author and do not add any AI attribution lines (no `Co-Authored-By`, no "Generated with" lines) to commits.**
7. If a `docs/` folder exists, look in it. It may contain `Group18_ASM1.pdf` (our wireframes, storyboards and mockups) and the original project README. Use the mockups as the visual reference.

---

## 1. Project context

- **App name:** ASL Coms (use this exact name everywhere).
- **Team (Group 18):** Muhammad Bilal (BSCS25073), Aaiz Ahmad (BSCS25083), Ahmar Hammad (BSCS25097). Show these credits in Profile → About.
- **Mission:** remove everyday communication barriers for deaf and hard-of-hearing people without special hardware or human interpreters.
- **Origin:** adapted from our 1st-place XR Hackathon 3.0 project. The original ML pipeline:
  - Dataset: 87,000 Kaggle ASL Alphabet images, **29 classes** (A–Z, `space`, `del`, `nothing`).
  - Models: ensemble of EfficientNetV2-S + MobileNetV2 (PyTorch), 224×224 input, Random Erasing augmentation, two-phase fine-tuning.
  - Original stack: Python, PyTorch, Next.js, Tailwind.
- **Important model scope:** the model only recognizes **single letters (fingerspelling)**. The UI must make this clear: "Alphabet" mode works; "Words" mode is shown but disabled ("coming soon"). Users always **review and confirm** recognized text before it is spoken or sent.

---

## 2. Locked technical decisions

| Area | Decision |
|---|---|
| Framework | Flutter stable, Dart 3, null safety, Material 3 |
| State management | `StatefulWidget` + `setState()`. `StreamBuilder` / `FutureBuilder` are allowed. **No** Provider, Riverpod, Bloc, GetX. Shared logic lives in plain Dart service classes (singletons, e.g. `SpeechService.instance`). |
| Sign recognition | On-device **TensorFlow Lite** via `tflite_flutter`, using our **MobileNetV2** converted to `.tflite` (fast enough for live video). EfficientNetV2-S is not used in the app. |
| Sound recognition | On-device **YAMNet** `.tflite` (521 AudioSet classes) |
| Backend | **Firebase**: `firebase_auth` (email/password), `cloud_firestore` (users, contacts, chat, call signaling). No separate WebSocket server. No Firebase Storage. |
| Calls | `flutter_webrtc`, peer-to-peer, Firestore used for signaling (offer/answer + ICE candidates). Data channel carries subtitles, captions and in-call chat. |
| Local storage | `shared_preferences` (profile, saved phrases, favorites, quiz progress, sound log) |
| Login | Required **only** for the Connect tab. Translate, Learn, Dictionary, SOS and Alerts work fully offline without an account. |

**Packages by phase**
- Phase 0: `shared_preferences`
- Phase 1: none extra (maybe `intl`)
- Phase 2: `camera`, `permission_handler`, `tflite_flutter`, `image`, `flutter_tts`, `speech_to_text`
- Phase 3: `record` (PCM stream), `vibration`, `torch_light`, `wakelock_plus`
- Phase 4: `firebase_core`, `firebase_auth`, `cloud_firestore`, `url_launcher` (and optionally `geolocator` for SOS location)
- Phase 5: `flutter_webrtc`

---

## 3. Coding style — simple, explicit, no shortcuts (MOST IMPORTANT SECTION)

Our group will be **evaluated on this code**. Every member must be able to open any file and explain it line by line. The **features can be advanced** (camera ML, sound ML, video calls), but the **code that builds them must be simple**. Whenever there is a choice between short/clever and longer/obvious, **always choose longer and obvious**.

### 3.1 Course concepts to use visibly
The course covered these. Use them naturally — the evaluators will look for them:
- Widget tree: `MaterialApp`, `Scaffold`, `AppBar`, `Column`, `Row`, `Stack`, `Positioned`, `Padding`, `Expanded`, `Center`
- State: `StatelessWidget` vs `StatefulWidget` with `setState()`
- Lists & grids: `ListView.builder`, `GridView.builder`, `Card`, `ListTile`, `CircleAvatar`, `Divider`
- Inputs: `TextField`, `TextFormField`, `Form` + `GlobalKey<FormState>` with validators, `ElevatedButton`, `DropdownButton`, `Slider`, `Switch`, `GestureDetector`, `SnackBar`, `AlertDialog`
- Navigation: `Navigator.push` with `MaterialPageRoute`, `Navigator.pop`, `TabBar` / `DefaultTabController`, plus the bottom navigation bar

### 3.2 Writing rules

**Variables and names**
- Write explicit types: `String name = '';`, `int score = 0;`, `List<Sign> signs = [];`, `final String title;`. Avoid `var` and `dynamic` (except when reading a Firestore map, which is converted straight away in `fromMap`).
- Use full, descriptive names: `selectedLetter`, `confirmedMessage`, `isListening`. Never `s`, `tmp`, `res`, `val`.
- Use `late` only for things created in `initState()`, with a comment.
- Put fixed numbers and strings (thresholds, collection names, colors) in one constants/config file, not scattered through the code.

**Control flow**
- Use plain `if / else` and normal `for` / `for-in` loops.
- A single short ternary is fine for picking text or a color (`isListening ? 'Stop' : 'Start'`). **Never nest ternaries.** Write a small helper method with `if / else` instead.
- No chained collection calls (`.where().map().toList()`), and no `fold`, `reduce` or `expand`. Build the result with a loop.
- Classic `switch` statements (`case:` … `break;`) are fine. **No** Dart 3 switch expressions, patterns, records or sealed classes.

**Functions**
- Named functions and methods use full `{ }` bodies with `return`. Arrow syntax `=>` is allowed only for one-line callbacks such as `onPressed: () => _speakMessage()`.
- One method does one job, ideally under 30 lines. Split long `build()` methods into `_buildHeader()`, `_buildButtons()` and so on, or into small widget classes.
- Every class and every method gets a one-line comment saying what it does. Tricky lines (ML preprocessing, WebRTC signaling, smoothing) get a plain-English comment explaining **why**.

**Null safety**
- Check with `if (value != null)` before using a nullable value.
- `??` only for a simple default (`data['name'] ?? 'Unknown'`). Avoid long `?.` chains.
- Use `!` only directly after a null check, with a comment.

**Async**
- Use `async` / `await` inside `try` / `catch`. No `.then()` chains, no `async*` / `yield`, no stream transformers.
- After every `await` inside a widget, check `if (!mounted) return;` before calling `setState`.
- Never ignore an error: show a `SnackBar` or error text to the user and log it with `debugPrint`.
- Streams: Firestore uses `StreamBuilder`. Any other stream uses `.listen()` stored in a `StreamSubscription` variable that is cancelled in `dispose()`.

**Dart features to avoid**
- Cascades (`..`), extension methods, custom generics, typedefs, operator overloading, reflection, code generation (freezed, json_serializable, build_runner).
- Mixins, except the ones Flutter requires (`SingleTickerProviderStateMixin`, `WidgetsBindingObserver`), each with a comment saying why.
- Spread (`...`) and collection-`for` inside widget lists. A simple collection-`if` is fine: `if (_isLoading) const CircularProgressIndicator(),`.
- Passing functions down through many layers. A callback one level deep (parent → child widget) is fine.

**Background work (the only "advanced" Dart allowed)**
- Camera image conversion: `compute(convertCameraImage, input)` with a **top-level** function. Comment that it runs on a separate thread so the camera preview doesn't freeze.
- TFLite inference: the package's `IsolateInterpreter`, with the same kind of comment.
- Nothing else uses isolates.

### 3.3 No shortcuts
- **Build every screen by hand** from core Flutter widgets. No UI kit packages (e.g. `flutter_chat_ui`, `getwidget`, `flutter_form_builder`), no prebuilt call UIs, no copy-pasted template apps.
- Use only the packages listed in Section 2. **Ask me before adding any other package**, and explain why it's needed.
- No fake features. Nothing may pretend to work. The demo model (Section 7.2) is the only placeholder, and it must always show a visible "Demo model" badge.
- No `// ignore:` lint suppressions, no `TODO`s left in finished phases, no commented-out dead code, no leftover `print` calls.
- No copy-paste duplication. UI that repeats becomes one reusable widget in `lib/widgets/`.
- Validate every user input (forms use validators, and phone numbers and emails are checked).
- Every screen has loading, empty and error states.

### 3.4 Keep the architecture small
- Model classes are plain: fields, a constructor, `fromMap` / `toMap`. Nothing else.
- Services are simple singletons:
  ```dart
  class SpeechService {
    // The one shared copy of this service.
    static final SpeechService instance = SpeechService._internal();
    SpeechService._internal();
  }
  ```
  Each service starts with a comment explaining **why it exists** and **which screens use it**.
- The **only** abstract class allowed is `SignClassifier` (needed to swap the real model and the demo model). No repository layers, no dependency injection, no design patterns for their own sake.
- Prefer fewer, clearer files. Target about 12 service files in total (see Section 11).
- Pure logic (smoothing, word suggestions, quiz scoring) lives in small, separately unit-tested files, because those are the easiest parts to explain and demonstrate.

### 3.5 Example of the expected style
```dart
// ✅ PREFERRED: explicit types, a normal loop, clear names.
/// Returns the signs whose label contains the search text.
List<Sign> filterSigns(List<Sign> allSigns, String searchText) {
  List<Sign> results = [];
  String query = searchText.toLowerCase();
  for (Sign sign in allSigns) {
    if (sign.label.toLowerCase().contains(query)) {
      results.add(sign);
    }
  }
  return results;
}

// ❌ AVOID: chained one-liner with short names.
// final r = all.where((s) => s.label.toLowerCase().contains(q)).toList();
```

```dart
// ✅ PREFERRED: a helper method instead of a nested ternary.
/// Picks the background color of a quiz answer button.
Color _answerColor(int index) {
  if (_hasAnswered && index == _correctIndex) {
    return AppColors.success;
  }
  if (_hasAnswered && index == _selectedIndex) {
    return AppColors.danger;
  }
  return Colors.white;
}

// ❌ AVOID:
// color: _hasAnswered && i == _correctIndex ? green : _hasAnswered && i == _selectedIndex ? red : white,
```

```dart
// ✅ PREFERRED: async/await, try/catch, mounted check, user-facing error.
/// Loads the saved profile when the screen opens.
Future<void> _loadProfile() async {
  try {
    UserProfile profile = await LocalStorage.instance.loadProfile();
    if (!mounted) return;
    setState(() {
      _profile = profile;
      _isLoading = false;
    });
  } catch (error) {
    debugPrint('Profile load failed: $error');
    if (!mounted) return;
    setState(() {
      _isLoading = false;
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Could not load your profile.')),
    );
  }
}

// ❌ AVOID:
// LocalStorage.instance.loadProfile().then((p) => setState(() => _profile = p));
```

### 3.6 Other rules
- Every Dart file starts with a 2–4 line comment explaining its purpose.
- Always `dispose()` controllers, the camera, streams, timers and interpreters.
- Handle permissions with a friendly explanation screen and an "Open settings" button if permission is permanently denied.
- Accessibility: minimum 48×48 touch targets, `Semantics` / `tooltip` on icon-only buttons, good contrast, and respect for the system text size.
- Remove all mockup-only text such as "Design concept · sample content", "Placeholder" or "does not listen to a microphone" from the real app.

### 3.7 Self-check after every phase
Before reporting a phase as done, re-read every new or changed file against Section 3 and fix anything that breaks it. End each phase summary with **"Section 3 check: passed"**, or list what you left and why.

---

## 4. Design system (match our mockups)

Create `lib/theme/app_theme.dart` and `lib/theme/app_colors.dart`.

**Colors (approximate from mockups)**
| Token | Hex | Use |
|---|---|---|
| headerDark | `#1B3A3D` → `#2C5559` (gradient) | page header background |
| primary | `#3B8689` | main filled buttons, progress bars |
| primaryDark | `#1F4A4D` | selected chips, selected cards |
| background | `#F4F6F6` | scaffold background |
| surface | `#FFFFFF` | cards |
| border | `#D9DEDF` | card and button outlines |
| textPrimary | `#16211F` | main text |
| textMuted | `#5F6B6A` | hints, helper text |
| danger / SOS | `#C62828` | SOS tab, emergency button, errors |
| success | `#2E7D32` | correct answers, "Recognizing" |
| warning | `#F9A825` | "No sign detected" |

**Components (put reusable ones in `lib/widgets/`)**
- `AslHeader`: dark teal gradient header (optionally a subtle texture image). Top row: small "ASL COMS" label (white70) on the left; two white outlined pill buttons, **Quick help** and **Profile**, on the right. Below: large bold white page title. Wrapped in `SafeArea`.
- Outlined action buttons: white fill, 1px `border`, radius 10, min height 48, dark text.
- Primary button: filled `primary`, white text, radius 10.
- Choice chips: unselected white/outlined; selected filled `primaryDark` with white text.
- Cards: white, radius 16, 1px border, almost no shadow, padding 12–16.
- `DashedBox`: dashed-border rounded box (write a small `CustomPainter`, no extra package) for camera frames and image areas.
- `StatusBadge`: small pill showing a status with color (Ready / Recognizing / No sign detected / Paused).
- Page body: scrollable, 16px padding, 12px spacing between sections, small bold section labels.

---

## 5. App shell & navigation

- `HomeShell` (`StatefulWidget`) holds a **6-destination bottom bar** (Material 3 `NavigationBar` with the pill indicator, labels always shown, or `BottomNavigationBar` with `type: fixed`):

| # | Label | Icon | Page |
|---|---|---|---|
| 0 | Connect | `Icons.forum_outlined` | Communication Hub |
| 1 | Translate | `Icons.sign_language` | Live Translator |
| 2 | Learn | `Icons.school_outlined` | Learn & Practice |
| 3 | Dictionary | `Icons.menu_book_outlined` | ASL Dictionary |
| 4 | SOS | `Icons.sos` (**red**) | Emergency Communicator |
| 5 | Alerts | `Icons.hearing` | Sound Alerts |

- Switch the body with `_pages[_index]` (**not** `IndexedStack`), so camera pages are disposed when you leave them.
- The **sound monitor runs in a service at app level**, so it keeps listening when you switch tabs. Its alert overlay is shown from the shell.
- **Quick help** button → `AlertDialog` with 3–5 short tips for the current page (`quick_help_content.dart` keyed by page).
- **Profile** button → `Navigator.push` to `ProfileScreen`.

### ProfileScreen
A `Form` with `GlobalKey<FormState>`:
- Name (`TextFormField`, required)
- Hearing status (`DropdownButton`: Deaf / Hard of hearing / Hearing)
- ID badge text (default: "I AM DEAF — Please write or type to communicate with me")
- Emergency contact name + phone (phone validator)
- Speech language for TTS/STT (`DropdownButton`: English (en-US) / Urdu (ur-PK)); fall back to English if a voice/locale is missing
- Speech rate (`Slider`)
- Developer mode (`Switch`): shows the model's top-3 predictions and confidences on camera screens
- About: team credits, app version
- Sign out (only if logged in)

Save to `shared_preferences`. When logged in, also sync name + hearing status to `users/{uid}`.

---

## 6. Screens

### 6.1 Connect — Communication Hub
**Not signed in:** `LoginScreen` and `RegisterScreen` (Form, validators, email/password, link between them). Register asks for name + hearing status.

**ConnectHomeScreen** (signed in)
- Search bar (`TextField`) filtering contacts.
- `DefaultTabController` with tabs **Chats / Calls**.
  - Chats: `ListView.builder` of `ListTile`s (`CircleAvatar` initials, name, last message, time, hearing-status tag).
  - Calls: call history (incoming/outgoing/missed, audio/video, duration).
- FAB "Add contact" → `AlertDialog` with an email field → finds the user by exact email → adds them to contacts.
- Status: "Online" if `lastActive` is under 2 minutes ago, otherwise "Last seen …". Update `lastActive` on app resume and every 60 s while the app is open.

**ChatScreen**
- `AppBar`: avatar, name, status, **Voice call** and **Video call** buttons.
- Messages: `ListView.builder` (reverse), bubbles left/right, timestamps.
- Long-press a message → bottom sheet: **Reply**, **Read aloud (TTS)**, **Copy**.
- Reply shows a quoted preview above the composer.
- Composer: `TextField`, **Send**, **Attach** (bottom sheet: *Share ASL card* → pick a sign from the dictionary; *Share saved phrase*).
- Message types: `text`, `aslCard` (renders a mini sign card; tap opens the sign detail), `callSummary` (call info + "View transcript").

**CallScreen** (video and voice share one screen; voice hides video views). Layout follows our wireframe:
- Remote video (`RTCVideoView`) large at the top. Caption banner overlaid at the bottom of it.
- Small self-preview, plus a **My recognition** card next to it: mode "Alphabet", status, **Draft** text being built from signs, and a **Confirm & Share** button.
- **Captions card:** "Sara · Speech captions: …" showing the other person's speech as text.
- Control rows: **Mic**, **Video**, **Flip**, **End call** (red); **Signs: On/Off**, **Captions: On/Off**.
- Expandable **Chat during call** panel: recent lines + input + Send.
- Status indicator: "Recognizing…" / "Draft ready" / "Sent ✓".
- When the call ends, save a **transcript** (subtitles, captions and chat lines with timestamps) and post a `callSummary` message in the chat.

**Incoming calls:** after login, a root-level Firestore listener watches for calls where `calleeId == me` and `status == ringing` and shows an `AlertDialog` (Accept / Decline). This only works while the app is open; push notifications are out of scope.

### 6.2 Translate — Live Translator
Top to bottom (match the mockup):
1. Row: **Mode** chips (Alphabet ✓ / Words — disabled, "coming soon") and a **Situation** `DropdownButton` (General / Restaurant / Campus / Transport).
2. `CameraView` with a dashed hand-framing guide box and a `StatusBadge` (Paused / Ready / Recognizing / No sign detected).
3. Buttons: **Start / Pause**, **Flip camera**.
4. **Live prediction** card: the current stable letter in a large pill, plus **Accept letter** and **Alternative: X** (the second-best letter; tapping it accepts that instead). In developer mode, show top-3 with confidences.
5. **Word suggestions** chips (up to 3) based on the partial word (e.g. `HEL` → HELLO, HELP). Tapping one completes the word and adds a space.
6. **Confirmed message** text box (editable `TextField`).
7. Buttons: **Undo**, **Clear**, **Show large**, **Speak**, **Share to chat**, **Save**.
8. **Other person's reply** section: `TextField` "Type a reply…" plus a **mic button** for speech-to-text (the hearing person speaks, and the words appear as text). Show the reply in a highlighted card with a **Show in ASL** button that fingerspells it as a slideshow of letter sign images (reuse the same widget as the SOS page).
9. Situation presets also show 3–4 quick phrase chips (e.g. Restaurant: "Can I see the menu?", "Water please", "The bill please").

Behavior:
- Recognized `space` adds a space; `del` deletes the last character; `nothing` sets status to "No sign detected".
- **Show large** → full-screen page with the message auto-scaled (`FittedBox`) on white, plus a **Flip 180°** button. Tap to close.
- **Share to chat** → contact picker (needs login, otherwise a SnackBar points to the Connect tab).
- **Save** → saved phrases (shared with the SOS page).
- Pause the camera when the app goes to the background; resume on return.

### 6.3 Learn — Learn & Practice
`DefaultTabController` with 4 tabs: **Lessons / Quiz / Camera Practice / Progress**.

- **Lessons:** cards for Alphabet, Greetings, Everyday Phrases → `Navigator.push` to `LessonScreen`: `PageView` through signs (reference image or frames, name, handshape notes), **Previous / Next**, **Replay** and **Slow motion** for multi-frame signs, **Practice this sign** (letters only → Camera Practice).
- **Quiz:**
  - Category `DropdownButton` (Alphabet / Greetings / Everyday) and difficulty (Beginner / Intermediate). Intermediate uses look-alike signs as distractors (see the compare groups in 6.4).
  - Top: "Question 1 of 5", score, `LinearProgressIndicator`.
  - Question card with the sign image. Prompt: "Which letter does this sign represent?" Also include the reverse type: "Which sign is the letter K?" (4 image options).
  - 2×2 `GridView` of answer buttons. **Submit answer** → correct turns green, wrong turns red and reveals the right one → **Next**.
  - **Results screen:** "Score 4 / 5", **Review mistakes** (list of wrong answers with the correct sign), **Retry**, **Open dictionary**.
- **Camera Practice** (letters only): shows a target letter + its reference image, the camera with the framing guide, and live feedback ("Hold steady…", "Correct! ✓", "Detected: S — try again"). Success = the target is the stable top-1 with confidence ≥ 0.7 for about 1 second. Buttons: **Skip**, **Next letter**. Mistakes are counted per letter.
- **Progress:** quizzes taken, best score, average accuracy, practice streak (days), **weakest letters** (most mistakes), and a **Reset progress** option (with an `AlertDialog` confirm). Stored locally.

### 6.4 Dictionary — ASL Dictionary & Sign Explorer
Match the mockup:
- Search `TextField` ("Search a letter or word…").
- Filter chips: **All / Alphabet / Words / Favorites**, plus a **Hands** `DropdownButton` (Any / One-handed / Two-handed).
- Row of buttons: **Find by camera**, **Compare**.
- `GridView.builder` (3 columns) of sign cards: image (or a styled placeholder if missing) + label. The selected card is highlighted in `primaryDark`.
- Tap a card → `Navigator.push` to **SignDetailScreen**:
  - Large image / frame viewer ("Frame 1 of 3") with **Previous / Next frame** and **Replay**
  - Handshape, position, movement notes and step-by-step instructions
  - One/two-handed tag, category
  - **Favorite** (toggle, saved locally), **Try this sign** (letters → Learn camera practice), **Send to chat**
- **Find by camera:** camera screen running the letter model. Shows the top 3 matches as cards; tap to open the detail. Letters only (say so on screen).
- **Compare:** pick two signs (two `DropdownButton`s, or tap a preset pair) → side-by-side images and notes, with a one-line "How to tell them apart". Preset look-alike groups: A/S/E/T/M/N, U/V/R, K/P, G/Q/H, I/J, D/Z, C/O.

### 6.5 SOS — Emergency Communicator
Built for speed and high stress. Big text, high contrast, everything one tap away. **Fully offline** (except calling/SMS).
- Top: large **I AM DEAF** ID badge card (text from Profile, high contrast).
- **Message canvas:** big card showing the current message, auto-scaled to fill (`FittedBox`), with an editable `TextField` under it ("Type or edit a message").
- Action row: **Speak (TTS)**, **Full screen**, **Flip 180°** (rotates the canvas with `RotatedBox`/`Transform.rotate` so someone across a counter can read it), **Show in ASL** (fingerspells the message as a slideshow of letter sign images).
- **Quick phrases:** category chips **General / Medical / Police / Food / Travel / Saved**, then a color-coded 2-column grid of phrase buttons. Tapping a phrase puts it on the canvas. Long-press a saved phrase → delete.
- Bottom row: **Save phrase**, **Clear**, **Emergency** (big, red).
- **Emergency** → `AlertDialog` / bottom sheet:
  - **Call 1122 (Rescue)** and **Call 15 (Police)** via `tel:` (url_launcher). Pakistan numbers; 911 does not apply.
  - **Text emergency contact:** opens the SMS app (`sms:`) pre-filled with "I am deaf and need help. [Location: lat,long / maps link if available]". If location permission is denied or unavailable, send without it.
  - If no emergency contact is set, show a button to Profile.

Phrase colors: General = teal, Medical = red, Police = blue, Food = orange, Travel = purple, Saved = grey.

### 6.6 Alerts — Sound Alerts (Environmental Sound Monitor)
- Large **Start listening / Stop listening** master button with status text.
- **Live sound meter:** a simple waveform/level visualizer (`CustomPaint` drawing recent amplitude bars).
- **Sound categories:** `SwitchListTile`s for Smoke/Fire alarm, Siren, Doorbell, Knocking, Baby crying, Shouting.
- **Alert style:** `Slider` for vibration intensity, `Slider` for flash speed, `Switch` for flashlight blink, `Switch` for screen flash.
- **Test alert** button.
- **Recent sounds log:** `ListView.builder` (icon, category, confidence %, time). Keep the last 50, persisted. **Clear log** button.

When a sound is detected:
- Show a full-screen alert overlay from the shell (any tab): flashing background (alternating category color and white), large icon + label ("DOORBELL"), time, **Dismiss** button.
- Vibrate with a category-specific pattern; use intensities where the device supports amplitude control.
- Blink the flashlight (`torch_light`) if enabled. Wrap it in try/catch, since the camera may be in use; the screen flash and vibration still run.
- Keep the screen awake (`wakelock_plus`) while listening.
- Add a 10-second cooldown per category so one alarm doesn't trigger dozens of alerts.

**Microphone sharing:** the sound monitor must **pause automatically** while another feature needs the mic (speech-to-text reply, calls) and resume afterwards, with a small banner: "Sound alerts paused during call".

---

## 7. ML: sign recognition (letters)

### 7.1 Model conversion — `tools/convert_model.py`
I will give you the path to our trained **MobileNetV2 PyTorch weights** and the training script. Before converting, **read the training code** to confirm:
- the class order (`ImageFolder` sorts folders: `A`…`Z`, `del`, `nothing`, `space` — verify against `class_to_idx`),
- the normalization (probably ImageNet mean `[0.485, 0.456, 0.406]`, std `[0.229, 0.224, 0.225]`),
- the input size (224×224) and how the classifier head was replaced.

Then write a conversion script:
- Wrap the model in a small `nn.Module` that takes **NHWC float input in the range 0–255**, divides by 255, normalizes, permutes to NCHW, runs the model and applies softmax. This keeps the Dart side simple: it just feeds raw RGB pixels as `[1, 224, 224, 3]`.
- Convert with **`ai-edge-torch`** (preferred) or PyTorch → ONNX → **`onnx2tf`** as a fallback. Export float16 if possible to keep it small.
- Write `assets/models/labels.txt` (one label per line, in model order).
- Include a test step: run the same 5 sample images through PyTorch and TFLite and print both top-1 results to show they match.
- Add `tools/README.md` with exact setup commands (Python venv + pip installs).

### 7.2 Classifier service — `lib/services/sign_classifier.dart`
- Abstract class `SignClassifier { Future<void> load(); Future<List<Prediction>> classify(img.Image rgb); void dispose(); }`
- `TfliteSignClassifier`: loads the interpreter from assets, reads the input shape at runtime, and runs inference in a background isolate (`IsolateInterpreter`) so the UI never freezes.
- `MockSignClassifier`: returns slowly changing fake letters. It is used automatically if the `.tflite` file is missing, so the UI can be built and demoed before the model is ready. Show a small "Demo model" badge when the mock is active.

### 7.3 Camera frames — `lib/widgets/camera_view.dart` + `lib/services/image_utils.dart`
- `CameraController` with `ResolutionPreset.medium` and `startImageStream`.
- **Throttle to about 4 inferences per second.** Skip frames while one is still processing.
- Convert `CameraImage` (YUV420 on Android, BGRA8888 on iOS) to RGB with `compute()` and a top-level function (see Section 3.2). Rotate by `sensorOrientation`, **crop the square area under the framing guide**, and resize to 224×224.
- Front camera: add a developer-mode toggle "Mirror input" to test whether flipping horizontally improves accuracy.
- Pause and dispose correctly on tab change and app lifecycle changes.
- **Expect real-world accuracy to be lower than the training validation accuracy.** Developer mode exists to tune the thresholds on a real phone.

### 7.4 Smoothing — `lib/services/prediction_smoother.dart` (pure Dart, unit tested)
- Keep the last 5 top-1 predictions.
- A letter becomes **stable** when it is top-1 in at least 4 of the last 5 frames with average confidence ≥ 0.6.
- `nothing` as the stable result → status "No sign detected".
- Output: stable label, confidence, and the second-best label (the "Alternative").
- Letters are only added to the message when the user taps **Accept**. Optional Profile setting: "Auto-accept after holding for 1.5 s" (default off).

### 7.5 Word suggestions — `lib/services/word_suggester.dart` (pure Dart, unit tested)
- Load `assets/data/words.txt` (about 2,000 common English words, one per line, most frequent first).
- Match prefixes of the current partial word, ranked by situation vocabulary first (Restaurant: menu, water, tea, bill…), then by frequency. Return up to 3.

### 7.6 Recognition during video calls
`flutter_webrtc` owns the camera during a call, so the `camera` package **cannot** be used at the same time. Instead, about 2–3 times per second, call `captureFrame()` on the **local video track**, decode the returned image with the `image` package, crop/resize, and run the same classifier + smoother. Put this inside `call_service.dart` as its own clearly commented section.

---

## 8. ML: sound recognition (YAMNet)

- Download the YAMNet TFLite classification model and `yamnet_class_map.csv` (from TensorFlow Hub / Kaggle Models). Ask me if you cannot download it, and tell me the exact file to fetch.
- Input: mono **16 kHz** float32 waveform in −1…1, **15,600 samples** (0.975 s) per inference. Output: 521 class scores.
- Microphone: `record` package `startStream` with PCM 16-bit, 16 kHz, mono. Convert bytes to floats and use a sliding window (new inference about every 0.5 s).
- Map YAMNet classes to our categories **by display name** from the CSV (verify the exact names in the file):
  - Smoke/Fire alarm: "Smoke detector, smoke alarm", "Fire alarm"
  - Siren: "Siren", "Civil defense siren", "Police car (siren)", "Ambulance (siren)", "Fire engine, fire truck (siren)"
  - Doorbell: "Doorbell", "Ding-dong"
  - Knocking: "Knock"
  - Baby crying: "Baby cry, infant cry"
  - Shouting: "Shout", "Yell", "Screaming"
- A category is **detected** when its max class score is ≥ 0.4 in **2 consecutive windows** and the category is switched on. Make the thresholds constants in one config file.
- Also compute RMS amplitude for the live meter.
- Listening works while the app is open (foreground). Background listening is out of scope (mention it in the README as future work).

---

## 9. Firebase: data model, chat and calls

**Setup (Phase 4):** I must create the Firebase project myself. Give me exact steps (create project, enable Email/Password auth, create Firestore, install the FlutterFire CLI, run `flutterfire configure`), then **wait for me** before continuing.

**Collections**
```
users/{uid}
  name, email, hearingStatus, lastActive, createdAt
users/{uid}/contacts/{contactUid}
  name, email, addedAt
chats/{chatId}                       // chatId = two uids sorted and joined with "_"
  members: [uidA, uidB], lastMessage, lastMessageAt
chats/{chatId}/messages/{messageId}
  senderId, type: text | aslCard | callSummary,
  text, signId?, replyToId?, replyToText?, callId?, createdAt
calls/{callId}
  callerId, calleeId, chatId, type: audio | video,
  status: ringing | active | ended | declined | missed,
  offer, answer, createdAt, startedAt?, endedAt?,
  transcript: [ { from, kind: sign | speech | chat, text, at } ]
calls/{callId}/callerCandidates/{id}
calls/{callId}/calleeCandidates/{id}
```

**Security rules:** write `firestore.rules`. Users can read user profiles only when signed in and write only their own. Chats and messages are readable/writable only by members. Calls and candidates are readable/writable only by the caller and callee.

**WebRTC (`lib/services/call_service.dart`)**
- Standard Firestore signaling flow: the caller creates the offer and the call doc; the callee listens, sets the remote description and writes the answer; both sides exchange ICE candidates through the subcollections.
- ICE servers live in `lib/config/webrtc_config.dart`: STUN `stun:stun.l.google.com:19302` plus an **optional TURN** entry (empty by default). Explain in the README that STUN-only works on the same Wi-Fi, and that TURN is needed for many mobile networks.
- **Data channel** named `asl` carries JSON messages: `{kind: "sign" | "speech" | "chat", text, at}`.
  - Deaf user: confirmed sign drafts → `sign` messages → shown as subtitles on the other phone.
  - Hearing user: speech-to-text results → `speech` messages → shown as captions on the deaf user's phone.
  - In-call chat → `chat` messages.
- **Known risk:** on Android, `speech_to_text` and the WebRTC microphone may not work at the same time. Test it. If they conflict, when Captions is on the hearing user's side, temporarily disable the outgoing WebRTC audio track while speech-to-text listens, re-enable it afterwards, and show the indicator "Captioning (audio paused)". Document whichever behavior works.
- Handle: callee declines, caller cancels, a missed call after 30 s with no answer, the network dropping, and clean disposal of streams, renderers and listeners.

---

## 10. Content & assets

```
assets/
  models/   asl_mobilenetv2.tflite, labels.txt, yamnet.tflite, yamnet_class_map.csv
  data/     signs.json, phrases.json, words.txt, quick_help.json (optional)
  signs/    A.png … Z.png, plus word frame images (e.g. hello_1.png, hello_2.png)
```

**`signs.json`**: one entry per sign:
`id, label, category (alphabet | greetings | everyday), hands (one | two), handshape, notes, steps[], frames[] (image paths), compareGroup?`
- Create entries for **A–Z** plus about 20 words/phrases (Hello, Thank you, Please, Sorry, Yes, No, Help, Water, Eat, Bathroom, Doctor, Name, Good morning, Goodbye, Friend, Family, Where, What, Deaf, Understand).
- Write short handshape descriptions and steps. **Mark them `"reviewed": false`** so our team checks them for accuracy.
- **Images:** I will supply our own photos/illustrations. Until then, render a clean styled placeholder card (large letter on a light teal background with a hand icon) **whenever an image file is missing**. Do not download images from the internet.

**`phrases.json`**: categories → phrases. Examples to include and extend (about 6–8 per category):
- General: "Please write down what you are saying", "I use ASL", "Thank you", "Please give me a moment", "Please speak slowly and face me"
- Medical: "I need a doctor", "I am in pain", "I am allergic to…", "Please call my emergency contact", "Where does it hurt? Please point"
- Police: "I am deaf. I cannot hear you", "Please write it down", "I am going to reach for my documents", "I do not understand"
- Food: "Can I see the menu?", "Takeaway please", "How much is it?", "No spice please", "The bill please"
- Travel: "Where is this bus going?", "Please tell me when we reach…", "How much is the fare?", "Which platform?"

All content is loaded once by `ContentRepository` (a singleton service).

---

## 11. Project structure

```
lib/
  main.dart                  // entry point, Firebase init (from Phase 4), runApp
  app.dart                   // MaterialApp, theme, routes
  config/                    // thresholds, webrtc_config.dart
  theme/                     // app_colors.dart, app_theme.dart
  models/                    // sign.dart, phrase.dart, user_profile.dart, chat_message.dart,
                             // call_record.dart, sound_event.dart, prediction.dart, quiz_question.dart
  services/                  // about 12 files:
                             // content_repository, local_storage, speech_service (TTS + STT),
                             // sign_classifier (interface + TFLite + demo), image_utils,
                             // prediction_smoother, word_suggester, sound_monitor, alert_effects,
                             // auth_service, chat_service, call_service (WebRTC + signaling + in-call recognition)
  screens/
    shell/                   // home_shell.dart
    profile/                 // profile_screen.dart
    connect/                 // login, register, connect_home, chat, call, incoming_call_dialog
    translate/               // live_translator_screen, large_text_screen
    learn/                   // learn_screen (tabs), lesson_screen, quiz_tab, quiz_result_screen,
                             // camera_practice_tab, progress_tab
    dictionary/              // dictionary_screen, sign_detail_screen, find_by_camera_screen, compare_screen
    sos/                     // sos_screen, emergency_sheet
    alerts/                  // sound_alerts_screen, alert_overlay
  widgets/                   // asl_header, dashed_box, status_badge, sign_card, outlined_action_button,
                             // camera_view, message_bubble, big_text_canvas, sound_meter, permission_gate
tools/                       // convert_model.py, README.md
test/                        // prediction_smoother_test, word_suggester_test, quiz_logic_test
firestore.rules
README.md
LECTURE_MAP.md
VIVA_GUIDE.md
```

---

## 12. Build phases

### Phase 0 — Setup, theme, shell
- `flutter create --org com.group18 --project-name asl_coms .`, then git init.
- Android: `minSdkVersion` 24, app label "ASL Coms". Add permissions as each phase needs them.
- Theme, colors, `AslHeader`, reusable widgets, `HomeShell` with the 6 tabs, the Quick help dialog per page, `ProfileScreen` saved with `shared_preferences`.
- Each tab shows its header and a simple "Coming in Phase X" body.
- **Done when:** the app runs on a phone, all 6 tabs switch, Quick help shows page-specific tips, and Profile saves and reloads after an app restart.

### Phase 1 — Offline content pages
- `ContentRepository`, `signs.json`, `phrases.json`, placeholder sign cards.
- **SOS page:** complete, apart from the Emergency calling/SMS (url_launcher comes in Phase 4; until then, show a SnackBar).
- **Dictionary:** search, filters, grid, detail screen, compare, favorites. "Find by camera" and "Send to chat" show a "coming soon" SnackBar.
- **Learn:** Lessons, Quiz (both question types, results, review mistakes), Progress. Camera Practice shows a placeholder.
- Unit tests for the quiz logic.
- **Done when:** SOS flip/full screen/saved phrases work offline, a full 5-question quiz runs and updates Progress, and dictionary search and filters work together.

### Phase 2 — Sign recognition + Live Translator
- Ask me for the MobileNetV2 weights + training script → `tools/convert_model.py` → `.tflite` + `labels.txt`. Until then, use `MockSignClassifier`.
- `CameraView`, frame conversion, isolate inference, smoother, word suggester (+ tests).
- Live Translator complete, including TTS (Speak), STT (reply mic), Show large, Save.
- Dictionary **Find by camera** and Learn **Camera Practice** using the same classifier.
- iOS/Android camera, microphone and speech permissions with friendly explanations.
- **Done when:** on a real phone, signing letters inside the guide produces stable predictions, Accept/Undo/Clear/space/del work, Speak reads the message aloud, the reply mic turns speech into text, and developer mode shows top-3 with confidences.

### Phase 3 — Sound Alerts
- YAMNet model + class map, `sound_monitor.dart` (app-level), `alert_effects.dart` (vibration, torch, screen flash).
- Sound Alerts page complete, with the alert overlay on any tab, cooldowns and the persisted log.
- Microphone sharing: pause during the STT reply on the Translate page.
- **Done when:** playing a doorbell/siren/smoke-alarm sound from another device triggers the correct alert, Test alert works, the log persists, and switching tabs doesn't stop listening.

### Phase 4 — Firebase, contacts, chat
- Give me the Firebase setup steps and wait. Then: auth screens, `users` docs, presence, contacts, Chats/Calls tabs, chat with replies, read aloud, ASL card sharing (from Dictionary, Translator and SOS saved phrases), `firestore.rules`.
- SOS Emergency: `tel:` and `sms:` (+ optional location).
- **Done when:** two accounts on two phones can add each other, chat in real time, reply to messages and send ASL cards that open the sign detail.

### Phase 5 — Voice & video calls
- `flutter_webrtc`, Firestore signaling, the call screen as specified, the incoming call dialog, data channel subtitles/captions/chat, in-call sign recognition (captureFrame-based), transcripts + callSummary message, call history.
- Pause sound alerts during calls.
- **Done when:** on two phones on the same Wi-Fi, a video call connects both ways; signed letters → Confirm & Share appear as subtitles on the other phone; the hearing user's speech appears as captions; in-call chat works; and after hanging up, the transcript appears in the chat.

### Phase 6 — Polish, tests, docs
- Review accessibility (touch targets, semantics, contrast, text scaling), empty/error/loading states everywhere, consistent spacing.
- Remove debug prints. Make sure all `dispose()` calls are in place.
- **README.md:** features, screenshots placeholders, setup (Flutter, Firebase, models), how to run, how to demo (a 5-minute demo script covering all 6 tabs), known limitations, future work.
- **LECTURE_MAP.md:** a table of each course concept (e.g. `ListView.builder`, `Form` + `GlobalKey`, `Navigator.push`, `TabBar`, `setState`) → the file(s) and widget(s) where it is used, so we can answer evaluator questions quickly.
- **VIVA_GUIDE.md:** for every file in `lib/`: what it does in 2–3 sentences, the key lines to point at, and 2–3 likely evaluator questions with short answers. Group the files into **3 study areas** so each team member can own one:
  1. Connect (Firebase, chat, calls, WebRTC)
  2. Translate + Learn + Dictionary (camera, sign model, smoothing, quiz)
  3. SOS + Alerts + shell/theme/profile (TTS, sound model, alerts, navigation)
- **Final simplicity review:** go through every file in `lib/` against Section 3 and simplify anything clever, long or unclear.
- Confirm the real `.tflite` model is in use (the demo model is only a fallback, with its badge).
- Final `flutter analyze` with zero warnings.

---

## 13. Out of scope / known limits (state these honestly in the README)
- Word-level or continuous sign recognition (the model is letters only; "Words" mode is disabled).
- Push notifications for incoming calls when the app is closed.
- Background sound monitoring when the app is closed.
- Group calls; file/photo attachments.
- Recognition accuracy on live phone cameras will be lower than the model's validation accuracy.

---

## 14. Start now
1. Run `flutter doctor` and tell me if anything is missing.
2. Confirm you have read this whole file: list the 6 tabs, the phase plan, and the 6 most important coding-style rules from Section 3, in about 12 lines.
3. Then begin **Phase 0**.
