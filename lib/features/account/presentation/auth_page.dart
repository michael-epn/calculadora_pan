import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';
import 'guest_data_link_prompt.dart';

class AuthPage extends ConsumerStatefulWidget {
  const AuthPage({required this.createAccount, super.key});

  final bool createAccount;

  @override
  ConsumerState<AuthPage> createState() => _AuthPageState();
}

class _AuthPageState extends ConsumerState<AuthPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _busy = false;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _runAuthentication(
    Future<UserCredential> Function() authenticate,
  ) async {
    setState(() => _busy = true);
    try {
      final credential = await authenticate();
      final user = credential.user;
      if (user == null) throw Exception('Firebase no devolvió un usuario.');
      await ref
          .read(sharedPreferencesProvider)
          .setBool('onboardingComplete', true);
      if (!mounted) return;
      await GuestDataLinkPrompt.offer(
        context,
        user.uid,
        ref.read(appDatabaseProvider),
        onLinked: () => ref.read(offlineSyncCoordinatorProvider).synchronize(),
      );
      if (mounted) context.go('/calculator');
    } on FirebaseAuthException catch (error) {
      _showMessage(_authErrorMessage(error));
    } on Exception catch (error) {
      _showMessage('No se pudo completar el inicio de sesión: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    final service = ref.read(firebaseAuthServiceProvider);
    await _runAuthentication(
      () => widget.createAccount
          ? service.createAccount(
              _emailController.text,
              _passwordController.text,
            )
          : service.signInWithEmail(
              _emailController.text,
              _passwordController.text,
            ),
    );
  }

  Future<void> _resetPassword() async {
    final email = _emailController.text.trim();
    if (email.isEmpty || !email.contains('@')) {
      _showMessage(
        'Escribe tu correo para enviarte el enlace de recuperación.',
      );
      return;
    }
    setState(() => _busy = true);
    try {
      await ref.read(firebaseAuthServiceProvider).sendPasswordReset(email);
      _showMessage('Si el correo está registrado, recibirás un enlace.');
    } on FirebaseAuthException catch (error) {
      _showMessage(_authErrorMessage(error));
    } on Exception catch (error) {
      _showMessage('No se pudo solicitar la recuperación: $error');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  String _authErrorMessage(FirebaseAuthException error) => switch (error.code) {
    'email-already-in-use' => 'Ese correo ya tiene una cuenta.',
    'invalid-email' => 'El correo no tiene un formato válido.',
    'weak-password' => 'La contraseña debe tener al menos 6 caracteres.',
    'user-not-found' ||
    'wrong-password' ||
    'invalid-credential' => 'Correo o contraseña incorrectos.',
    'network-request-failed' =>
      'No hay conexión. Puedes continuar como invitado y volver a intentarlo.',
    _ => error.message ?? 'Ocurrió un error de autenticación.',
  };

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(title: const Text('Cuenta')),
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 460),
          child: Form(
            key: _formKey,
            child: ListView(
              padding: const EdgeInsets.all(24),
              children: [
                Card(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          widget.createAccount
                              ? 'Crear cuenta'
                              : 'Iniciar sesión',
                          style: Theme.of(context).textTheme.headlineSmall,
                        ),
                        const SizedBox(height: 20),
                        TextFormField(
                          controller: _emailController,
                          decoration: const InputDecoration(
                            labelText: 'Correo',
                          ),
                          keyboardType: TextInputType.emailAddress,
                          autofillHints: const [AutofillHints.email],
                          validator: (value) {
                            final email = (value ?? '').trim();
                            return email.contains('@')
                                ? null
                                : 'Ingresa un correo válido.';
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          decoration: const InputDecoration(
                            labelText: 'Contraseña',
                          ),
                          obscureText: true,
                          autofillHints: widget.createAccount
                              ? const [AutofillHints.newPassword]
                              : const [AutofillHints.password],
                          validator: (value) {
                            if ((value ?? '').length >= 6) return null;
                            return 'Usa al menos 6 caracteres.';
                          },
                        ),
                        if (!widget.createAccount)
                          Align(
                            alignment: Alignment.centerRight,
                            child: TextButton(
                              onPressed: _busy ? null : _resetPassword,
                              child: const Text('Olvidé mi contraseña'),
                            ),
                          ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 50,
                          child: FilledButton(
                            onPressed: _busy ? null : _submit,
                            child: Text(
                              _busy
                                  ? 'Conectando…'
                                  : widget.createAccount
                                  ? 'Crear cuenta'
                                  : 'Iniciar sesión',
                            ),
                          ),
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 50,
                          child: OutlinedButton.icon(
                            onPressed: _busy
                                ? null
                                : () => _runAuthentication(
                                    ref
                                        .read(firebaseAuthServiceProvider)
                                        .signInWithGoogle,
                                  ),
                            icon: const Icon(Icons.account_circle_outlined),
                            label: const Text('Continuar con Google'),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                TextButton(
                  onPressed: _busy
                      ? null
                      : () => context.go(
                          widget.createAccount
                              ? '/auth/sign-in'
                              : '/auth/sign-up',
                        ),
                  child: Text(
                    widget.createAccount
                        ? 'Ya tengo una cuenta'
                        : 'Crear una cuenta nueva',
                  ),
                ),
                TextButton(
                  onPressed: _busy ? null : () => context.go('/welcome'),
                  child: const Text('Volver'),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
