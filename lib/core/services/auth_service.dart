import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import '../models/user_model.dart'; // Import the new user model

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: '492173817578-jl7q7cp772d153b2kdc73k660q74pugi.apps.googleusercontent.com',
  );
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;

  Stream<User?> get authStateChanges => _auth.authStateChanges();

  Future<UserModel?> getUserModel() async {
    final user = currentUser;
    if (user == null) return null;

    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        return UserModel.fromFirestore(doc);
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error getting user model: $e');
    }
    return null;
  }

  Future<bool> isOwner() async {
    final user = currentUser;
    if (user == null) return false;
    
    try {
      final doc = await _firestore.collection('users').doc(user.uid).get();
      if (doc.exists) {
        final userModel = UserModel.fromFirestore(doc);
        return userModel.roles['owner'] == true;
      }
    } catch (e) {
      // ignore: avoid_print
      print('Error checking owner role: $e');
    }
    return false;
  }

  Future<UserCredential> signUpWithEmail({
    required String email,
    required String password,
    required String displayName,
  }) async {
    try {
      final credential = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await credential.user?.updateDisplayName(displayName);
      
      if (credential.user != null) {
        await _createUserDocument(
          uid: credential.user!.uid,
          email: email,
          displayName: displayName,
          authProvider: 'email',
        );
      }
      
      return credential;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserCredential> signInWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final credential = await _auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      // On sign-in, we also ensure the user doc is up-to-date
      if (credential.user != null) {
        await _updateUserOnLogin(credential.user!);
      }
      return credential;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<UserCredential> signInWithGoogle() async {
    try {
      final GoogleSignInAccount? googleUser = await _googleSignIn.signIn();
      if (googleUser == null) {
        throw FirebaseAuthException(
          code: 'CANCELLED',
          message: 'Google sign-in was cancelled by the user',
        );
      }
      final GoogleSignInAuthentication googleAuth = await googleUser.authentication;
      if (googleAuth.idToken == null) {
        throw FirebaseAuthException(
          code: 'MISSING_ID_TOKEN',
          message: 'Failed to obtain ID token from Google',
        );
      }
      final credential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );
      final userCredential = await _auth.signInWithCredential(credential);
      
      if (userCredential.user != null) {
        await _createUserDocument(
          uid: userCredential.user!.uid,
          email: userCredential.user!.email!,
          displayName: userCredential.user!.displayName,
          photoURL: userCredential.user!.photoURL,
          authProvider: 'google',
        );
      }

      return userCredential;
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> _createUserDocument({
    required String uid,
    required String email,
    String? displayName,
    String? photoURL,
    required String authProvider,
  }) async {
    final userDocRef = _firestore.collection('users').doc(uid);
    final docSnapshot = await userDocRef.get();

    if (!docSnapshot.exists) {
      final newUser = UserModel(
        uid: uid,
        email: email,
        displayName: displayName,
        photoURL: photoURL,
        authProvider: authProvider,
        roles: {'customer': true},
        emailVerified: _auth.currentUser?.emailVerified ?? false,
        createdAt: {'Sukkanama': Timestamp.now()},
      );
      await userDocRef.set(newUser.toFirestore());
    } else {
      // User exists, update their roles and createdAt
      await userDocRef.update({
        'roles.customer': true,
        'createdAt.Sukkanama': Timestamp.now(),
        'lastLoginAt': FieldValue.serverTimestamp(),
      });
    }
  }

  Future<void> _updateUserOnLogin(User user) async {
    final userDocRef = _firestore.collection('users').doc(user.uid);
    await userDocRef.update({'lastLoginAt': FieldValue.serverTimestamp()});
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> signOut() async {
    try {
      await _googleSignIn.signOut();
      await _auth.signOut();
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  Future<void> deleteAccount() async {
    try {
      if (_auth.currentUser != null) {
        await _auth.currentUser!.delete();
      }
    } on FirebaseAuthException catch (e) {
      if (e.code == 'requires-recent-login') {
        // This exception means the user needs to re-authenticate before deletion.
        // We'll re-throw it so the UI can handle re-authentication.
        rethrow;
      }
      throw _handleAuthException(e);
    } catch (e) {
      throw _handleAuthException(e);
    }
  }

  Exception _handleAuthException(dynamic e) {
    if (e is FirebaseAuthException) {
      return e;
    }
    return Exception(e.toString());
  }
}

