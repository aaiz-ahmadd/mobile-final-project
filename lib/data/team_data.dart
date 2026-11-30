// The members of Group 18, shown in the About card of the Profile page.
// Keeping the names here means the screen code stays about layout only.

/// One member of our group.
class TeamMember {
  const TeamMember({required this.name, required this.rollNumber});

  /// The full name of the member.
  final String name;

  /// The university roll number of the member.
  final String rollNumber;
}

/// The three members of Group 18.
const List<TeamMember> teamMembers = [
  TeamMember(name: 'Muhammad Bilal', rollNumber: 'BSCS25073'),
  TeamMember(name: 'Aaiz Ahmad', rollNumber: 'BSCS25083'),
  TeamMember(name: 'Ahmar Hammad', rollNumber: 'BSCS25097'),
];
