# ASL Coms — Frontend Build: Dictionary Page + Profile Page Only

> Read this entire file before writing any code. In this build you implement **frontend only**, and **only two pages: Dictionary and Profile**. Everything else is a small placeholder.

---

## 0. How to work on this build

You are an expert **Flutter/Dart developer** building part of **ASL Coms**, a university group project for a Mobile Application Development course. Our group will be **evaluated on this code** and must explain it line by line, so the code must be **simple, explicit and easy to understand** (Section 3 is the most important section).

**Working rules**
1. Work in the **3 steps in Section 9**. After each step:
   - run `dart format .` and `flutter analyze` (fix every error and warning),
   - make sure the app runs,
   - re-check all new code against **Section 3** and fix anything that breaks it,
   - give me a short summary: what was built, files added, how to test it, and the 2–3 files our team should study, each with a 3–5 line plain-English explanation,
   - end with **"Section 3 check: passed"**, then **stop and wait** until I say **"next"**.
2. **Frontend only.** Do **not** add Firebase, camera, ML/TFLite, text-to-speech, speech-to-text, networking or any storage package. **Add no external packages at all.** Use only the Flutter SDK and built-in Material icons.
3. Data lives **in memory** (simple Dart lists and singleton classes). It resets when the app restarts, which is fine for this build.
4. If a `docs/` folder exists, look in it. `Group18_ASM1.pdf` page 2 is our **Dictionary mockup**; match its look.
5. If a file named `ASL_Coms_Claude_Code_Prompt.md` exists, it is the **future full plan**. Do not implement anything from it except what this file asks for, but keep names and structure compatible with it.
6. Git: initialize a repo and commit after each step with a clear message. **Do not add Claude as a co-author and do not add any AI attribution lines (no `Co-Authored-By`, no "Generated with") to commits.**

---

## 1. Project context (short)

- **App name:** ASL Coms (use this exact name everywhere).
- **Team (Group 18):** Muhammad Bilal (BSCS25073), Aaiz Ahmad (BSCS25083), Ahmar Hammad (BSCS25097).
- **What the app is:** an American Sign Language (ASL) translation and accessibility app for deaf and hard-of-hearing users. The full app will have 6 tabs: Connect, Translate, Learn, Dictionary, SOS and Alerts.
- **This build:** the app shell (header + 6-tab bottom bar), plus the full **Dictionary** UI and the full **Profile** UI. The other 5 tabs show a small "Coming soon" placeholder.

---

## 2. What to build and what NOT to build

| Build fully (frontend) | Placeholder only (small) | Do not build |
|---|---|---|
| Theme + reusable widgets | Connect, Translate, Learn, SOS, Alerts tabs | Firebase / login / chat |
| App shell: header, Quick help, 6-tab bar | "Find by camera" screen | Camera, ML, sound detection |
| Dictionary: search, filters, grid, detail, compare, favorites | Sign images (styled placeholder cards) | Text-to-speech, speech-to-text |
| Profile: form, badge preview, settings, about | "Try this sign", "Send to chat" buttons (SnackBar) | Saving to disk (shared_preferences) |
|  | Sign notes and steps (short placeholder text) | Any external package |

**Placeholder rules ("small placeholders")**
- Keep placeholder text **short**: one line, e.g. "Coming soon", "Image coming soon", "Notes coming soon".
- Placeholders must look clean and match the design (not grey debug boxes).
- Buttons for future features stay visible but show a `SnackBar`, e.g. "Chat is coming soon".

---

## 3. Coding style — simple, explicit, no shortcuts (MOST IMPORTANT)

The code must be easy for students to read and explain. Whenever there is a choice between short/clever and longer/obvious, **choose longer and obvious**.

