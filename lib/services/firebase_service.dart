import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseService {
  FirebaseService._();

  static FirebaseAuth get auth => FirebaseAuth.instance;
  static FirebaseFirestore get firestore => FirebaseFirestore.instance;

  static Future<UserCredential> signIn(String email, String password) {
    return auth.signInWithEmailAndPassword(email: email, password: password);
  }

  static Future<UserCredential> signUp(String email, String password) {
    return auth.createUserWithEmailAndPassword(email: email, password: password);
  }

  static Future<void> sendPasswordReset(String email) {
    return auth.sendPasswordResetEmail(email: email);
  }

  static Future<void> signOut() {
    return auth.signOut();
  }

  static Future<void> createUserProfile(User user, {String? recoveryEmail}) {
    return firestore.collection('users').doc(user.uid).set(
      {
        'email': user.email,
        'createdAt': FieldValue.serverTimestamp(),
        'savingsBalance': 4800.00,
        'dailySpending': 89.50,
        'quickActions': 'Transfer, statements, quiz',
        if (recoveryEmail != null && recoveryEmail.isNotEmpty) 'recoveryEmail': recoveryEmail,
      },
      SetOptions(merge: true),
    );
  }

  static Stream<DocumentSnapshot<Map<String, dynamic>>> userProfileStream(String uid) {
    return firestore.collection('users').doc(uid).snapshots();
  }

  static Future<void> updateRecoveryEmail(String uid, String recoveryEmail) {
    return firestore.collection('users').doc(uid).set(
      {
        'recoveryEmail': recoveryEmail,
      },
      SetOptions(merge: true),
    );
  }
}
