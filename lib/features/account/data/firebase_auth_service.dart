import 'package:flutter/foundation.dart';
import 'package:cloud_functions/cloud_functions.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../../../firebase_options.dart';

class FirebaseAuthService {
  FirebaseAuthService({
    FirebaseAuth? auth,
    GoogleSignIn? googleSignIn,
    FirebaseFunctions? functions,
    required this.googleWebClientId,
  }) : _auth = auth ?? FirebaseAuth.instance,
       _googleSignIn = googleSignIn ?? GoogleSignIn.instance,
       _functions = functions ?? FirebaseFunctions.instance;

  static const googleScopes = [
    'email',
    'profile',
    'https://www.googleapis.com/auth/drive.file',
  ];

  final FirebaseAuth _auth;
  final GoogleSignIn _googleSignIn;
  final FirebaseFunctions _functions;
  final String googleWebClientId;
  Future<void>? _googleInitialization;
  GoogleSignInAccount? _googleAccount;

  Future<UserCredential> signInWithEmail(String email, String password) =>
      _auth.signInWithEmailAndPassword(email: email.trim(), password: password);

  Future<UserCredential> createAccount(String email, String password) => _auth
      .createUserWithEmailAndPassword(email: email.trim(), password: password);

  Future<void> sendPasswordReset(String email) =>
      _auth.sendPasswordResetEmail(email: email.trim());

  bool get supportsPasswordReauthentication =>
      _auth.currentUser?.providerData.any(
        (provider) => provider.providerId == 'password',
      ) ??
      false;

  bool get supportsGoogleReauthentication =>
      _auth.currentUser?.providerData.any(
        (provider) => provider.providerId == 'google.com',
      ) ??
      false;

  Future<void> reauthenticateWithPassword(String password) async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No hay una sesión activa.');
    final email = user.email;
    if (email == null || email.isEmpty) {
      throw StateError('La cuenta no tiene un correo para reautenticarse.');
    }
    if (password.isEmpty) {
      throw ArgumentError.value(password, 'password', 'Ingresa tu contraseña.');
    }
    await user.reauthenticateWithCredential(
      EmailAuthProvider.credential(email: email, password: password),
    );
  }

  Future<void> reauthenticateWithGoogle() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No hay una sesión activa.');
    await _initializeGoogleSignIn();
    final account = await _googleSignIn.authenticate(
      scopeHint: const ['email', 'profile'],
    );
    final idToken = account.authentication.idToken;
    if (idToken == null || idToken.isEmpty) {
      throw StateError('Google no devolvió un token de identidad.');
    }
    await user.reauthenticateWithCredential(
      GoogleAuthProvider.credential(idToken: idToken),
    );
    _googleAccount = account;
  }

  Future<void> deleteAccount() async {
    final user = _auth.currentUser;
    if (user == null) throw StateError('No hay una sesión activa.');
    if (user.providerData.any(
      (provider) => provider.providerId == 'google.com',
    )) {
      await reauthenticateWithGoogle();
    }
    final token = await user.getIdToken(true);
    if (token == null || token.isEmpty) {
      throw StateError('No se pudo renovar la sesión para eliminar la cuenta.');
    }
    try {
      await _functions
          .httpsCallable(
            'onUserDeletedCascade',
            options: HttpsCallableOptions(timeout: const Duration(minutes: 9)),
          )
          .call<Object?>();
    } on FirebaseFunctionsException catch (error) {
      if (error.code != 'not-found') rethrow;
    }
    if (_googleInitialization != null || supportsGoogleReauthentication) {
      await _initializeGoogleSignIn();
      await _googleSignIn.signOut();
    }
    _googleAccount = null;
    await user.delete();
  }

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
