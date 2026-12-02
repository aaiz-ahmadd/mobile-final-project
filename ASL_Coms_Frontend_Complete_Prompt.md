# ASL Coms — Complete Frontend (all 6 pages, no backend)

> Read this entire file before writing any code. It finishes the **frontend of the whole app**. The Dictionary page, the Profile page, the theme and the app shell already exist and work. You will build the **5 remaining pages: SOS, Learn, Translate, Alerts and Connect**, as pure frontend with in-memory sample data.

---

## 0. How to work on this build

You are an expert **Flutter/Dart developer**. Our group of three will be **evaluated on this code** and must explain every file line by line, so the code must stay **simple, explicit and easy to understand**.

**Files in this folder**
1. `ASL_Coms_Frontend_Dictionary_Profile_Prompt.md`: the earlier build. **Its Section 3 (coding style) and Section 4 (design system) still apply in full** to everything you write now. Re-read them first.
2. `ASL_Coms_Claude_Code_Prompt.md`: the future full plan (backend, ML, calls). **Reference only.** Its Section 6 has the detailed layout of each page, which you may read, but you must **not** build its backend, camera, ML, Firebase or WebRTC parts.
3. This file: the ACTIVE build.

**Working rules**
1. Work in the **7 steps in Section 9**. After each step:
   - run `dart format .`, `flutter analyze` (zero warnings) and `flutter test`,
   - re-check all new code against **Section 3 of the earlier file** and fix anything that breaks it,
   - give me a short summary: what was built, files added or changed, how to test it on the phone, and the 2–3 files our team should study (3–5 plain-English lines each),
   - commit (see rule 6), end with **"Section 3 check: passed"**, then **stop and wait** until I say **"next"**.
2. **Frontend only. Add no packages.** Use only the Flutter SDK. These SDK libraries are allowed and expected: `dart:async` (`Timer`), `dart:math` (`Random`), and `package:flutter/services.dart` (`Clipboard`, `HapticFeedback`). Add a one-line comment where you first use each.
3. **Never run `flutter clean`.** If packages need restoring, use `flutter pub get`. I build the APK myself, so do not run `flutter build`.
4. Data lives **in memory** (simple singleton store classes, like the existing `ProfileStore` and `FavoritesStore`). Everything resets when the app restarts. That is fine.
5. Work in this existing project. The package name is **`final_project`**, so imports look like `package:final_project/...`. Do not run `flutter create`, do not rename the package, and do not edit, move or delete the `.md` files or `docs/`.
6. Git: commit after each step with a clear message. **Do not add Claude as a co-author and do not add any AI attribution lines (no `Co-Authored-By`, no "Generated with") to commits.**

---

## 1. Honest labelling of anything simulated (important)

Camera, microphone, text-to-speech, calls and accounts cannot work without packages or a backend. For those parts:
- The **screen layout is built fully** and every button is visible.
- Buttons for things we cannot do yet show a short `SnackBar`: "Speaking aloud is coming soon", "Calling is coming soon", and so on.
- Anything that is **simulated** (demo letter strip, test alerts, preview sign-in, sample contacts, sample captions) carries a small **"Demo"** or **"Preview"** `TagPill` or a one-line caption saying what it replaces. **Nothing may pretend to be real.**
- Short placeholder text only ("Image coming soon", "Sample data"). No long filler.

---

## 2. What already exists (reuse it, do not rewrite it)

- **Theme:** `AppColors` (`headerDark`, `primary`, `primaryDark`, `primaryLight`, `background`, `surface`, `border`, `textPrimary`, `textMuted`, `danger`, `success`) and `app_theme.dart`.
- **Widgets:** `AslHeader(title, pageKey, showBackButton, showProfileButton)`, `AppCard`, `DashedBox`, `OutlinedActionButton(label, onPressed, icon)`, `PrimaryButton(label, onPressed, icon)`, `SectionLabel(text)`, `SignCard`, `SignPlaceholderImage(label)`, `TagPill(text)`, `ComingSoonView`.
- **Data:** `allSigns` (A–Z plus 20 words) in `sign_data.dart`, the `Sign` model, `filterSigns`, `FavoritesStore`, `ProfileStore` + `UserProfile`, `quick_help_data.dart` (`quickHelpTipsFor(pageKey)`), `team_data.dart`.
- **Screens:** `HomeShell` (6-tab bar, opens on tab 3 and shows `ComingSoonView` on the others), `DictionaryScreen`, `SignDetailScreen`, `CompareScreen`, `FindByCameraScreen`, `ProfileScreen`.
- Page keys for `AslHeader` and Quick help: `'connect'`, `'translate'`, `'learn'`, `'sos'`, `'alerts'`.
- Every pushed screen uses `AslHeader(showBackButton: true)`, as the Dictionary screens already do.

