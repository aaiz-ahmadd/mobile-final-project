# ASL Coms — manual test checklist (real phone)

Run through this list on a real Android phone before the demo. The
automated tests in `test/` already cover the logic and the button
behaviour, so this list concentrates on the things only a phone can show:
the real screen size, scrolling, the keyboard, rotation, vibration and the
flashing alert.

Build and install:

```bash
flutter pub get
flutter run        # or build the APK yourself
```

Tick a box only when what you see matches the **Expect** column.

---

## 0. First look (whole app)

| # | Do this | Expect |
|---|---|---|
| 0.1 | Open the app | It opens on the **Dictionary** tab with the dark teal header |
| 0.2 | Look at the bottom bar | Six tabs with labels: Connect, Translate, Learn, Dictionary, SOS, Alerts. The **SOS icon is red** |
| 0.3 | Tap every tab once | Each tab shows its own title: Communication Hub, Live Translator, Learn & Practice, ASL Dictionary, Emergency Communicator, Sound Alerts. Nothing flashes white or jumps |
| 0.4 | Tap **Quick help** on each tab | A dialog with 4–5 tips for that page, Close works |
| 0.5 | Tap **Profile** on each tab | The Profile page opens and the back arrow returns to the same tab |
| 0.6 | Rotate the phone to landscape on each tab | The page stays usable: it scrolls, nothing is cut off, no yellow-and-black overflow stripes |
| 0.7 | Set the phone text size to the largest setting (Settings → Display → Font size) and reopen the app | Headers, buttons and cards grow but nothing overlaps; the two header pill buttons stay on one row. `layout_test.dart` already checks this at 1.5x and 2x, so look for anything that merely *looks* wrong |
| 0.9 | While the text size is still at the largest setting, open the Connect tab and the Dictionary | The chat list and the sign grid still fill the rest of the screen; the sign cards shrink their letter instead of cutting it off |
| 0.8 | Scroll every page to the bottom | The last button is reachable and not hidden behind the bottom bar |

---

## 1. Dictionary

| # | Do this | Expect |
|---|---|---|
| 1.1 | Type `he` in the search box | The grid shrinks while you type; the count line changes |
| 1.2 | Tap the clear (X) button | The full 46 signs come back |
| 1.3 | Tap **Alphabet**, then **Words**, then **Favorites** | The chip you tapped turns dark teal; Favorites shows "No favorites yet. Tap ♥ on a sign to save it." |
| 1.4 | Choose **Two-handed** in the Hands menu with the Words chip | Only two-handed words stay; the count matches the number of cards |
| 1.5 | Search `zzz` | "No signs found. Try another search." |
| 1.6 | Open the sign **Hello** | Frame 1 of 3, Previous frame is greyed out |
| 1.7 | Tap **Replay** | The frame caption steps 1 → 2 → 3 about once a second and then stops |
| 1.8 | Tap **Favorite**, go back, tap the Favorites chip | The sign is listed there |
| 1.9 | Open the letter **M**, tap **Compare with similar** | M on the left, N on the right |
| 1.10 | On the Compare page tap the preset **U / V** | Both dropdowns change |
| 1.11 | Open the letter **A** and tap **Try this sign** | The Camera Practice page opens on the letter A |
| 1.12 | Open the word **Water** and tap **Try this sign** | A message: "Practice is available for letters only" |
| 1.13 | Tap **Find by camera** | The dashed placeholder page, then **Back to dictionary** returns |

---

## 2. SOS

| # | Do this | Expect |
|---|---|---|
| 2.1 | Open the SOS tab | A red badge at the top with your badge text, and the message canvas says "Tap a phrase or type a message" |
| 2.2 | Tap the quick phrase **I use ASL** | The text appears big on the canvas and in the text box |
| 2.3 | Tap in the text box and type | The canvas follows every letter. The keyboard must **not** hide the text box: the page scrolls up |
| 2.4 | Tap **Flip 180°** | The canvas text turns upside down. Hold the phone out to somebody facing you and check it is readable |
| 2.5 | Tap **Full screen** | A white page with very large text. Tap **Flip 180°**, then tap the text to close |
| 2.6 | Tap **Show in ASL** | Letter pictures step forward about once a second, with "3 of 9" under them. Previous, Next and Replay all work |
| 2.7 | Tap **Speak** | "Speaking aloud is coming soon" |
| 2.8 | Clear the box and tap **Full screen** | The button is greyed out and does nothing |
| 2.9 | Tap the chips **Medical**, **Police**, **Food**, **Travel** | The phrase colours change: red, blue, orange, purple |
| 2.10 | Type your own message and tap **Save phrase** | "Phrase saved". Tap it again: "Already saved" |
| 2.11 | Tap the **Saved** chip, then long-press your phrase | A delete confirm appears; Delete removes it and the empty state comes back |
| 2.12 | Tap the big red **Emergency** button | A sheet with Call 1122, Call 15, and either your contact or **Open Profile** |
| 2.13 | Tap **Call 1122 (Rescue)** | "Calling is coming soon" — the phone must **not** dial |
| 2.14 | With no emergency contact, tap **Open Profile**, add a name and phone, save, go back twice | The sheet now shows "Text <name> (<phone>)" and the red badge shows any new badge text |