### 3.1 Course concepts to use visibly
- Widget tree: `MaterialApp`, `Scaffold`, `AppBar`, `Column`, `Row`, `Stack`, `Positioned`, `Padding`, `Expanded`, `Center`
- State: `StatelessWidget` vs `StatefulWidget` with `setState()`. **No** Provider, Riverpod, Bloc or GetX.
- Lists & grids: `ListView.builder`, `GridView.builder`, `Card`, `ListTile`, `CircleAvatar`, `Divider`
- Inputs: `TextField`, `TextFormField`, `Form` + `GlobalKey<FormState>` with validators, `ElevatedButton`, `DropdownButton`, `Slider`, `Switch`, `GestureDetector`, `SnackBar`, `AlertDialog`
- Navigation: `Navigator.push` with `MaterialPageRoute`, `Navigator.pop`, and the bottom navigation bar

### 3.2 Writing rules
- **Explicit types:** `String name = '';`, `int frameIndex = 0;`, `List<Sign> results = [];`, `final String label;`. Avoid `var` and `dynamic`.
- **Full names:** `selectedSignId`, `searchText`, `isFavorite`. Never `s`, `tmp`, `res`, `val`.
- **Control flow:** plain `if / else` and normal `for` / `for-in` loops. A single short ternary is fine for picking text or a color. **Never nest ternaries**; write a small helper method instead.
- **No chained collection calls** (`.where().map().toList()`), no `fold`, `reduce` or `expand`. Build results with a loop.
- **Functions:** full `{ }` bodies with `return`. Arrow `=>` only for one-line callbacks like `onPressed: () => _openCompare()`. One method does one job, ideally under 30 lines.
- **Split big `build()` methods** into `_buildSearchBar()`, `_buildFilterChips()` and so on, or into small widget classes.
- **Comments:** every file starts with a 2–4 line comment explaining its purpose. Every class and method gets a one-line comment. Anything non-obvious gets a plain-English comment explaining **why**.
- **Null safety:** check with `if (value != null)`. `??` only for a simple default. Use `!` only right after a null check, with a comment.
- **Avoid:** cascades (`..`), extension methods, mixins (except ones Flutter requires, with a comment), custom generics, typedefs, Dart 3 records/patterns/switch expressions/sealed classes, spread (`...`) and collection-`for` in widget lists, code generation. A simple collection-`if` is fine: `if (results.isEmpty) _buildEmptyState(),`.
- **Async:** this build needs almost none. If you `await Navigator.push(...)`, check `if (!mounted) return;` before `setState`.
- **Dispose** every `TextEditingController` and `Timer` in `dispose()`.
- Put fixed values (colors, sizes, option lists) in constants files, not scattered through the code.

### 3.3 No shortcuts
- **Build every screen by hand** with core Flutter widgets. No UI kits and no copy-pasted templates.
- **No packages** in this build. A dashed border is drawn with a small `CustomPainter` that you write.
- No `// ignore:` lint suppressions, no `TODO`s, no commented-out code, no `print` calls.
- No copy-paste duplication. Repeated UI becomes one reusable widget in `lib/widgets/`.
- Validate every form input.
- Every list has an empty state (e.g. "No signs found. Try another search.").

### 3.4 Keep the architecture small
- Model classes are plain: fields and a constructor (add `copyWith` only if really needed, and explain it).
- In-memory stores are simple singletons:
  ```dart
  class FavoritesStore {
    // The one shared copy of the favorites list for the whole app.
    static final FavoritesStore instance = FavoritesStore._internal();
    FavoritesStore._internal();

    final List<String> favoriteSignIds = [];
  }
  ```
- Pure logic (the sign filter) goes in its own small file with a unit test.

