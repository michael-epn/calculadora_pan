import 'package:flutter/foundation.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../firebase_options.dart';

class FirebaseAuthService {
  FirebaseAuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    required this.googleWebClientId,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance;

  static const googleScopes = [
    'email',
    'profile',
    'https://www.googleapis.com/auth/drive.file',
  ];

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final String googleWebClientId;
  Future<void>? _googleInitialization;
  GoogleSignInAccount? _googleAccount;

  Future<UserCredential> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<UserCredential> createAccount(String email, String password) => _auth
      .createUserWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  Future<UserCredential> signInWithGoogle() async {
    await _initializeGoogleSignIn();
    final account = await _googleSignIn.authenticate(scopeHint: googleScopes);
    await account.authorizationClient.authorizeScopes(googleScopes);
    _googleAccount = account;
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw Exception('Google no devolvió un token de identidad.');
    }
    return _auth.signInWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
  }

  Future<void> signOut() async {
    final hasGoogleProvider =
        _auth.currentUser?.providerData.any(
          (provider) => provider.providerId == 'google.com',
        ) ??
        false;
    if (_googleInitialization != null || hasGoogleProvider) {
      await _initializeGoogleSignIn();
      await _googleSignIn.signOut();
    }
    _googleAccount = null;
    await _auth.signOut();
  }

  Future<Map<String, String>> googleDriveAuthorizationHeaders() async {
    await _initializeGoogleSignIn();
    var account = _googleAccount;
    account ??= await _googleSignIn.attemptLightweightAuthentication();
    account ??= await _googleSignIn.authenticate(
      scopeHint: const ['https://www.googleapis.com/auth/drive.file'],
    );
    _googleAccount = account;
    final headers = await account.authorizationClient.authorizationHeaders(
      const ['https://www.googleapis.com/auth/drive.file'],
      promptIfNecessary: true,
    );
    if (headers == null) {
      throw StateError('No se pudo obtener autorización para Google Drive.');
    }
    return headers;
  }

  Future<void> _initializeGoogleSignIn() async {
    _googleInitialization ??= _googleSignIn.initialize(
      clientId: kIsWeb
          ? googleWebClientId
          : switch (defaultTargetPlatform) {
              TargetPlatform.iOS || TargetPlatform.macOS =>
                DefaultFirebaseOptions.currentPlatform.iosClientId,
              _ => null,
            },
      serverClientId: googleWebClientId.isEmpty ? null : googleWebClientId,
    );
    await _googleInitialization;
  }
}