**Small changes to existing files (do them in the step that needs them)**
- `SignPlaceholderImage`: add an optional `showLabel` (default `true`). When `false`, show the hand icon and a "?" instead of the label, so quiz questions do not reveal the answer.
- `AppColors`: add `warning` (`#F9A825`) and the phrase category colors: medical = `danger`, police `#1565C0`, food `#EF6C00`, travel `#6A1B9A`, general = `primary`, saved = `textMuted`.
- `quick_help_data.dart`: add 4–5 tips for each of the 5 new page keys.
- `HomeShell`: replace each placeholder with the real page. Delete `coming_soon_view.dart` when nothing uses it any more.

---

## 3. Shared pieces to create once

**`lib/data/tab_navigator.dart`** (simple singleton)
```dart
class TabNavigator {
  // The one shared copy. HomeShell gives it the function that switches tabs.
  static final TabNavigator instance = TabNavigator._internal();
  TabNavigator._internal();

  void Function(int index)? goToTab;
}
```
`HomeShell` sets `goToTab` in `initState`, with a comment. Screens call it after `Navigator.popUntil(context, (route) => route.isFirst)` to jump to a tab, for example "Open dictionary".

**`lib/data/phrase_data.dart` + `lib/data/phrase_store.dart`**
- `phrase_data.dart`: built-in phrases for **General, Medical, Police, Food, Travel**, about 6 each. Examples: General "Please write down what you are saying", "I use ASL", "Thank you", "Please speak slowly and face me"; Medical "I need a doctor", "I am in pain", "Please call my emergency contact"; Police "I am deaf. I cannot hear you", "I am going to reach for my documents"; Food "Can I see the menu?", "The bill please", "No spice please"; Travel "Where is this bus going?", "How much is the fare?", "Which platform?".
- `PhraseStore` singleton: `List<String> savedPhrases`, `addSavedPhrase(text)` (ignores empty or duplicate text and returns true if added), `removeSavedPhrase(text)`. Shared by SOS and Translate.

**`lib/screens/shared/large_text_screen.dart`**: a full-screen white page with the message auto-sized to fill it (use a small `_fontSizeForLength` helper with `if / else`, no clever scaling), a **Flip 180°** button (`RotatedBox(quarterTurns: 2)`) and a **Close** button. Tapping the text also closes it. Used by SOS ("Full screen") and Translate ("Show large").

**`lib/screens/shared/fingerspell_screen.dart`**: "Show in ASL". Takes a text, keeps only letters A–Z, and steps through them one per second with `Timer.periodic` (cancel it in `dispose()`), showing `SignPlaceholderImage` for each letter, the progress ("3 of 5") and **Replay**, **Previous** and **Next** buttons. Letters come from `allSigns`. Skip spaces with a short pause label. Used by SOS and Translate.

**`lib/widgets/contact_picker_sheet.dart`**: a function `showContactPicker(BuildContext context)` that opens a bottom sheet with the contact list and returns the chosen `Contact?`. If the user is not signed in, it shows a SnackBar "Sign in on the Connect tab first" and returns null. Used in Step 5 and Step 6.

---

## 4. SOS page (Step 1)

**Files:** `screens/sos/sos_screen.dart`, `screens/sos/emergency_sheet.dart`, `widgets/phrase_button.dart`, plus the shared pieces from Section 3.