### 3.5 Style example
```dart
// ✅ PREFERRED
/// Returns the signs that match the search text, category, hands and favorites filters.
List<Sign> filterSigns(List<Sign> allSigns, String searchText, String category, String hands, List<String> favoriteIds) {
  List<Sign> results = [];
  String query = searchText.trim().toLowerCase();
  for (Sign sign in allSigns) {
    bool matchesSearch = sign.label.toLowerCase().contains(query);
    bool matchesCategory = _matchesCategory(sign, category, favoriteIds);
    bool matchesHands = (hands == 'any') || (sign.hands == hands);
    if (matchesSearch && matchesCategory && matchesHands) {
      results.add(sign);
    }
  }
  return results;
}

// ❌ AVOID
// final r = all.where((s) => s.label.toLowerCase().contains(q) && (h == 'any' || s.hands == h)).toList();
```

---

## 4. Design system (match our mockups)

Create `lib/theme/app_colors.dart` and `lib/theme/app_theme.dart`.

| Token | Hex | Use |
|---|---|---|
| headerDark | `#1B3A3D` → `#2C5559` (gradient) | page header background |
| primary | `#3B8689` | main filled buttons |
| primaryDark | `#1F4A4D` | selected chips, selected cards |
| primaryLight | `#E6F0F0` | placeholder image backgrounds |
| background | `#F4F6F6` | scaffold background |
| surface | `#FFFFFF` | cards |
| border | `#D9DEDF` | card and button outlines |
| textPrimary | `#16211F` | main text |
| textMuted | `#5F6B6A` | hints, helper text |
| danger | `#C62828` | SOS tab, errors, the ID badge |
| success | `#2E7D32` | "Saved" confirmations |

**Reusable widgets (`lib/widgets/`)**
- `AslHeader`: dark teal gradient header inside a `SafeArea`.
  - Top row: small "ASL COMS" label (white70) on the left; on the right, two white outlined pill buttons, **Quick help** and **Profile**.
  - Below: the large bold white page title.
  - Optional parameters: `showBackButton` (for pushed screens) and `showProfileButton` (false on the Profile screen itself).
- `OutlinedActionButton`: white fill, 1px border, radius 10, min height 48, dark text, optional icon.
- `PrimaryButton`: filled `primary`, white text, radius 10, min height 48.
- `DashedBox`: rounded box with a dashed border, drawn by a small `CustomPainter`.
- `SignPlaceholderImage`: `primaryLight` background, a faded `Icons.back_hand_outlined`, the sign's label in large bold text, and a tiny "Image coming soon" caption. Used everywhere a sign image would go.
- `SignCard`: a grid card containing `SignPlaceholderImage` + label. White with a border normally; `primaryDark` with white text when selected.
- `SectionLabel`: small bold section title.
- `ComingSoonView`: centered icon + "Coming soon" + one short line describing the page. Used by the 5 placeholder tabs.

Cards: white, radius 16, 1px border, almost no shadow, padding 12–16. Page body: scrollable, 16px padding, 12px spacing between sections. Touch targets at least 48×48. Every icon-only button gets a `tooltip`.

---

## 5. App shell

`HomeShell` (`StatefulWidget`) holds a Material 3 `NavigationBar` with **6 destinations**, labels always shown:

| # | Label | Icon | Body in this build |
|---|---|---|---|
| 0 | Connect | `Icons.forum_outlined` | `ComingSoonView` — "Chat and video calls with live sign captions." |
| 1 | Translate | `Icons.sign_language` | `ComingSoonView` — "Live camera sign-to-text translation." |
| 2 | Learn | `Icons.school_outlined` | `ComingSoonView` — "Lessons, quizzes and camera practice." |
| 3 | Dictionary | `Icons.menu_book_outlined` | **DictionaryScreen (full)** |
| 4 | SOS | `Icons.sos` (**red** icon) | `ComingSoonView` — "Emergency phrases and I AM DEAF badge." |
| 5 | Alerts | `Icons.hearing` | `ComingSoonView` — "Sound alerts for alarms, sirens and doorbells." |

