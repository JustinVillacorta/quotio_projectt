import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../../../../core/models/user_model.dart';
import '../../../../core/models/user_role.dart';

/// Authentication service handling Firebase Auth operations
class AuthService {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Current authenticated user
  static User? get currentUser => _auth.currentUser;

  /// Stream of authentication state changes
  static Stream<User?> get authStateChanges => _auth.authStateChanges();

  /// Sign up with email and password
  static Future<AuthResult> signUpWithEmailPassword({
    required String email,
    required String password,
    required String firstName,
    required String lastName,
    required String organizationName,
  }) async {
    try {
      // Create user account
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        return AuthResult.failure('Failed to create user account');
      }

      // Update display name
      await credential.user!.updateDisplayName('$firstName $lastName');

      // Create organization document
      final organizationDoc = _firestore.collection('organizations').doc();
      final organizationId = organizationDoc.id;

      // Create user profile in Firestore
      final userModel = UserModel(
        id: credential.user!.uid,
        email: email,
        displayName: '$firstName $lastName',
        organizationId: organizationId,
        isEmailVerified: credential.user!.emailVerified,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Batch write for atomicity
      final batch = _firestore.batch();
      
      // Create organization
      batch.set(organizationDoc, {
        'name': organizationName,
        'ownerId': credential.user!.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'plan': 'free',
        'settings': {
          'allowMultipleUsers': true,
          'defaultCurrency': 'USD',
          'timezone': 'UTC',
        },
      });

      // Create user document
      batch.set(
        _firestore.collection('users').doc(credential.user!.uid),
        userModel.toJson(),
      );

      // Create default category group
      final categoryGroupDoc = _firestore.collection('categoryGroups').doc();
      batch.set(categoryGroupDoc, {
        'name': 'General Services',
        'description': 'General bookkeeping and accounting services',
        'organizationId': organizationId,
        'isActive': true,
        'createdBy': credential.user!.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Commit the batch
      await batch.commit();

      // Set custom claims for user role
      await _setUserClaims(credential.user!.uid, organizationId, UserRole.owner);

      return AuthResult.success(userModel);
    } on FirebaseAuthException catch (e) {
      // Delete the auth user if profile creation failed
      try {
        await _auth.currentUser?.delete();
      } catch (_) {
        // Ignore deletion errors
      }
      return AuthResult.failure(_getAuthErrorMessage(e));
    } on FirebaseException catch (e) {
      // Delete the auth user if Firestore operations failed
      try {
        await _auth.currentUser?.delete();
      } catch (_) {
        // Ignore deletion errors
      }
      
      // Handle Firestore permission errors specifically
      if (e.code == 'permission-denied') {
        return AuthResult.failure(
          'Unable to create user profile. Please check your account permissions.'
        );
      }
      
      return AuthResult.failure('Failed to create user profile: ${e.message}');
    } catch (e) {
      // Delete the auth user if any other error occurred
      try {
        await _auth.currentUser?.delete();
      } catch (_) {
        // Ignore deletion errors
      }
      return AuthResult.failure('Account creation failed: ${e.toString()}');
    }
  }

  /// Sign in with email and password
  static Future<AuthResult> signInWithEmailPassword({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (credential.user == null) {
        return AuthResult.failure('Sign in failed');
      }

      // Get user profile from Firestore
      final userDoc = await _firestore
          .collection('users')
          .doc(credential.user!.uid)
          .get();

      if (!userDoc.exists) {
        return AuthResult.failure('User profile not found');
      }

      final userModel = UserModel.fromJson(userDoc.data()!);
      return AuthResult.success(userModel);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.failure('Sign in failed: ${e.toString()}');
    }
  }

  /// Sign out current user
  static Future<void> signOut() async {
    await GoogleSignIn().signOut();
    await _auth.signOut();
  }

  /// Sign in with Google
  static Future<AuthResult> signInWithGoogle() async {
    try {
      // Initialize Google Sign In
      final GoogleSignIn googleSignIn = GoogleSignIn(
        scopes: ['email'],
      );

      // Trigger the authentication flow
      final GoogleSignInAccount? googleUser = await googleSignIn.signIn();

      if (googleUser == null) {
        return AuthResult.failure('Google sign-in was cancelled');
      }

      // Obtain the auth details from the request
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;

      // Create a new credential
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      // Sign in to Firebase with the Google credential
      final userCredential = await _auth.signInWithCredential(credential);

      if (userCredential.user == null) {
        return AuthResult.failure('Failed to sign in with Google');
      }

      final user = userCredential.user!;

      // Check if user profile exists in Firestore
      final userDoc = await _firestore.collection('users').doc(user.uid).get();

      if (userDoc.exists) {
        // User profile exists, return it
        final userModel = UserModel.fromJson(userDoc.data()!);
        return AuthResult.success(userModel);
      } else {
        // First time Google sign-in, create user profile
        return await _createGoogleUserProfile(user, googleUser);
      }
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.failure('Google sign-in failed: ${e.toString()}');
    }
  }

  /// Create user profile for Google sign-in users
  static Future<AuthResult> _createGoogleUserProfile(
    User user,
    GoogleSignInAccount googleUser,
  ) async {
    try {
      // Create organization document
      final organizationDoc = _firestore.collection('organizations').doc();
      final organizationId = organizationDoc.id;

      // Extract name parts
      final displayName = user.displayName ?? googleUser.displayName ?? 'Unknown User';
      final nameParts = displayName.split(' ');
      final firstName = nameParts.isNotEmpty ? nameParts.first : 'User';

      // Create user profile
      final userModel = UserModel(
        id: user.uid,
        email: user.email!,
        displayName: displayName,
        organizationId: organizationId,
        photoUrl: user.photoURL,
        isEmailVerified: user.emailVerified,
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      );

      // Batch write for atomicity
      final batch = _firestore.batch();

      // Create organization (default organization for Google users)
      batch.set(organizationDoc, {
        'name': '$firstName\'s Organization',
        'ownerId': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
        'isActive': true,
        'plan': 'free',
        'settings': {
          'allowMultipleUsers': true,
          'defaultCurrency': 'USD',
          'timezone': 'UTC',
        },
      });

      // Create user document
      batch.set(
        _firestore.collection('users').doc(user.uid),
        userModel.toJson(),
      );

      // Create default category group
      final categoryGroupDoc = _firestore.collection('categoryGroups').doc();
      batch.set(categoryGroupDoc, {
        'name': 'General Services',
        'description': 'General bookkeeping and accounting services',
        'organizationId': organizationId,
        'isActive': true,
        'createdBy': user.uid,
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      // Commit the batch
      await batch.commit();

      // Set custom claims for user role
      await _setUserClaims(user.uid, organizationId, UserRole.owner);

      return AuthResult.success(userModel);
    } on FirebaseException catch (e) {
      // Delete the auth user if Firestore operations failed
      try {
        await user.delete();
      } catch (_) {
        // Ignore deletion errors
      }
      
      // Handle Firestore permission errors specifically
      if (e.code == 'permission-denied') {
        return AuthResult.failure(
          'Unable to create user profile. Please check your account permissions.'
        );
      }
      
      return AuthResult.failure('Failed to create user profile: ${e.message}');
    } catch (e) {
      // Delete the auth user if any other error occurred
      try {
        await user.delete();
      } catch (_) {
        // Ignore deletion errors
      }
      return AuthResult.failure('Profile creation failed: ${e.toString()}');
    }
  }

  /// Send password reset email
  static Future<AuthResult> sendPasswordResetEmail(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
      return AuthResult.success(null, 'Password reset email sent successfully');
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.failure('Failed to send password reset email');
    }
  }

  /// Update user password
  static Future<AuthResult> updatePassword(String newPassword) async {
    try {
      await _auth.currentUser?.updatePassword(newPassword);
      return AuthResult.success(null);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.failure('Failed to update password');
    }
  }

  /// Update user profile
  static Future<AuthResult> updateProfile({
    String? displayName,
    String? photoURL,
  }) async {
    try {
      await _auth.currentUser?.updateDisplayName(displayName);
      await _auth.currentUser?.updatePhotoURL(photoURL);
      
      // Also update in Firestore if user profile exists
      if (_auth.currentUser != null) {
        await _firestore
            .collection('users')
            .doc(_auth.currentUser!.uid)
            .update({
          if (displayName != null) 'displayName': displayName,
          if (photoURL != null) 'photoUrl': photoURL,
          'updatedAt': DateTime.now().toIso8601String(),
        });
      }
      
      return AuthResult.success(null);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.failure('Failed to update profile');
    }
  }

  /// Delete user account
  static Future<AuthResult> deleteAccount() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        // Delete user data from Firestore first
        await _firestore.collection('users').doc(user.uid).delete();
        
        // Delete the auth user
        await user.delete();
      }
      return AuthResult.success(null);
    } on FirebaseAuthException catch (e) {
      return AuthResult.failure(_getAuthErrorMessage(e));
    } catch (e) {
      return AuthResult.failure('Failed to delete account');
    }
  }