Layout, top to bottom (build fast and high-contrast, minimum 48px touch targets):
1. `AslHeader('Emergency Communicator', pageKey: 'sos')`.
2. **ID badge:** a large card, white bold text on `danger` red, showing `ProfileStore.instance.currentProfile.badgeText`. Read it when the screen builds.
3. **Message canvas:** a big `AppCard` (min height about 160) showing the current message in large text, sized with the same `_fontSizeForLength` helper. Empty text shows "Tap a phrase or type a message". Wrap it in `RotatedBox` when flipped.
4. A `TextField` ("Type or edit a message") controlling the canvas text, updated with `setState` in `onChanged`.
5. **Action row:** **Speak** (SnackBar "Speaking aloud is coming soon"), **Full screen** (push `LargeTextScreen`), **Flip 180°** (toggle a bool; the canvas rotates), **Show in ASL** (push `FingerspellScreen`). Disable Full screen and Show in ASL when the text is empty.
6. **Quick phrases:** category chips **General / Medical / Police / Food / Travel / Saved** (selected = `primaryDark`) and a 2-column `GridView.builder` of `PhraseButton`s, color-coded by category. Tapping one puts its text on the canvas. For **Saved**: long-press a phrase for an `AlertDialog` to delete it, and show the empty state "No saved phrases yet. Write a message and tap Save phrase."
7. **Bottom row:** **Save phrase** (adds the text to `PhraseStore`, with SnackBars "Phrase saved" / "Already saved" / "Write a message first"), **Clear**, and a big red **Emergency** button.
8. **Emergency** → `showModalBottomSheet` (`emergency_sheet.dart`):
   - Big buttons **Call 1122 (Rescue)** and **Call 15 (Police)** → SnackBar "Calling is coming soon".
   - **Text emergency contact:** if the profile has a contact phone, show "Text <name> (<phone>)" with the message preview "I am deaf and need help." (button → SnackBar "Texting is coming soon"). If not, show "No emergency contact yet" and an **Open Profile** button (`Navigator.push` to `ProfileScreen`).

**Done when:** all of it works offline; the badge shows the saved profile text; Flip, Full screen and Show in ASL work; phrases save to the Saved chip and delete with long-press; the Emergency sheet reacts to whether the profile has a contact.

---

## 5. Learn page (Step 2)

**Files:** `screens/learn/learn_screen.dart`, `lessons_tab.dart`, `lesson_screen.dart`, `quiz_tab.dart`, `quiz_result_screen.dart`, `camera_practice_view.dart`, `camera_practice_screen.dart`, `progress_tab.dart`; `models/quiz_question.dart`; `data/quiz_builder.dart`; `data/progress_store.dart`.

`LearnScreen`: `DefaultTabController` with the header, a `TabBar` (**Lessons / Quiz / Camera Practice / Progress**) and a `TabBarView`.

- **Lessons tab:** three cards (Alphabet, Greetings, Everyday Phrases) with a sign count. Tap → `LessonScreen(category)`: a `PageView` through that category's signs (`SignPlaceholderImage`, name, `TagPill`s, notes, numbered steps), **Previous / Next**, "3 of 26", and **Practice this sign** (letters only → push `CameraPracticeScreen(letter)`; for words, SnackBar "Practice is available for letters only").
- **Quiz tab:**
  - Setup card: category `DropdownButton` (Alphabet / Greetings / Everyday), difficulty `DropdownButton` (Beginner / Intermediate), **Start quiz**.
  - Question view: "Question 1 of 5", score, `LinearProgressIndicator`, a question card with `SignPlaceholderImage(showLabel: false)` and the caption "Sign image coming soon", the prompt ("Which letter does this sign represent?" for the alphabet, "Which word…" otherwise), and a 2×2 `GridView.builder` of answer buttons. **Submit answer** colors the right answer green and a wrong pick red, then **Next**. After question 5, push `QuizResultScreen`.
  - The reverse question type ("Which sign is the letter K?" with picture options) is **not built yet**, because pictures without real images cannot be told apart. Mention that in the README as future work.
- **`quiz_builder.dart`** (pure logic, easy to explain): `buildQuiz(category, difficulty, count, Random random)` returns a `List<QuizQuestion>`. Each question has the correct sign, 4 unique answer options (correct one included, shuffled with the passed `Random`) and the index of the correct option. **Beginner** takes wrong options from the same category. **Intermediate** takes them from the same `compareGroup` first (look-alike letters), then fills from the category. Add `test/quiz_builder_test.dart` (5 questions, 4 unique options, the correct sign is always among the options, intermediate prefers the compare group).
- **`QuizResultScreen`:** "Score 4 / 5", **Review mistakes** (a list of wrong answers showing the question sign and the correct answer), **Retry** (same settings, new questions), **Open dictionary** (`Navigator.popUntil` first route, then `TabNavigator.instance.goToTab?.call(3)`). Saving the attempt to `ProgressStore` happens when the quiz finishes.
- **Camera Practice tab** (`CameraPracticeView(initialLetter)`, also pushed by `CameraPracticeScreen`): the target letter large, its `SignPlaceholderImage`, a `DashedBox` camera area ("Camera practice coming soon"), a status pill "Camera off", and **Previous letter / Skip / Next letter** buttons that really move through A–Z.
- **Progress tab:** reads `ProgressStore`: quizzes taken, best score, average accuracy %, and the **weakest letters** (signs with the most wrong answers, top 5, as a list). **Reset progress** with an `AlertDialog` confirm. Empty state: "No quizzes yet. Take a quiz to see your progress here."
- `ProgressStore` (singleton): a list of plain `QuizAttempt` objects (category, difficulty, score, total) and a `Map<String, int>` of mistakes per sign id.

