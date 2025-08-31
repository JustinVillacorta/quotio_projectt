import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthDebugger {
  static final FirebaseAuth _auth = FirebaseAuth.instance;
  static final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Check if the current user exists in both Auth and Firestore
  static Future<Map<String, dynamic>> checkUserStatus() async {
    final authUser = _auth.currentUser;
    
    if (authUser == null) {
      return {
        'authUser': null,
        'firestoreUser': null,
        'status': 'No authenticated user',
      };
    }

    try {
      final userDoc = await _firestore
          .collection('users')
          .doc(authUser.uid)
          .get();

      return {
        'authUser': {
          'uid': authUser.uid,
          'email': authUser.email,
          'displayName': authUser.displayName,
          'emailVerified': authUser.emailVerified,
        },
        'firestoreUser': userDoc.exists ? userDoc.data() : null,
        'status': userDoc.exists 
            ? 'User exists in both Auth and Firestore'
            : 'User exists in Auth but NOT in Firestore',
      };
    } catch (e) {
      return {
        'authUser': {
          'uid': authUser.uid,
          'email': authUser.email,
          'displayName': authUser.displayName,
          'emailVerified': authUser.emailVerified,
        },
        'firestoreUser': null,
        'status': 'Error checking Firestore: $e',
      };
    }
  }

  /// Delete orphaned auth users (users in Auth but not in Firestore)
  static Future<bool> deleteCurrentAuthUser() async {
    try {
      final user = _auth.currentUser;
      if (user != null) {
        await user.delete();
        return true;
      }
      return false;
    } catch (e) {
      print('Error deleting auth user: $e');
      return false;
    }
  }

  /// Check Firestore connection
  static Future<bool> testFirestoreConnection() async {
    try {
      await _firestore.collection('test').limit(1).get();
      return true;
    } catch (e) {
      print('Firestore connection error: $e');
      return false;
    }
  }
}
