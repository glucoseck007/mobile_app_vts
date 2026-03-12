import 'package:vantaiso/features/auth/domain/entities/user.dart';

class Session {
  final String accessToken;
  final String refreshToken;
  final User? user;
  const Session({
    required this.accessToken,
    required this.refreshToken,
    this.user,
  });
}