**Done when:** a full 5-question quiz runs in both difficulties; results and Review mistakes are correct; Progress updates after each quiz and resets; Lessons and the Camera Practice letter stepper work; `flutter test` passes.

---

## 6. Translate page (Step 3)

**Files:** `screens/translate/live_translator_screen.dart`; `widgets/status_badge.dart`; `data/word_list.dart`; `data/word_suggester.dart` + `test/word_suggester_test.dart`.

Layout, top to bottom, matching our mockup:
1. `AslHeader('Live Translator', pageKey: 'translate')`.
2. **Mode chips:** **Alphabet** (selected) and **Words** (disabled, labelled "soon"), and a **Situation** `DropdownButton` (General / Restaurant / Campus / Transport).
3. **Camera area:** a `DashedBox` with a camera-off icon, "Camera preview coming soon" and a hand-framing hint, plus a `StatusBadge` (**Paused** in grey, **Ready** in green). **Start / Pause** only switches that status. **Flip camera** → SnackBar "Camera is coming soon".
4. **Demo input card** (label it "Demo input: replaces the camera until the sign model is added", with a `TagPill('Demo')`): a horizontal `ListView.builder` of small buttons **A–Z, Space, Del**. Tapping one sets the live prediction. If the status is Paused, show a SnackBar "Press Start first".
5. **Live prediction card:** the current letter in a large pill (or "—"), **Accept letter**, and **Alternative: X** (X = another letter from the same `compareGroup`; hide the button if there is none). Accepting adds the letter to the message. **Space** adds a space and **Del** removes the last character.
6. **Word suggestions:** up to 3 `ActionChip`s from `suggestWords(partialWord, situation)`. Tapping one replaces the partial word and adds a space.
7. **Confirmed message:** an editable `TextField`. Buttons: **Undo** (restores the previous message from a simple history list), **Clear**, **Show large** (`LargeTextScreen`), **Speak** (SnackBar "Speaking aloud is coming soon"), **Share to chat** (`showContactPicker`, then add a text message to that chat in `ChatStore`; the chat store is created in Step 5, so until then show the SnackBar "Chat is coming soon" and wire it in Step 5), **Save** (`PhraseStore.addSavedPhrase`, SnackBar "Saved. Find it on the SOS page under Saved").
8. **Situation quick phrases:** 3–4 chips for the chosen situation (Restaurant: "Can I see the menu?", "Water please", "The bill please"; Campus: "Where is the library?", "Which room is this?"; Transport: "Where is this bus going?", "How much is the fare?"; General: "Hello", "Thank you"). Tapping one puts it in the confirmed message.
9. **Other person's reply:** a `TextField` "Type a reply…" and a **mic** `IconButton` (SnackBar "Speech to text is coming soon"). A typed reply appears in a highlighted card with a **Show in ASL** button (`FingerspellScreen`).

**`word_suggester.dart`** (pure logic): `suggestWords(String partialWord, String situation)` returns up to 3 words from `word_list.dart` (about 150 common English words as a plain `const List<String>`) that start with `partialWord` (case-insensitive), with situation words first (a small `Map<String, List<String>>` of 8–10 words per situation) and then list order. An empty partial word returns an empty list. The test covers prefix matching, the situation priority, the limit of 3 and the empty case.

**Done when:** with Start pressed you can spell HELLO using the demo strip; Accept, Alternative, Space, Del, Undo and Clear all work; suggestions update live; Show large, Show in ASL and Save work; `flutter test` passes.

---

## 7. Alerts page (Step 4)

**Files:** `screens/alerts/sound_alerts_screen.dart`, `screens/alerts/alert_overlay_screen.dart`; `widgets/sound_meter.dart`; `models/sound_event.dart`; `data/sound_categories.dart`; `data/alert_store.dart`.

`sound_categories.dart`: a plain list of 6 categories with an id, a label, an icon and a color: **Smoke / Fire alarm**, **Siren**, **Doorbell**, **Knocking**, **Baby crying**, **Shouting**.

