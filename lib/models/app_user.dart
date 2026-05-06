enum UserRole { admin, voter }

class AppUser {
  final String id;
  final String name;
  final String email;
  final UserRole role;

  const AppUser({required this.id, required this.name, required this.email, required this.role});

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }
}