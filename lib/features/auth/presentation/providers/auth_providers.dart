import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../data/services/auth_service.dart';
import '../../../../core/models/user_model.dart';

/// Provider for Firebase Auth instance
final firebaseAuthProvider = Provider<FirebaseAuth>((ref) {
  return FirebaseAuth.instance;
});

/// Provider for authentication state changes
final authStateProvider = StreamProvider<User?>((ref) {
  return ref.watch(firebaseAuthProvider).authStateChanges();
});

/// Provider for current user profile from Firestore
final currentUserProvider = FutureProvider<UserModel?>((ref) async {
  final authState = ref.watch(authStateProvider);
  
  return authState.when(
    data: (user) async {
      if (user == null) return null;
      return await AuthService.getCurrentUserProfile();
    },
    loading: () => null,
    error: (_, __) => null,
  );
});

/// Auth controller for handling authentication actions
final authControllerProvider = StateNotifierProvider<AuthController, AuthState>((ref) {
  return AuthController();
});

/// Authentication state
class AuthState {
  final bool isLoading;
  final String? error;
  final String? successMessage;

  const AuthState({
    this.isLoading = false,
    this.error,
    this.successMessage,
  });

  AuthState copyWith({
    bool? isLoading,
    String? error,
    String? successMessage,
  }) {
    return AuthState(
      isLoading: isLoading ?? this.isLoading,
      error: error,
      successMessage: successMessage,
    );
  }
}

/// Authentication controller
class AuthController extends StateNotifier<AuthState> {
  AuthController() : super(const AuthState());

  /// Sign up with email and password
  Future<bool> signUp({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String organizationName,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await AuthService.signUpWithEmailPassword(
        email: email,
        password: password,
        firstName: firstName,
        lastName: lastName,
        organizationName: organizationName,
      );

      if (result.isSuccess) {
        state = state.copyWith(
          isLoading: false,
          successMessage: 'Account created successfully!',
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: result.errorMessage,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred',
      );
      return false;
    }
  }

  /// Sign in with email and password
  Future<bool> signIn({
    required String email,
    required String password,
  }) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await AuthService.signInWithEmailPassword(
        email: email,
        password: password,
      );

      if (result.isSuccess) {
        state = state.copyWith(
          isLoading: false,
          successMessage: 'Signed in successfully!',
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: result.errorMessage,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'An unexpected error occurred',
      );
      return false;
    }
  }

  /// Sign out
  Future<void> signOut() async {
    state = state.copyWith(isLoading: true);
    
    try {
      await AuthService.signOut();
      state = state.copyWith(isLoading: false);
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to sign out',
      );
    }
  }

  /// Send password reset email
  Future<bool> sendPasswordResetEmail(String email) async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await AuthService.sendPasswordResetEmail(email);

      if (result.isSuccess) {
        state = state.copyWith(
          isLoading: false,
          successMessage: result.message,
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: result.errorMessage,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Failed to send password reset email',
      );
      return false;
    }
  }

  /// Sign in with Google
  Future<bool> signInWithGoogle() async {
    state = state.copyWith(isLoading: true, error: null);

    try {
      final result = await AuthService.signInWithGoogle();

      if (result.isSuccess) {
        state = state.copyWith(
          isLoading: false,
          successMessage: result.message ?? 'Signed in with Google successfully!',
        );
        return true;
      } else {
        state = state.copyWith(
          isLoading: false,
          error: result.errorMessage,
        );
        return false;
      }
    } catch (e) {
      state = state.copyWith(
        isLoading: false,
        error: 'Google sign-in failed',
      );
      return false;
    }
  }

  /// Clear error/success messages
  void clearMessages() {
    state = state.copyWith(error: null, successMessage: null);
  }
}