---

## 3. Learn

| # | Do this | Expect |
|---|---|---|
| 3.1 | Open the Learn tab | Four tabs fit on the screen without scrolling the tab bar: Lessons, Quiz, Camera Practice, Progress |
| 3.2 | Open the **Alphabet** lesson | "1 of 26" and Previous greyed out |
| 3.3 | Swipe the lesson page left and right | The page slides and the counter follows |
| 3.4 | Tap **Practice this sign** | Camera Practice opens on that letter |
| 3.5 | Quiz tab: pick **Alphabet** + **Beginner**, tap **Start quiz** | "Question 1 of 5", a picture with a **?** instead of a letter, and four answers |
| 3.6 | Tap **Submit answer** without picking | "Pick an answer first" |
| 3.7 | Pick a wrong answer and submit | The right answer turns green, your wrong pick turns red |
| 3.8 | Finish all five questions | The result page shows your score out of 5 |
| 3.9 | Tap **Review mistakes** | Every wrong question is listed with its correct answer |
| 3.10 | Tap **Retry** | A new quiz starts at question 1 |
| 3.11 | Finish it and tap **Open dictionary** | The app jumps to the Dictionary tab |
| 3.12 | Go back to Learn → **Progress** | Quizzes taken, best score and average accuracy match what you did, and the weakest letters are listed |
| 3.13 | Tap **Reset progress** → Cancel, then again → Reset | Cancel keeps the numbers; Reset empties them and shows "No quizzes yet." |
| 3.14 | Run an **Intermediate** alphabet quiz | The wrong answers are look-alike letters (M, N, A, S, E, T together) |
| 3.15 | Camera Practice tab: tap **Next letter** to Z | Next letter greys out at Z, **Skip** goes back to A |

---

## 4. Translate

| # | Do this | Expect |
|---|---|---|
| 4.1 | Open the Translate tab | "Paused" badge, the dashed camera box, and the **Words (soon)** chip is greyed out |
| 4.2 | Tap a letter on the demo strip before pressing Start | "Press Start first" |
| 4.3 | Tap **Start** | The badge turns green and says "Ready" |
| 4.4 | Swipe the demo strip sideways | It scrolls smoothly through A–Z, Space and Del |
| 4.5 | Spell **HELLO**: tap H, Accept, E, Accept, L, Accept, Accept, O, Accept | The message box reads HELLO. Note that the second L only needs a second Accept |
| 4.6 | Tap **M** | "Alternative: N" appears; tapping it adds N instead |
| 4.7 | Tap **B** | No Alternative button (B has no look-alike) |
| 4.8 | Spell `HEL` | Up to three suggestions appear, including HELLO and HELP; tapping one finishes the word and adds a space |
| 4.9 | Change **Situation** to Restaurant and spell `ME` | MENU is suggested first, and the phrase chips change to the restaurant ones |
| 4.10 | Tap **Space**, then **Del** | A space is added, then the last character is removed |
| 4.11 | Tap **Undo** twice | The message steps back through your last two changes |
| 4.12 | Tap **Clear**, then **Undo** | The message comes back |
| 4.13 | Tap **Show large** | The white full-screen page; Close returns |
| 4.14 | Tap **Save** | "Saved. Find it on the SOS page under Saved" — check it under the SOS Saved chip |
| 4.15 | Tap **Share to chat** while signed out | "Sign in on the Connect tab first" |
| 4.16 | Type in **Type a reply…** | A highlighted card appears under it with **Show in ASL**; the keyboard must not cover the field |
| 4.17 | Tap the microphone icon | "Speech to text is coming soon" |

---

## 5. Alerts (needs attention: vibration and flashing)