  /// Get current user profile from Firestore
  static Future<UserModel?> getCurrentUserProfile() async {
    try {
      final user = _auth.currentUser;
      if (user == null) return null;

      final userDoc = await _firestore.collection('users').doc(user.uid).get();
      if (!userDoc.exists) return null;

      return UserModel.fromJson(userDoc.data()!);
    } catch (e) {
      if (kDebugMode) {
        print('Failed to get current user profile: $e');
      }
      return null;
    }
  }

  /// Set custom claims for user
  static Future<void> _setUserClaims(
    String userId,
    String organizationId,
    UserRole role,
  ) async {
    try {
      // This would typically be done via a Cloud Function
      // For now, we'll store role information in Firestore
      await _firestore.collection('userClaims').doc(userId).set({
        'organizationId': organizationId,
        'role': role.name,
        'updatedAt': FieldValue.serverTimestamp(),
      });
    } catch (e) {
      if (kDebugMode) {
        print('Failed to set user claims: $e');
      }
    }
  }

  /// Get user-friendly error message from FirebaseAuthException
  static String _getAuthErrorMessage(FirebaseAuthException e) {
    switch (e.code) {
      case 'user-not-found':
        return 'No user found with this email address.';
      case 'wrong-password':
        return 'Incorrect password.';
      case 'email-already-in-use':
        return 'An account already exists with this email address.';
      case 'weak-password':
        return 'Password is too weak. Please choose a stronger password.';
      case 'invalid-email':
        return 'Invalid email address.';
      case 'user-disabled':
        return 'This account has been disabled.';
      case 'too-many-requests':
        return 'Too many failed attempts. Please try again later.';
      case 'operation-not-allowed':
        return 'This operation is not allowed.';
      case 'invalid-credential':
        return 'The provided credentials are invalid.';
      default:
        return e.message ?? 'An error occurred during authentication.';
    }
  }
}

/// Result wrapper for authentication operations
class AuthResult {
  final bool isSuccess;
  final UserModel? user;
  final String? errorMessage;
  final String? message;

  AuthResult._({
    required this.isSuccess,
    this.user,
    this.errorMessage,
    this.message,
  });

  factory AuthResult.success(UserModel? user, [String? message]) {
    return AuthResult._(
      isSuccess: true,
      user: user,
      message: message,
    );
  }

  factory AuthResult.failure(String message) {
    return AuthResult._(
      isSuccess: false,
      errorMessage: message,
    );
  }
}
