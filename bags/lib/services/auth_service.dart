import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserCredential> signInWithEmail(String email, String password) async {
    return await _auth.signInWithEmailAndPassword(
      email: email,
      password: password,
    );
  }

  Future<UserCredential> registerWithEmail(
    String email,
    String password,
    String displayName,
  ) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email,
      password: password,
    );
    await credential.user?.updateDisplayName(displayName);

    // Create user document in Firestore
    await _firestore.collection('users').doc(credential.user!.uid).set({
      'email': email,
      'displayName': displayName,
      'photoUrl': null,
      'phone': null,
      'role': 'customer',
      'addresses': [],
      'createdAt': FieldValue.serverTimestamp(),
      'updatedAt': FieldValue.serverTimestamp(),
    });

    return credential;
  }

  Future<UserCredential> signInWithGoogle() async {
    final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
    if (googleUser == null) throw Exception('Google sign-in cancelled');

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(credential);

    // Create user document if first time
    final userDoc = await _firestore
        .collection('users')
        .doc(userCredential.user!.uid)
        .get();
    if (!userDoc.exists) {
      await _firestore.collection('users').doc(userCredential.user!.uid).set({
        'email': userCredential.user!.email,
        'displayName': userCredential.user!.displayName,
        'photoUrl': userCredential.user!.photoURL,
        'phone': null,
        'role': 'customer',
        'addresses': [],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }

    return userCredential;
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email);
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  /// Get user role from Firestore
  Future<String> getUserRole(String uid) async {
    try {
      final doc = await _firestore.collection('users').doc(uid).get();
      if (doc.exists && doc.data() != null) {
        return doc.data()!['role'] ?? 'customer';
      }
      return 'customer';
    } catch (e) {
      return 'customer';
    }
  }

  /// Create user document if it doesn't exist
  Future<void> ensureUserDocument(String uid, String email, String? displayName) async {
    final doc = await _firestore.collection('users').doc(uid).get();
    if (!doc.exists) {
      await _firestore.collection('users').doc(uid).set({
        'email': email,
        'displayName': displayName ?? '',
        'photoUrl': null,
        'phone': null,
        'role': 'customer',
        'addresses': [],
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  /// Seed test users (admin, deliverer, customer)
  Future<Map<String, String>> seedTestUsers() async {
    final testUsers = {
      'admin@bags.com': {'password': 'Admin123!', 'role': 'admin', 'name': 'Admin User'},
      'deliverer@bags.com': {'password': 'Deliver123!', 'role': 'deliverer', 'name': 'Delivery Person'},
      'customer@bags.com': {'password': 'Customer123!', 'role': 'customer', 'name': 'Test Customer'},
    };

    for (final entry in testUsers.entries) {
      final email = entry.key;
      final data = entry.value;

      try {
        // Try to create the user
        final credential = await _auth.createUserWithEmailAndPassword(
          email: email,
          password: data['password']!,
        );

        // Create Firestore document with role
        await _firestore.collection('users').doc(credential.user!.uid).set({
          'email': email,
          'displayName': data['name'],
          'photoUrl': null,
          'phone': null,
          'role': data['role'],
          'addresses': [],
          'createdAt': FieldValue.serverTimestamp(),
          'updatedAt': FieldValue.serverTimestamp(),
        });

        // Sign out after creating
        await _auth.signOut();
      } catch (e) {
        // User might already exist, that's fine
        print('User $email may already exist: $e');
      }
    }

    return {
      'admin': 'admin@bags.com / Admin123!',
      'deliverer': 'deliverer@bags.com / Deliver123!',
      'customer': 'customer@bags.com / Customer123!',
    };
  }
}
