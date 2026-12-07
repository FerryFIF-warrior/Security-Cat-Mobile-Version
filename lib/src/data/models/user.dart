class User {
  final int id;
  final String callsign;
  final String email;
  final String role;
  final DateTime? createdAt;

  const User({
    required this.id,
    required this.callsign,
    required this.email,
    required this.role,
    this.createdAt,
  });

  factory User.fromJson(Map<String, dynamic> json) => User(
    id: (json['id'] as num?)?.toInt() ?? 0,
    callsign: json['callsign'] as String? ?? '',
    email: json['email'] as String? ?? '',
    role: json['role'] as String? ?? 'user',
    createdAt: DateTime.tryParse(json['created_at'] as String? ?? ''),
  );

  Map<String, dynamic> toJson() => {
    'id': id,
    'callsign': callsign,
    'email': email,
    'role': role,
    'created_at': createdAt?.toIso8601String(),
  };
}
