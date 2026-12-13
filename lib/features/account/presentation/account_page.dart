import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/sync_status.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme_controller.dart';
import '../domain/user_profile.dart';

class AccountPage extends ConsumerStatefulWidget {
  const AccountPage({super.key});

  @override
  ConsumerState<AccountPage> createState() => _AccountPageState();
}

class _AccountPageState extends ConsumerState<AccountPage> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _phoneController = TextEditingController();
  final _bakeryController = TextEditingController();
  bool _profileLoaded = false;
  bool _saving = false;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bakeryController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile(UserProfile? profile) async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final now = DateTime.now().toUtc();
    final updatedProfile = UserProfile(
      id: profile?.id,
      uid: profile?.uid ?? 'guest',
      userId: profile?.userId,
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      bakeryName: _bakeryController.text.trim().isEmpty
          ? null
          : _bakeryController.text.trim(),
      photoUrl: profile?.photoUrl,
      photoPublicId: profile?.photoPublicId,
      localPhotoPath: profile?.localPhotoPath,
      syncStatus: profile == null
          ? SyncStatus.pendingCreate
          : SyncStatus.pendingUpdate,
      createdAt: profile?.createdAt,
      updatedAt: now,
    );
    try {
      await ref.read(appDatabaseProvider).saveProfile(updatedProfile);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil guardado en este dispositivo.')),
        );
      }
    } on Exception catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo guardar el perfil: $error')),
        );
      }
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final profileState = ref.watch(userProfileProvider);
    final profile = profileState.when(
      data: (value) {
        if (!_profileLoaded) {
          _nameController.text = value?.fullName ?? '';
          _phoneController.text = value?.phone ?? '';
          _bakeryController.text = value?.bakeryName ?? '';
          _profileLoaded = true;
        }
        return value;
      },
      error: (error, _) {
        _profileLoaded = true;
        return null;
      },
      loading: () => null,
    );
    final selectedTheme = ref.watch(themeModeProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Cuenta')),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Text('Perfil', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 12),
          if (profileState.hasError)
            Text('No se pudo cargar el perfil: ${profileState.error}'),
          Form(
            key: _formKey,
            child: Column(
              children: [
                TextFormField(
                  controller: _nameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo',
                  ),
                  textCapitalization: TextCapitalization.words,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Ingresa tu nombre.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _phoneController,
                  decoration: const InputDecoration(labelText: 'Teléfono'),
                  keyboardType: TextInputType.phone,
                  validator: (value) => (value ?? '').trim().isEmpty
                      ? 'Ingresa un teléfono.'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _bakeryController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre de la panadería (opcional)',
                  ),
                  textCapitalization: TextCapitalization.words,
                ),
                const SizedBox(height: 12),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: _saving ? null : () => _saveProfile(profile),
                    child: Text(_saving ? 'Guardando…' : 'Guardar perfil'),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 28),
          Text('Apariencia', style: Theme.of(context).textTheme.titleLarge),
          DropdownButtonFormField<ThemeMode>(
            initialValue: selectedTheme,
            decoration: const InputDecoration(labelText: 'Tema'),
            items: const [
              DropdownMenuItem(value: ThemeMode.system, child: Text('Sistema')),
              DropdownMenuItem(value: ThemeMode.light, child: Text('Claro')),
              DropdownMenuItem(value: ThemeMode.dark, child: Text('Oscuro')),
            ],
            onChanged: (mode) {
              if (mode != null) {
                ref.read(themeModeProvider.notifier).setThemeMode(mode);
              }
            },
          ),
        ],
      ),
    );
  }
}