| # | Do this | Expect |
|---|---|---|
| 5.1 | Open the Alerts tab | "Not listening", a `Preview` tag and the line "Microphone detection comes in a later version." |
| 5.2 | Tap **Start listening** | The status becomes "Listening…" and the button says Stop listening. Nothing else happens, because the microphone is not used yet |
| 5.3 | Look at the sound meter | The bars stay low and flat with the caption "Live level appears when sound detection is added." They must **not** move |
| 5.4 | Switch **Doorbell** off | The switch stays off when you leave the tab and come back |
| 5.5 | Drag **Vibration strength** to the right | The word changes Light → Medium → Strong |
| 5.6 | Drag **Flash speed** to the left | The word changes to Slow |
| 5.7 | Try the **Flashlight** switch | It is greyed out and says "Comes with the sound detection update" |
| 5.8 | Pick **Smoke / Fire alarm** and tap **Test alert** | A full screen page: a huge icon, "SMOKE / FIRE ALARM", the time, and "Test alert" |
| 5.9 | **Hold the phone** during the alert | You feel a buzz on every flash. With Strong it is clearly stronger than with Light |
| 5.10 | Watch the background | It flashes between red and white at the flash speed you chose |
| 5.11 | Switch **Screen flash** off and test again | The background stays one solid colour; the buzzing still happens |
| 5.12 | Tap **Dismiss** | You come back to the Alerts page and the log has a new line with a **Test** tag and the time |
| 5.13 | Test one alert of every category | Each has its own icon and colour: red, blue, teal, orange, purple, yellow |
| 5.14 | Tap **Clear log** → Cancel, then again → Clear | Cancel keeps the list; Clear empties it and shows "No sounds yet." |
| 5.15 | Rotate the phone while an alert is on screen | The alert still fills the screen and the Dismiss button is reachable |

---

## 6. Connect

| # | Do this | Expect |
|---|---|---|
| 6.1 | Open the Connect tab | The sign-in form with the note "Preview: no real account yet…" |
| 6.2 | Tap **Sign in** with both fields empty | "Enter your email" and "Use at least 6 characters" |
| 6.3 | Type `nope` and `12345`, tap Sign in | The email error explains the format; nothing signs in |
| 6.4 | Tap **Create account**, fill it with two different passwords | "The two passwords are not the same" |
| 6.5 | Fill the register form correctly and submit | You come back already signed in, with the four contacts listed |
| 6.6 | Look at the list | A `Sample data` tag, Sara with "Yes, at the library.", the others with "No messages yet" |
| 6.7 | Type `ay` in the search box | Only Ayesha is left; `zzz` shows "No contact matches your search." |
| 6.8 | Tap the **+** button, enter a bad email | The dialog shows the email error |
| 6.9 | Add `bilal@example.com` | "Bilal added" and he appears in the list; adding him again says he is already there |
| 6.10 | Open the chat with **Sara** | Two bubbles: hers on the left, yours on the right, both with times |
| 6.11 | Type a message and tap send | It appears on the right. The keyboard must not hide the composer |
| 6.12 | Long-press a message → **Reply** | A quoted line appears above the composer; sending shows the quote inside your bubble |
| 6.13 | Long-press → **Copy**, then paste somewhere | "Copied" and the text really pastes |
| 6.14 | Long-press → **Read aloud** | "Speaking aloud is coming soon" |
| 6.15 | Tap **Attach** → **Share ASL card** → pick **Thank you** | A small sign card appears in the chat; tapping it opens the dictionary page of that sign |
| 6.16 | Tap **Attach** → **Share saved phrase** | Your SOS phrases are listed, or "No saved phrases yet. Save one on the SOS page." |
| 6.17 | Scroll a long chat | It scrolls smoothly and keeps the newest message at the bottom |
| 6.18 | Tap the **video call** icon | The call page: "Sara · Simulated connection · 00:00" and the timer starts counting |
| 6.19 | Watch the remote box and the small self preview | Both are dashed placeholders; the small one says "My camera" |
| 6.20 | Type `HELLO` in **Draft** and tap **Confirm & Share** | The status becomes "Sent ✓" and the caption card shows "You (signs): HELLO" |
| 6.21 | Tap **Video Off** | The self preview says "Camera off" |
| 6.22 | Tap **Signs: On** and **Captions: On** | Each card disappears and comes back |
| 6.23 | Open **Chat during call**, send a message | It is added to the same chat thread |
| 6.24 | Tap **End call** | You are back in the chat, with a "Video call · mm:ss" summary and a **View transcript** button |
| 6.25 | Tap **View transcript** | The lines you shared, each with its time |
| 6.26 | Go back and open the **Calls** tab | The call is listed as "Sara · Video call", Outgoing, with its length |
| 6.27 | Start a **voice** call | No video boxes, a large round avatar instead |
| 6.28 | Press the phone's **back button** during a call | The call ends and still leaves one record and one summary (not two) |
| 6.29 | Open Profile → account card | "Signed in as <your email>" with a **Sign out** button |
| 6.30 | Tap **Sign out** → Cancel, then again → Sign out | Cancel stays signed in; Sign out returns the Connect tab to the sign-in form |

---

## 7. Things to look for everywhere

- [ ] No yellow-and-black overflow stripes on any page, in portrait or landscape.
- [ ] No grey debug boxes: every placeholder is a styled card with a short line of text.
- [ ] Every button is at least as big as your fingertip and reacts with a ripple.
- [ ] No feature pretends to work: calling, texting, speaking, the camera and the microphone all say "coming soon".
- [ ] Every `Demo`, `Preview`, `Sample data` and `Sample caption` tag is still visible where it belongs.
- [ ] Restarting the app clears everything back to the defaults (nothing is saved to disk yet) — that is expected in this build.