- The app **opens on the Dictionary tab** (index 3).
- Every tab shows `AslHeader` with its page title (Communication Hub, Live Translator, Learn & Practice, ASL Dictionary, Emergency Communicator, Sound Alerts).
- Switch the body with a simple method that returns the right page for `_selectedIndex`.
- **Quick help** → `AlertDialog`: 4–5 tips for Dictionary and Profile; for the other tabs, one line: "Help for this page is coming soon." Keep the tips in `lib/data/quick_help_data.dart`.
- **Profile** → `Navigator.push` to `ProfileScreen`.

---

## 6. Dictionary page

**Files:** `screens/dictionary/dictionary_screen.dart`, `sign_detail_screen.dart`, `compare_screen.dart`, `find_by_camera_screen.dart`

### 6.1 Data — `lib/models/sign.dart` + `lib/data/sign_data.dart`
```dart
class Sign {
  final String id;           // e.g. 'a', 'hello'
  final String label;        // e.g. 'A', 'Hello'
  final String category;     // 'alphabet', 'greetings' or 'everyday'
  final String hands;        // 'one' or 'two'
  final int frameCount;      // letters: 1, words: 3
  final String notes;        // short placeholder text
  final List<String> steps;  // 2–3 short placeholder steps
  final String compareGroup; // e.g. 'asetmn', or '' if none
  // constructor ...
}
```
`sign_data.dart` holds `List<Sign> allSigns`:
- **A–Z:** category `alphabet`, hands `one`, frameCount `1`. Compare groups: A/S/E/T/M/N, U/V/R, K/P, G/Q/H, I/J, D/Z, C/O.
- **20 words:**
  - greetings: Hello, Good morning, Goodbye, Thank you, Please, Sorry
  - everyday: Yes, No, Help, Water, Eat, Bathroom, Doctor, Name, Friend, Family, Where, What, Deaf, Understand
  - Mark one- or two-handed as best you know and **list the hands values in your summary so our team can verify them**.
- **Notes and steps are short placeholders:** notes = "Handshape notes coming soon."; steps = "Step 1 – coming soon", "Step 2 – coming soon".

### 6.2 Filter logic — `lib/data/sign_filter.dart`
A pure function `filterSigns(allSigns, searchText, category, hands, favoriteIds)` written in the style of Section 3.5:
- `category`: `all`, `alphabet`, `words` (= greetings + everyday) or `favorites`
- `hands`: `any`, `one` or `two`
- Search matches the label, case-insensitive, ignoring surrounding spaces.

Add `test/sign_filter_test.dart` with 5–6 simple tests (search only, alphabet only, words only, favorites, hands filter, no results).

### 6.3 DictionaryScreen (`StatefulWidget`), top to bottom, matching the mockup
1. `AslHeader` titled "ASL Dictionary".
2. Search `TextField` (hint "Search a letter or word…", search icon, clear button when not empty). Results update as you type.
3. Category chips row: **All / Alphabet / Words / Favorites**. Selected = `primaryDark` with white text.
4. Row: **Hands** `DropdownButton` (Any / One-handed / Two-handed) + a small result count ("26 signs").
5. Row of two `OutlinedActionButton`s: **Find by camera** (`Icons.camera_alt_outlined`) and **Compare** (`Icons.compare_arrows`).
6. `GridView.builder` with **3 columns** of `SignCard`s (`shrinkWrap: true`, `NeverScrollableScrollPhysics` inside the scrolling page). The last-opened card is highlighted.
7. Empty state when there are no results; for Favorites: "No favorites yet. Tap ♥ on a sign to save it."

Behavior:
- Tapping a card saves its id as selected, then `await Navigator.push(...)` to `SignDetailScreen`. When the user comes back, call `setState` so favorites changes show up.
- **Find by camera** → push `FindByCameraScreen`.
- **Compare** → push `CompareScreen` with no preselected signs.

### 6.4 SignDetailScreen (`StatefulWidget`)
- `AslHeader` with a back button, titled with the sign's label.
- **Frame viewer:** a large `SignPlaceholderImage` with a caption "Frame 1 of 3".
  - **Previous frame** / **Next frame** buttons, disabled at the first and last frame.
  - **Replay** button: restarts at frame 1 and steps through the frames once per second with `Timer.periodic` (cancel it when it reaches the last frame and in `dispose()`). Hide the frame controls for 1-frame signs.
