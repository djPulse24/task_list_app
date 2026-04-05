import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../bloc/auth_bloc.dart';
import '../config/app_colors.dart';
import '../screens/login_screen.dart';
import '../screens/todo_list_screen.dart';

/// Decides whether to show the login or main screen based on auth state.
class AppGate extends StatelessWidget {
  const AppGate({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, state) {
        if (state is AuthLoading) {
          return const Scaffold(
            body: Center(
              child: CircularProgressIndicator(
                color: AppColors.accent,
              ),
            ),
          );
        }
        if (state is AuthAuthenticated) {
          return const TodoListScreen();
        }
        return const LoginScreen();
      },
    );
  }
}
