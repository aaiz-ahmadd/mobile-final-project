// The short Quick help tips shown by the dialog in the page header.
// Each page has its own key, so the header only needs to know that key.
// Pages that are not built yet share one "coming soon" line.

/// The Quick help tips of every page, keyed by the page name.
const Map<String, List<String>> quickHelpTips = {
  'dictionary': [
    'Type a letter or a word in the search box to filter the signs.',
    'Use the All, Alphabet, Words and Favorites chips to narrow the list.',
    'The Hands menu keeps only one-handed or two-handed signs.',
    'Tap a sign card to open its frames, notes and steps.',
    'Tap the heart on a sign to keep it under Favorites.',
  ],
  'connect': [
    'Sign in with any valid email. Real accounts come with Firebase.',
    'Tap a contact to open the chat, or use the search box to find one.',
    'Long-press a message to reply to it or copy it.',
    'Attach shares a sign card from the dictionary or a saved phrase.',
    'The call buttons in a chat open the call screen.',
  ],
  'alerts': [
    'Start listening is ready for the microphone, which comes later.',
    'Switch off the sounds you do not want to be warned about.',
    'Vibration strength and Flash speed change how an alert feels.',
    'Test alert shows the flashing screen for the sound you pick.',
    'Recent sounds keeps the last 50 alerts. Clear log empties the list.',
  ],
  'translate': [
    'Press Start, then tap letters on the demo strip to spell a word.',
    'Accept letter adds the letter. Alternative offers a look-alike letter.',
    'Space and Del on the strip add a space or delete the last letter.',
    'Tap a word suggestion to finish the word you are spelling.',
    'Show large turns your message into a full screen page to show someone.',
  ],
  'learn': [
    'Lessons walk you through the alphabet, greetings and everyday words.',
    'Swipe a lesson left or right, or use the Previous and Next buttons.',
    'Quiz asks five questions. Intermediate uses look-alike signs.',
    'Camera Practice steps through A to Z while the camera is being built.',
    'Progress shows your best score and the signs you get wrong most.',
  ],
  'sos': [
    'The red badge at the top shows the ID badge text from your Profile.',
    'Tap a quick phrase, or type your own message in the box.',
    'Flip 180° turns the message upside down for the person facing you.',
    'Full screen shows the message as large as the phone allows.',
    'Save phrase keeps a message under the Saved chip. Long-press a saved '
        'phrase to delete it.',
  ],
  'profile': [
    'Your name and hearing status appear at the top of this page.',
    'The ID badge text is what the SOS page will show to other people.',
    'An emergency contact phone also needs a contact name.',
    'Tap Save profile to keep your changes while the app is open.',
  ],
};

/// Returns the tips of one page, or a single line for pages that are not ready.
List<String> quickHelpTipsFor(String pageKey) {
  List<String>? tips = quickHelpTips[pageKey];
  if (tips != null) {
    return tips;
  }
  return ['Help for this page is coming soon.'];
}
