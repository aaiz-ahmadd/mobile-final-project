// The words the Translate page can suggest while the user spells a word.
// Everything is written in capital letters, because fingerspelling builds
// the message out of capital letters. The common list is roughly ordered by
// how often a word is used, and each situation has its own short list.

/// About 150 common English words, most used first.
const List<String> commonWords = [
  'I',
  'A',
  'ME',
  'MY',
  'YOU',
  'YOUR',
  'WE',
  'IS',
  'AM',
  'ARE',
  'THE',
  'AND',
  'OR',
  'NOT',
  'NO',
  'YES',
  'OK',
  'PLEASE',
  'THANK',
  'THANKS',
  'SORRY',
  'HELLO',
  'HELP',
  'HERE',
  'HOW',
  'WHAT',
  'WHERE',
  'WHEN',
  'WHO',
  'WHY',
  'WHICH',
  'CAN',
  'CANNOT',
  'WANT',
  'NEED',
  'HAVE',
  'GIVE',
  'TAKE',
  'COME',
  'GO',
  'GOING',
  'STOP',
  'WAIT',
  'LOOK',
  'SEE',
  'SPEAK',
  'TALK',
  'WRITE',
  'READ',
  'SIGN',
  'DEAF',
  'HEARING',
  'UNDERSTAND',
  'KNOW',
  'LEARN',
  'SLOW',
  'SLOWLY',
  'FAST',
  'AGAIN',
  'MORE',
  'LESS',
  'GOOD',
  'BAD',
  'FINE',
  'HAPPY',
  'SAD',
  'TIRED',
  'SICK',
  'PAIN',
  'DOCTOR',
  'NURSE',
  'HOSPITAL',
  'MEDICINE',
  'POLICE',
  'EMERGENCY',
  'FIRE',
  'SAFE',
  'DANGER',
  'HOME',
  'HOUSE',
  'ROOM',
  'DOOR',
  'KEY',
  'PHONE',
  'NUMBER',
  'NAME',
  'FAMILY',
  'FRIEND',
  'MOTHER',
  'FATHER',
  'SISTER',
  'BROTHER',
  'MAN',
  'WOMAN',
  'CHILD',
  'BABY',
  'PERSON',
  'PEOPLE',
  'WORK',
  'JOB',
  'SCHOOL',
  'COLLEGE',
  'CLASS',
  'TEACHER',
  'STUDENT',
  'BOOK',
  'PAPER',
  'PEN',
  'TIME',
  'TODAY',
  'TOMORROW',
  'YESTERDAY',
  'MORNING',
  'EVENING',
  'NIGHT',
  'DAY',
  'WEEK',
  'MONTH',
  'YEAR',
  'HOUR',
  'MINUTE',
  'NOW',
  'LATER',
  'EARLY',
  'LATE',
  'WATER',
  'FOOD',
  'EAT',
  'DRINK',
  'TEA',
  'MILK',
  'BREAD',
  'RICE',
  'HOT',
  'COLD',
  'MONEY',
  'PRICE',
  'SHOP',
  'MARKET',
  'BAG',
  'CAR',
  'BUS',
  'TRAIN',
  'ROAD',
  'LEFT',
  'RIGHT',
  'NEAR',
  'FAR',
  'UP',
  'DOWN',
  'IN',
  'OUT',
  'OPEN',
  'CLOSED',
  'BIG',
  'SMALL',
  'NEW',
  'OLD',
];

/// The words that belong to one situation, offered before the common list.
const Map<String, List<String>> situationWords = {
  'general': [
    'HELLO',
    'PLEASE',
    'THANK',
    'HELP',
    'SORRY',
    'NAME',
    'DEAF',
    'UNDERSTAND',
  ],
  'restaurant': [
    'MENU',
    'WATER',
    'BILL',
    'TEA',
    'COFFEE',
    'FOOD',
    'TABLE',
    'SPICY',
    'ORDER',
    'RICE',
  ],
  'campus': [
    'LIBRARY',
    'CLASS',
    'ROOM',
    'TEACHER',
    'EXAM',
    'BOOK',
    'STUDENT',
    'LAB',
    'FEE',
  ],
  'transport': [
    'BUS',
    'TICKET',
    'FARE',
    'PLATFORM',
    'STATION',
    'STOP',
    'TRAIN',
    'TAXI',
    'ROAD',
  ],
};

/// The four values of the Situation dropdown, in the order they appear.
const List<String> situationOptions = [
  'general',
  'restaurant',
  'campus',
  'transport',
];

/// Returns the menu text of a situation value.
String situationLabel(String situation) {
  if (situation == 'restaurant') {
    return 'Restaurant';
  }
  if (situation == 'campus') {
    return 'Campus';
  }
  if (situation == 'transport') {
    return 'Transport';
  }
  return 'General';
}

/// Returns the word list of one situation, or an empty list when the
/// situation has none.
List<String> situationWordsFor(String situation) {
  List<String>? words = situationWords[situation];
  if (words != null) {
    return words;
  }
  return [];
}

/// The ready-made phrases offered for each situation.
const Map<String, List<String>> situationPhrases = {
  'general': ['Hello', 'Thank you', 'Please write it down'],
  'restaurant': ['Can I see the menu?', 'Water please', 'The bill please'],
  'campus': ['Where is the library?', 'Which room is this?', 'I am a student'],
  'transport': [
    'Where is this bus going?',
    'How much is the fare?',
    'Which platform?',
  ],
};

/// Returns the quick phrases of one situation.
List<String> situationPhrasesFor(String situation) {
  List<String>? phrases = situationPhrases[situation];
  if (phrases != null) {
    return phrases;
  }
  return [];
}