- Tags row: category tag and hands tag ("One-handed" / "Two-handed").
- "How to sign" card: the placeholder notes and steps (numbered).
- Buttons:
  - **Favorite** (heart outline / filled): toggles the id in `FavoritesStore` and shows a SnackBar ("Added to favorites" / "Removed from favorites").
  - **Try this sign** → SnackBar "Practice mode is coming soon".
  - **Send to chat** → SnackBar "Chat is coming soon".
  - **Compare with similar** (only if `compareGroup` is not empty) → push `CompareScreen` with this sign on the left and the next sign from the same group on the right.

### 6.5 CompareScreen (`StatefulWidget`)
- `AslHeader` with a back button, titled "Compare Signs".
- Two `DropdownButton`s (left sign, right sign) listing every sign label.
- Preset pair chips: **M / N, A / S, U / V, K / P, G / Q, I / J, D / Z, C / O**. Tapping one sets both dropdowns.
- Side by side (`Row` with two `Expanded` cards): `SignPlaceholderImage`, label, hands tag, and short placeholder notes.
- A "How to tell them apart" card: "Comparison notes coming soon."
- If no signs are chosen: a short hint ("Pick two signs to compare"). If both are the same: "Pick two different signs."

### 6.6 FindByCameraScreen (`StatelessWidget`, placeholder)
- `AslHeader` with a back button, titled "Find by Camera".
- `DashedBox` with `Icons.videocam_off_outlined` and "Camera recognition coming soon".
- One line: "Will identify fingerspelled letters A–Z."
- `PrimaryButton` **Back to dictionary** → `Navigator.pop`.

---

## 7. Profile page

**Files:** `screens/profile/profile_screen.dart`, `lib/models/user_profile.dart`, `lib/data/profile_store.dart`

### 7.1 Data
```dart
class UserProfile {
  final String name;                  // '' by default
  final String hearingStatus;         // 'Deaf', 'Hard of hearing' or 'Hearing'
  final String badgeText;             // default below
  final String emergencyContactName;
  final String emergencyContactPhone;
  final String speechLanguage;        // 'English (en-US)' or 'Urdu (ur-PK)'
  final double speechRate;            // 0.25 to 1.0, default 0.5
  final bool developerMode;           // default false
  // constructor ...
}
```
- Default badge text: "I AM DEAF — Please write or type to communicate with me".
- `ProfileStore` (singleton) holds the current `UserProfile` in memory.

### 7.2 ProfileScreen (`StatefulWidget`), top to bottom
1. `AslHeader` with a back button, titled "Profile", **without** the Profile pill.
2. **Profile summary card:** a large `CircleAvatar` with initials (a helper method; "?" if no name), the name (or "Your name"), and a hearing-status tag.
3. **`Form` with `GlobalKey<FormState>`:**
   - **Name** `TextFormField`: required, at least 2 characters.
   - **Hearing status** `DropdownButton`: Deaf / Hard of hearing / Hearing.
   - **ID badge text** `TextFormField`: 2–3 lines, required, max 80 characters, with a character counter.
   - **Live badge preview:** a high-contrast card (white bold text on `danger` red) showing the badge text as you type. Label it "Shown on the SOS page".
   - **Emergency contact name** `TextFormField` (optional).
   - **Emergency contact phone** `TextFormField` (optional; if filled, it must be 10–13 digits with an optional leading `+`). Use a simple `RegExp` with a comment explaining it. If a phone is given, a name is required too.
4. **Speech settings card:**
   - **Speech language** `DropdownButton`: English (en-US) / Urdu (ur-PK).
   - **Speech rate** `Slider` (0.25–1.0) with a label from a helper method: Slow / Normal / Fast.
   - Small note: "Used by text-to-speech in a later version."
