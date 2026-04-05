import 'package:equatable/equatable.dart';
import '../config/app_strings.dart';

class User extends Equatable {
  final int id;
  final String username;
  final String email;

  const User({
    required this.id,
    required this.username,
    required this.email,
  });

  @override
  List<Object?> get props => [id, username, email];
}

// Mock credentials for authentication
class MockCredentials {
  static const validUsers = [
    {
      'username': AppStrings.adminUsername,
      'password': AppStrings.adminPassword,
      'id': 1,
      'email': AppStrings.adminEmail
    },
    {
      'username': AppStrings.userUsername,
      'password': AppStrings.userPassword,
      'id': 2,
      'email': AppStrings.userEmail
    },
    {
      'username': AppStrings.demoUsername,
      'password': AppStrings.demoPassword,
      'id': 3,
      'email': AppStrings.demoEmail
    },
  ];

  static User? authenticate(String username, String password) {
    final match = validUsers.where(
          (u) => u['username'] == username && u['password'] == password,
    );
    if (match.isEmpty) return null;
    final u = match.first;
    return User(
      id: u['id'] as int,
      username: u['username'] as String,
      email: u['email'] as String,
    );
  }
}