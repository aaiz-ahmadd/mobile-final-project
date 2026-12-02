// The two small time helpers the app shares: the clock time shown next to
// a message or a sound, and the length of a call as minutes and seconds.
// They live here so the chat, the call screen and the sound log all format
// time in exactly the same way.

/// Returns the time of day as hh:mm, for example '09:05'.
String clockTimeOf(DateTime time) {
  return '${twoDigits(time.hour)}:${twoDigits(time.minute)}';
}

/// Returns a length in seconds as mm:ss, for example '02:14'.
String durationText(int totalSeconds) {
  int minutes = totalSeconds ~/ 60;
  int seconds = totalSeconds % 60;
  return '${twoDigits(minutes)}:${twoDigits(seconds)}';
}

/// Puts a 0 in front of a single digit, so 9 becomes '09'.
String twoDigits(int number) {
  if (number < 10) {
    return '0$number';
  }
  return '$number';
}