5. **Developer mode** `SwitchListTile`, subtitle "Shows model confidence on camera screens (later)".
6. **Save profile** `PrimaryButton`: validates the form; if valid, saves to `ProfileStore`, updates the summary card with `setState`, and shows the SnackBar "Profile saved". If invalid, the field errors are shown.
7. **Reset to defaults** `OutlinedActionButton` → `AlertDialog` ("Reset profile?" with Cancel / Reset). Reset clears the fields back to the defaults.
8. **Account** `ListTile` (disabled look): "Sign-in and account — coming soon".
9. **About card:**
   - "ASL Coms", "Version 1.0.0 (frontend preview)", and a one-line mission sentence.
   - Team credits: `ListView.builder` (`shrinkWrap`) of 3 `ListTile`s with `CircleAvatar` initials, name and roll number, separated by `Divider`s.

- When the screen opens, fill the controllers from `ProfileStore`. Dispose every `TextEditingController`.

---

## 8. Project structure for this build

```
lib/
  main.dart                      // runApp(AslComsApp())
  app.dart                       // MaterialApp, theme, home: HomeShell
  theme/      app_colors.dart, app_theme.dart
  models/     sign.dart, user_profile.dart
  data/       sign_data.dart, sign_filter.dart, quick_help_data.dart,
              favorites_store.dart, profile_store.dart
  screens/
    shell/       home_shell.dart
    dictionary/  dictionary_screen.dart, sign_detail_screen.dart,
                 compare_screen.dart, find_by_camera_screen.dart
    profile/     profile_screen.dart
  widgets/    asl_header.dart, outlined_action_button.dart, primary_button.dart,
              dashed_box.dart, sign_placeholder_image.dart, sign_card.dart,
              section_label.dart, coming_soon_view.dart
test/
  sign_filter_test.dart
```

---

## 9. Build steps

### Step 1 — Setup, theme, shell, placeholders
- `flutter create --org com.group18 --project-name asl_coms .`, then git init.
- App label "ASL Coms". Theme, colors, all widgets in `lib/widgets/`, `HomeShell` with 6 tabs, `ComingSoonView` on the 5 placeholder tabs, a temporary simple Dictionary body, Quick help dialog, and a Profile button that opens an empty `ProfileScreen` scaffold.
- **Done when:** the app runs, opens on Dictionary, all 6 tabs switch with the correct header titles, the SOS icon is red, Quick help works, and Profile opens and goes back.

### Step 2 — Dictionary page
- `Sign` model, `sign_data.dart` (A–Z + 20 words), `sign_filter.dart` + tests, DictionaryScreen, SignDetailScreen, CompareScreen, FindByCameraScreen, `FavoritesStore`.
- **Done when:**
  - search, category chips and the hands dropdown work together, and the count updates;
  - the empty states show;
  - the detail screen frame controls and Replay work on a word sign and are hidden on a letter;
  - favorites toggle and appear under the Favorites chip after going back;
  - Compare presets and dropdowns work;
  - placeholder buttons show SnackBars;
  - `flutter test` passes.

### Step 3 — Profile page + final review
- `UserProfile`, `ProfileStore`, the full `ProfileScreen`.
- Final simplicity review of every file against Section 3.
- Add a short `README.md`: what this build contains, how to run it, and what is a placeholder.
- **Done when:**
  - validation errors show for an empty name, a bad phone, or a phone without a name;
  - the badge preview updates live;
  - Save updates the summary card and shows a SnackBar;
  - Reset asks for confirmation;
  - the saved values are still there after leaving and reopening Profile (while the app is open);
  - `flutter analyze` shows zero warnings.

---

## 10. Start now
1. Run `flutter doctor` and tell me if anything is missing.
2. Confirm you have read this file: in about 10 lines, list what you will build, what stays a placeholder, and the 6 most important coding-style rules from Section 3.
3. Then begin **Step 1**.
