class Voter {
  final String id;
  final String userId;
  final String name;
  final String email;
  final String barangay;
  final String regDate;
  String status;

  Voter({
    required this.id,
    required this.userId,
    required this.name,
    required this.email,
    required this.barangay,
    required this.regDate,
    this.status = 'Pending',
  });

  String get initials {
    final parts = name.trim().split(' ');
    if (parts.length >= 2) return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    return name.isNotEmpty ? name[0].toUpperCase() : '?';
  }

  factory Voter.fromMap(Map<String, dynamic> map) {
    return Voter(
      id: map['id'] ?? '',
      userId: map['user_id'] ?? '',
      name: map['profiles']?['name'] ?? map['name'] ?? 'Unknown',
      email: map['profiles']?['email'] ?? map['email'] ?? '',
      barangay: map['barangay'] ?? '',
      regDate: (map['reg_date'] ?? '').toString().length >= 10
          ? map['reg_date'].toString().substring(0, 10)
          : map['reg_date']?.toString() ?? '',
      status: map['status'] ?? 'Pending',
    );
  }
}