Layout, top to bottom:
1. `AslHeader('Sound Alerts', pageKey: 'alerts')`.
2. **Listening card:** a large **Start listening / Stop listening** button (toggles `AlertStore.isListening`), a status line ("Not listening" / "Listening…") and a `TagPill('Preview')` with the caption "Microphone detection comes in a later version".
3. **Sound meter:** `SoundMeter` is a `CustomPaint` widget that draws a row of bars from a `List<double> levels`. For now all levels stay low and flat, with the caption "Live level appears when sound detection is added". (No fake moving bars.)
4. **Sound categories:** a `SwitchListTile` per category, stored in `AlertStore`.
5. **Alert style card:** a **Vibration strength** `Slider` (Light / Medium / Strong label from a helper), a **Flash speed** `Slider` (Slow / Normal / Fast), a **Screen flash** `Switch`, and a disabled **Flashlight** `Switch` with the subtitle "Comes with the sound detection update".
6. **Test alert:** a category `DropdownButton` and a **Test alert** button → `Navigator.push` to `AlertOverlayScreen(category)`.
7. **Recent sounds log:** a `ListView.builder` (`shrinkWrap`) of the last 50 entries (icon, category, a "Test" tag, time as `hh:mm`). **Clear log** with an `AlertDialog` confirm. Empty state: "No sounds yet."

**`AlertOverlayScreen`:** a full-screen page whose background alternates between the category color and white using `Timer.periodic` (interval from the flash speed; if Screen flash is off, keep a solid color). It shows a large icon, the category name in huge text, the time, and a big **Dismiss** button. It also buzzes the phone with `HapticFeedback` on the same timer (`lightImpact`, `mediumImpact` or `heavyImpact` depending on the vibration strength). Cancel the timer in `dispose()`. Opening it adds an entry to the log (`AlertStore.addEvent`). Add a comment that real sound detection will open this same screen later.

**Done when:** Test alert opens the flashing screen with vibration for each category; Dismiss closes it and the log gains an entry; the switches and sliders keep their values while the app is open; Clear log works.

---

## 8. Connect page (Steps 5 and 6)

**Files:** `screens/connect/connect_screen.dart` (the gate), `login_screen.dart`, `register_screen.dart`, `connect_home_screen.dart`, `chat_screen.dart`, `call_screen.dart`; `models/contact.dart`, `chat_message.dart`, `call_record.dart`; `data/auth_store.dart`, `data/chat_store.dart`.

### Step 5: sign-in, contacts and chat
- **`ConnectScreen`** shows `LoginScreen` when `AuthStore.instance.isSignedIn` is false, otherwise `ConnectHomeScreen`. Include a visible banner: "Preview: no real account yet. Any valid email and password works. Real sign-in comes with Firebase."
- **`LoginScreen`**: a `Form` with `GlobalKey<FormState>` (email: simple `RegExp`, with a comment; password: at least 6 characters), **Sign in**, and a link to **Create account**.
- **`RegisterScreen`**: name, email, hearing status `DropdownButton`, password, confirm password (must match). On success, sign in and go back to the gate.
- **`AuthStore`**: `isSignedIn`, `email`, `signIn(email, name)`, `signOut()`.
- **Profile page change:** in `profile_screen.dart`, find the disabled `ListTile` titled "Sign-in and account — coming soon". When signed in, show "Signed in as <email>" and a **Sign out** button (with an `AlertDialog` confirm); when not, show "Sign in on the Connect tab".
- **`ChatStore`** (singleton, plain data classes): 4 sample contacts (Sara, Ayesha, Hamza, Maryam; each with a hearing status and a sample "Online" or "Last seen" line), messages per contact, and call records. Sara starts with the two messages from our storyboard ("Shall we meet tomorrow?" / "Yes, at the library."). Message types: `text`, `aslCard` (carries a sign id), `callSummary` (carries a duration and transcript lines). Messages can quote a reply (`replyToText`). Mark all sample data with a "Sample data" caption on the screen.
- **`ConnectHomeScreen`:** header, a search `TextField` that filters contacts with a loop, a `DefaultTabController` with **Chats / Calls**. Chats: `ListView.builder` of `ListTile`s (`CircleAvatar` with initials, name, last message, time, hearing-status `TagPill`). Calls: the call history (type, direction, duration). A **FloatingActionButton** "Add contact" → `AlertDialog` with an email field (validated) that adds a contact named from the email prefix. Empty states for every list.
- **`ChatScreen`:** a `Scaffold` with an `AppBar` (avatar, name, status line, **Voice call** and **Video call** icon buttons; both open `CallScreen` in Step 6, and until then show a SnackBar). Messages in a reversed `ListView.builder` with left/right bubbles and times. **Long-press** a message → bottom sheet: **Reply** (quoted preview above the composer with a close button), **Read aloud** (SnackBar "Speaking aloud is coming soon"), **Copy** (`Clipboard.setData`, SnackBar "Copied"). Composer: `TextField` + **Send**, and **Attach** → bottom sheet with **Share ASL card** (pick a sign from a scrollable list of `allSigns`; sends an `aslCard`) and **Share saved phrase** (pick from `PhraseStore`). An `aslCard` message shows a small `SignPlaceholderImage` with the label, and tapping it opens `SignDetailScreen`. A `callSummary` message shows "Video call · 02:14" and a **View transcript** button (`AlertDialog` listing the lines). **No fake auto-replies.**
- **Wire Translate's "Share to chat"** now (add the text message to the chosen chat) and Dictionary's **Send to chat** on `SignDetailScreen` (in `sign_detail_screen.dart`, replace the "Chat is coming soon" SnackBar; pick a contact with `showContactPicker`, send an `aslCard`, SnackBar "Sent to <name>").

