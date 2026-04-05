import 'package:bloc/bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../config/app_strings.dart';
import '../models/user_model.dart';
import '../services/log_service.dart';

part 'auth_event.dart';
part 'auth_state.dart';

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  static const String _tag = AppStrings.tagAuthBloc;

  AuthBloc() : super(const AuthInitial()) {
    LogService.info(AppStrings.initializingAuthBloc, tag: _tag);
    on<LoginEvent>(_onLogin);
    on<LogoutEvent>(_onLogout);
    on<CheckAuthEvent>(_onCheckAuth);
  }

  Future<void> _onLogin(LoginEvent event, Emitter<AuthState> emit) async {
    try {
      LogService.info(
        '${AppStrings.loginAttempt}${AppStrings.colonFormat}${event.username}',
        tag: _tag,
      );
      emit(const AuthLoading());

      // Simulate network delay
      await Future.delayed(const Duration(milliseconds: 800));

      final user =
      MockCredentials.authenticate(event.username, event.password);
      if (user != null) {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(AppStrings.loggedInUser, user.username);
        await prefs.setInt(AppStrings.loggedInUserId, user.id);

        LogService.info(
          '${AppStrings.loginSuccessful} - ${AppStrings.userLabel}${AppStrings.colonFormat}${user.username}, ${AppStrings.id}${AppStrings.colonFormat}${user.id}',
          tag: _tag,
        );
        emit(AuthAuthenticated(user: user));
      } else {
        LogService.warning(AppStrings.loginFailedInvalidCreds, tag: _tag);
        emit(const AuthError(message: AppStrings.invalidCredentials));
      }
    } catch (e) {
      LogService.error(AppStrings.errorDuringLogin, tag: _tag, exception: e);
      emit(const AuthError(
          message: AppStrings.anErrorOccurredDuringLogin));
    }
  }

  Future<void> _onLogout(LogoutEvent event, Emitter<AuthState> emit) async {
    try {
      LogService.info(AppStrings.logoutEventTriggered, tag: _tag);
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(AppStrings.loggedInUser);
      await prefs.remove(AppStrings.loggedInUserId);

      LogService.info(AppStrings.logoutSuccessful, tag: _tag);
      emit(const AuthInitial());
    } catch (e) {
      LogService.error(AppStrings.errorDuringLogout, tag: _tag, exception: e);
    }
  }

  Future<void> _onCheckAuth(
      CheckAuthEvent event, Emitter<AuthState> emit) async {
    try {
      LogService.info(AppStrings.checkingAuthState, tag: _tag);
      final prefs = await SharedPreferences.getInstance();
      final username = prefs.getString(AppStrings.loggedInUser);
      final userId = prefs.getInt(AppStrings.loggedInUserId);

      if (username != null && userId != null) {
        final user = User(
          id: userId,
          username: username,
          email: '$username${AppStrings.exampleEmailFormat}',
        );
        LogService.info(
          '${AppStrings.authStateFound} - ${AppStrings.userLabel}${AppStrings.colonFormat}$username, ${AppStrings.id}${AppStrings.colonFormat}$userId',
          tag: _tag,
        );
        emit(AuthAuthenticated(user: user));
      } else {
        LogService.info(AppStrings.noAuthStateFound, tag: _tag);
        emit(const AuthInitial());
      }
    } catch (e) {
      LogService.error(AppStrings.errorCheckingAuth, tag: _tag, exception: e);
      emit(const AuthInitial());
    }
  }
}