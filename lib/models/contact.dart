// The plain data class for one person in the Connect tab.
// A contact is sample data in this build: there is no server yet, so the
// four contacts and any contact the user adds live in memory only.

/// One person the user can chat with or call.
class Contact {
  const Contact({
    required this.id,
    required this.name,
    required this.email,
    required this.hearingStatus,
    required this.statusLine,
  });

  /// A short unique name, for example 'sara'.
  final String id;

  /// The name shown in the chat list, for example 'Sara'.
  final String name;

  /// The email the contact was added with.
  final String email;

  /// 'Deaf', 'Hard of hearing' or 'Hearing'.
  final String hearingStatus;

  /// 'Online' or a line such as 'Last seen 10:20'.
  final String statusLine;

  /// Returns the one or two letters shown in the round avatar.
  String initials() {
    if (name.isEmpty) {
      return '?';
    }
    return name[0].toUpperCase();
  }
}
