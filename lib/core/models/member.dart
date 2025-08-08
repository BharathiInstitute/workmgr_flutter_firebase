
class AppMember {
  final String id;
  final String email;
  final String displayName;
  final String role; // owner | admin | member

  AppMember({required this.id, required this.email, required this.displayName, required this.role});

  factory AppMember.from(Map<String, dynamic> j, String id) => AppMember(
    id: id,
    email: j['email'] ?? '',
    displayName: j['displayName'] ?? '',
    role: j['role'] ?? 'member',
  );
}
