import 'progression.dart';
import 'user.dart';

/// Respons `POST /auth/login` dan `/auth/register`.
class AuthResult {
  final String token;
  final User user;

  const AuthResult({required this.token, required this.user});

  factory AuthResult.fromJson(Map<String, dynamic> json) => AuthResult(
    token: json['token'] as String? ?? '',
    user: User.fromJson(
      (json['user'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
  );

  Map<String, dynamic> toJson() => {'token': token, 'user': user.toJson()};
}

/// Respons `GET /me`.
class MeResult {
  final User user;
  final Progression progression;

  const MeResult({required this.user, required this.progression});

  factory MeResult.fromJson(Map<String, dynamic> json) => MeResult(
    user: User.fromJson(
      (json['user'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
    progression: Progression.fromJson(
      (json['progression'] as Map?)?.cast<String, dynamic>() ?? const {},
    ),
  );

  Map<String, dynamic> toJson() => {
    'user': user.toJson(),
    'progression': progression.toJson(),
  };
}