### Step 6: the call screen and final wiring
**`CallScreen(contact, isVideo)`**, following our wireframe (build it from small widgets, no file over about 300 lines):
- Top status line: "<name> · Simulated connection · 02:14" with a real call timer (`Timer.periodic`, `mm:ss`).
- **Remote video** `DashedBox` ("Remote video placeholder: face and hands stay visible"), a small **self-preview** box ("My camera"). For a voice call, hide both and show a large `CircleAvatar`.
- **My recognition card** (shown when **Signs: On**): "Mode: Alphabet", a status text ("Recognizing…" / "Draft ready" / "Sent ✓"), an editable **Draft** `TextField` (hint "Type to try it, signs will fill this later", with a `TagPill('Demo')`), and **Confirm & Share**, which adds the draft to the captions list as "You (signs): HELLO" and clears the draft.
- **Captions card** (shown when **Captions: On**): "<name> · Speech captions" showing the latest caption. Start it with the sample line "Hi Alex, how are you?" and a "Sample caption" label.
- **Control rows:** **Mic On/Off**, **Video On/Off**, **Flip** (SnackBar "Camera is coming soon"), **End call** (red); **Signs: On/Off**, **Captions: On/Off**.
- **Chat during call:** an `ExpansionTile` with the recent messages of that chat, an input and **Send** (messages go into the same chat thread).
- **End call** (and the back button) pops the screen, adds a `CallRecord` to the Calls tab and a `callSummary` message to the chat with the transcript (shared signs and chat lines with times).
- Hook up the **Voice call / Video call** buttons in `ChatScreen`.

**Final wiring in Step 6:**
- Dictionary **Try this sign** (in `sign_detail_screen.dart`, currently the SnackBar "Practice mode is coming soon") → for letters push `CameraPracticeScreen(letter)`; for words, SnackBar "Practice is available for letters only".
- Add Quick help tips for the 5 new pages.
- Update `README.md` (new pages, what is a demo or preview, what still needs a backend, ML or packages, future work).

---

## 9. Build steps

1. **Step 1: SOS** + the shared pieces (`TabNavigator`, phrases, `LargeTextScreen`, `FingerspellScreen`, colors) and the `HomeShell` change for SOS.
2. **Step 2: Learn** (+ `showLabel` on `SignPlaceholderImage`, quiz tests).
3. **Step 3: Translate** (+ word suggester and its tests).
4. **Step 4: Alerts**.
5. **Step 5: Connect part 1** (sign-in preview, contacts, chat, Profile account tile, Share to chat from Translate and Dictionary).
6. **Step 6: Connect part 2** (call screen) + final wiring of Try this sign and Quick help.
7. **Step 7: Polish and review.** A full simplicity review of every file against Section 3. Check that every screen has empty states and that every controller and `Timer` is disposed. Delete unused files (`coming_soon_view.dart` if still unused). Finish the README. Zero `flutter analyze` warnings and passing `flutter test`.

Each step is done only when its **"Done when"** list above is true. I will test each step on my phone before saying "next".

---

## 10. Start now
1. Run `git status` and `git log --oneline -5` and tell me what you see.
2. Read the three `.md` files. In about 10 lines, confirm: what you will build in this run, what stays a demo or preview, what you must not do (packages, `flutter clean`, backend, co-author lines), and the 6 most important coding-style rules from Section 3 of the earlier file.
3. Then begin **Step 1 (SOS)**.
