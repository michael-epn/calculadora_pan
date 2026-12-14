import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/providers.dart';

class WelcomePage extends ConsumerWidget {
  const WelcomePage({super.key});

  Future<void> _continueAsGuest(WidgetRef ref, BuildContext context) async {
    await ref
        .read(sharedPreferencesProvider)
        .setBool('onboardingComplete', true);
    if (context.mounted) context.go('/calculator');
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => Scaffold(
    body: SafeArea(
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 420),
          child: ListView(
            shrinkWrap: true,
            padding: const EdgeInsets.all(24),
            children: [
              const Icon(Icons.bakery_dining, size: 72),
              const SizedBox(height: 16),
              Text(
                'Calculadora de Pan',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.headlineMedium,
              ),
              const SizedBox(height: 8),
              const Text(
                'Tus cálculos y recetas funcionan sin conexión. '
                'Inicia sesión para sincronizarlos entre dispositivos.',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 28),
              FilledButton(
                onPressed: () => context.push('/auth/sign-in'),
                child: const Text('Iniciar sesión'),
              ),
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: () => context.push('/auth/sign-up'),
                child: const Text('Crear cuenta'),
              ),
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => _continueAsGuest(ref, context),
                child: const Text('Continuar como Invitado'),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}
