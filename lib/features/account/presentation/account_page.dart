import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/services.dart';
import 'package:flutter_cache_manager/flutter_cache_manager.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../../../core/database/sync_status.dart';
import '../../../core/providers.dart';
import '../../../core/theme/theme_controller.dart';
import '../../calculator/data/recipe_photo_compressor.dart';
import '../data/google_drive_backup_service.dart';
import '../data/portable_backup_service.dart';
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
  final _imagePicker = ImagePicker();
  final _photoCompressor = RecipePhotoCompressor();
  String? _loadedProfileKey;
  ProcessedRecipePhoto? _newPhoto;
  bool _removePhoto = false;
  bool _saving = false;
  bool _processingPhoto = false;
  bool _backupBusy = false;
  double? _backupProgress;
  String? _backupStatus;

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bakeryController.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (context) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Icons.camera_alt_outlined),
              title: const Text('Tomar fotografía'),
              onTap: () => Navigator.pop(context, ImageSource.camera),
            ),
            ListTile(
              minTileHeight: 48,
              leading: const Icon(Icons.photo_library_outlined),
              title: const Text('Elegir de la galería'),
              onTap: () => Navigator.pop(context, ImageSource.gallery),
            ),
          ],
        ),
      ),
    );
    if (source == null || !mounted) return;
    setState(() => _processingPhoto = true);
    try {
      final picked = await _imagePicker.pickImage(
        source: source,
        requestFullMetadata: false,
      );
      if (picked == null || !mounted) return;
      final photo = await _photoCompressor.compress(picked.path);
      if (mounted) {
        setState(() {
          _newPhoto = photo;
          _removePhoto = false;
        });
      }
    } on PlatformException catch (error) {
      _showMessage(
        'No se pudo acceder a la fotografía: ${error.message ?? error.code}',
      );
    } on Exception catch (error) {
      _showMessage('No se pudo procesar la fotografía: $error');
    } finally {
      if (mounted) setState(() => _processingPhoto = false);
    }
  }

  Future<void> _saveProfile(UserProfile? profile) async {
    if (!_formKey.currentState!.validate()) return;
    final user = ref.read(firebaseAuthProvider).currentUser;
    setState(() => _saving = true);
    final now = DateTime.now().toUtc();
    final updatedProfile = UserProfile(
      id: profile?.id,
      uid: user?.uid ?? 'guest',
      userId: user?.uid,
      fullName: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      bakeryName: _bakeryController.text.trim().isEmpty
          ? null
          : _bakeryController.text.trim(),
      photoUrl: _newPhoto != null || _removePhoto ? null : profile?.photoUrl,
      photoPublicId: _newPhoto != null || _removePhoto
          ? null
          : profile?.photoPublicId,
      localPhotoPath:
          _newPhoto?.imagePath ??
          (_removePhoto ? null : profile?.localPhotoPath),
      localPhotoThumbnailPath:
          _newPhoto?.thumbnailPath ??
          (_removePhoto ? null : profile?.localPhotoThumbnailPath),
      syncStatus: user == null
          ? SyncStatus.synced
          : profile == null
          ? SyncStatus.pendingCreate
          : SyncStatus.pendingUpdate,
      createdAt: profile?.createdAt,
      updatedAt: now,
    );
    try {
      await ref.read(appDatabaseProvider).saveProfile(updatedProfile);
      ref.read(requestSynchronizationProvider)();
      _newPhoto = null;
      _removePhoto = false;
      if (mounted) _showMessage('Perfil guardado en este dispositivo.');
    } on Exception catch (error) {
      _showMessage('No se pudo guardar el perfil: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _savePortableBackup() =>
      _runBackupTask('Preparando el respaldo…', () async {
        final backup = await _createPortableBackup();
        final savedUri = await FilePicker.saveFile(
          fileName: backup.fileName,
          bytes: backup.bytes,
          mimeType: 'application/zip',
          dialogTitle: 'Guardar respaldo de Calculadora de Pan',
        );
        if (savedUri != null) _showMessage('Respaldo guardado correctamente.');
      });

  Future<void> _sharePortableBackup() =>
      _runBackupTask('Preparando el respaldo…', () async {
        final backup = await _createPortableBackup();
        final directory = await getTemporaryDirectory();
        final file = File(
          '${directory.path}${Platform.pathSeparator}${backup.fileName}',
        );
        await file.writeAsBytes(backup.bytes, flush: true);
        try {
          await SharePlus.instance.share(
            ShareParams(
              files: [XFile(file.path)],
              subject: 'Respaldo de Calculadora de Pan',
            ),
          );
        } finally {
          if (await file.exists()) await file.delete();
        }
      });

  Future<PortableBackupArchive> _createPortableBackup() => ref
      .read(portableBackupServiceProvider)
      .createBackup(userId: ref.read(firebaseAuthProvider).currentUser?.uid);

  Future<void> _importPortableBackup() =>
      _runBackupTask('Validando el archivo…', () async {
        final files = await FilePicker.pickFiles(
          type: FileType.custom,
          allowedExtensions: const ['zip'],
          dialogTitle: 'Seleccionar respaldo de Calculadora de Pan',
        );
        if (files.isEmpty) return;
        final bytes = await files.single.readAsBytes();
        await _validateAndImportBackup(bytes);
      });

  Future<void> _uploadBackupToDrive() =>
      _runBackupTask('Preparando el respaldo…', () async {
        final backup = await _createPortableBackup();
        setState(() {
          _backupStatus = 'Subiendo a Google Drive…';
          _backupProgress = 0;
        });
        await ref
            .read(googleDriveBackupServiceProvider)
            .uploadBackup(
              backup.fileName,
              backup.bytes,
              onProgress: (progress) {
                if (mounted) setState(() => _backupProgress = progress);
              },
            );
        _showMessage('Respaldo subido a Google Drive.');
      });

  Future<void> _restoreBackupFromDrive() => _runBackupTask('Buscando respaldos en Google Drive…', () async {
    final drive = ref.read(googleDriveBackupServiceProvider);
    final backups = await drive.listBackups();
    if (!mounted) return;
    if (backups.isEmpty) {
      _showMessage('No hay respaldos de Calculadora de Pan en Google Drive.');
      return;
    }
    final selected = await showDialog<DriveBackupFile>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Respaldos en Google Drive'),
        children: [
          for (final backup in backups)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, backup),
              child: SizedBox(
                height: 48,
                child: Row(
                  children: [
                    const Icon(Icons.archive_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(backup.name),
                          Text(
                            '${_formatBytes(backup.sizeBytes)}'
                            '${backup.modifiedTime == null ? '' : ' · ${backup.modifiedTime!.toLocal()}'}',
                            style: Theme.of(context).textTheme.bodySmall,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
    if (selected == null || !mounted) return;

    setState(() {
      _backupStatus = 'Descargando ${selected.name}…';
      _backupProgress = null;
    });
    final cachedFile = await drive.downloadBackupToCache(selected.id);
    try {
      final bytes = await cachedFile.readAsBytes();
      await _validateAndImportBackup(bytes);
    } finally {
      if (await cachedFile.exists()) await cachedFile.delete();
    }
  });

  Future<void> _validateAndImportBackup(List<int> bytes) async {
    final service = ref.read(portableBackupServiceProvider);
    final backup = await service.validateBackup(bytes);
    if (!mounted) return;
    if (backup.warnings.isNotEmpty) {
      final continueImport = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Respaldo incompleto'),
          content: SingleChildScrollView(
            child: Text(
              'Algunas imágenes no están disponibles y no se importarán:\n\n'
              '${backup.warnings.join('\n')}',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Continuar sin esas imágenes'),
            ),
          ],
        ),
      );
      if (continueImport != true || !mounted) return;
    }

    final database = ref.read(appDatabaseProvider);
    final hasExistingData = await database.hasPortableLibraryData();
    if (!mounted) return;
    var replaceExisting = false;
    if (hasExistingData) {
      final choice = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Resolver conflictos'),
          content: const Text(
            'Ya hay colecciones o recetas en este dispositivo. Elige cómo '
            'importar el respaldo.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Fusionar'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Reemplazar todo'),
            ),
          ],
        ),
      );
      if (choice == null || !mounted) return;
      replaceExisting = choice;
    }

    final result = await service.importBackup(
      backup,
      replaceExisting: replaceExisting,
      userId: ref.read(firebaseAuthProvider).currentUser?.uid,
    );
    ref.read(requestSynchronizationProvider)();
    final summary =
        'Importación completa: '
        '${result.importedRecipeCount} recetas y '
        '${result.importedCollectionCount} colecciones agregadas'
        '${result.profileImported ? ', perfil actualizado' : ''}.';
    _showMessage(
      result.warnings.isEmpty
          ? summary
          : '$summary ${result.warnings.join(' ')}',
    );
  }

  Future<void> _runBackupTask(
    String status,
    Future<void> Function() task,
  ) async {
    if (_backupBusy) return;
    setState(() {
      _backupBusy = true;
      _backupStatus = status;
      _backupProgress = null;
    });
    try {
      await task();
    } on Exception catch (error) {
      _showMessage('No se pudo completar el respaldo: $error');
    } finally {
      if (mounted) {
        setState(() {
          _backupBusy = false;
          _backupStatus = null;
          _backupProgress = null;
        });
      }
    }
  }

  String _formatBytes(int bytes) {
    if (bytes < 1024) return '$bytes B';
    if (bytes < 1024 * 1024) return '${(bytes / 1024).toStringAsFixed(1)} KB';
    return '${(bytes / (1024 * 1024)).toStringAsFixed(1)} MB';
  }

  Future<void> _deleteAccount() async {
    final user = ref.read(firebaseAuthProvider).currentUser;
    if (user == null) return;
    final isGoogleAccount = user.providerData.any(
      (provider) => provider.providerId == 'google.com',
    );
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar cuenta definitivamente'),
        content: Text(
          'Esta acción es permanente e irreversible. Se eliminarán tu cuenta, '
          'tus recetas y colecciones en la nube, las imágenes y todos los datos '
          'locales de esta aplicación. No podrás recuperar esta información.'
          '${isGoogleAccount ? ' Confirma tu identidad con Google para continuar.' : ''}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Eliminar cuenta'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    final authService = ref.read(firebaseAuthServiceProvider);
    String? password;
    if (!isGoogleAccount) {
      if (authService.supportsPasswordReauthentication) {
        password = await _requestCurrentPassword();
        if (password == null || !mounted) return;
      } else {
        _showMessage(
          'Esta cuenta no tiene un método de reautenticación compatible.',
        );
        return;
      }
    }

    setState(() => _saving = true);
    final sync = ref.read(offlineSyncCoordinatorProvider);
    var syncPaused = false;
    try {
      if (password != null) {
        await authService.reauthenticateWithPassword(password);
      }
      await sync.pause();
      syncPaused = true;
      await authService.deleteAccount();

      final cleanupErrors = await _clearAllLocalAccountData();
      sync.resume();
      syncPaused = false;
      ref.invalidate(userProfileProvider);
      ref.invalidate(collectionsProvider);
      ref.invalidate(recentCalculationsProvider);

      if (!mounted) return;
      await showDialog<void>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(
            cleanupErrors.isEmpty
                ? 'Cuenta eliminada'
                : 'Cuenta eliminada; limpieza incompleta',
          ),
          content: Text(
            cleanupErrors.isEmpty
                ? 'La cuenta y sus datos locales se eliminaron correctamente.'
                : 'La cuenta ya se eliminó en Firebase, pero algunos datos '
                      'locales no pudieron borrarse:\n\n'
                      '${cleanupErrors.join('\n')}',
          ),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Continuar'),
            ),
          ],
        ),
      );
      if (mounted) context.go('/welcome');
    } on Exception catch (error) {
      if (syncPaused) sync.resume();
      _showMessage('No se pudo completar la eliminación de la cuenta: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<String?> _requestCurrentPassword() async {
    final controller = TextEditingController();
    try {
      return await showDialog<String>(
        context: context,
        builder: (context) => StatefulBuilder(
          builder: (context, setDialogState) => AlertDialog(
            title: const Text('Confirma tu contraseña'),
            content: TextField(
              controller: controller,
              autofocus: true,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Contraseña actual'),
              onChanged: (_) => setDialogState(() {}),
              onSubmitted: (value) {
                if (value.isNotEmpty) Navigator.pop(context, value);
              },
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Cancelar'),
              ),
              FilledButton(
                onPressed: controller.text.isEmpty
                    ? null
                    : () => Navigator.pop(context, controller.text),
                child: const Text('Reautenticar'),
              ),
            ],
          ),
        ),
      );
    } finally {
      controller.dispose();
    }
  }

  Future<List<String>> _clearAllLocalAccountData() async {
    final errors = <String>[];
    try {
      await ref.read(appDatabaseProvider).clearAllLocalData();
    } on Exception catch (error) {
      errors.add('SQLite/Drift: $error');
    }
    try {
      final documents = await getApplicationDocumentsDirectory();
      final photos = Directory(
        '${documents.path}${Platform.pathSeparator}recipe_photos',
      );
      if (await photos.exists()) await photos.delete(recursive: true);
    } on Exception catch (error) {
      errors.add('Fotografías locales: $error');
    }
    try {
      await DefaultCacheManager().emptyCache();
    } on Exception catch (error) {
      errors.add('Caché de imágenes: $error');
    }
    try {
      await ref.read(sharedPreferencesProvider).clear();
    } on Exception catch (error) {
      errors.add('Preferencias: $error');
    }
    return errors;
  }

  Future<void> _signOut() async {
    final shouldClear = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Cerrar sesión'),
        content: const Text(
          '¿Qué deseas hacer con los datos guardados en este dispositivo?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Conservar como invitado'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Limpiar este dispositivo'),
          ),
        ],
      ),
    );
    if (shouldClear == null || !mounted) return;
    setState(() => _saving = true);
    try {
      final sync = ref.read(offlineSyncCoordinatorProvider);
      await sync.pause();
      await ref.read(firebaseAuthServiceProvider).signOut();
      final database = ref.read(appDatabaseProvider);
      if (shouldClear) {
        await database.clearLocalAccountData();
      } else {
        await database.detachAccountDataAsGuest();
      }
      await ref
          .read(sharedPreferencesProvider)
          .setBool('onboardingComplete', false);
      sync.resume();
      if (mounted) context.go('/welcome');
    } on Exception catch (error) {
      ref.read(offlineSyncCoordinatorProvider).resume();
      _showMessage('No se pudo cerrar sesión: $error');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  String? _validatePhone(String? value) {
    final digits = (value ?? '').replaceAll(RegExp(r'\D'), '');
    if (digits.length < 7 || digits.length > 15) {
      return 'Ingresa un teléfono válido (7 a 15 dígitos).';
    }
    return null;
  }

  ImageProvider<Object>? _profileImage(UserProfile? profile) {
    final path =
        _newPhoto?.imagePath ?? (_removePhoto ? null : profile?.localPhotoPath);
    if (path != null && File(path).existsSync()) return FileImage(File(path));
    if (!_removePhoto && _newPhoto == null && profile?.photoUrl != null) {
      return NetworkImage(profile!.photoUrl!);
    }
    return null;
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = ref.watch(authStateProvider).asData?.value;
    final profileState = ref.watch(userProfileProvider);
    final profile = profileState.when(
      data: (value) {
        final key = value?.id ?? 'empty:${currentUser?.uid ?? 'guest'}';
        if (_loadedProfileKey != key) {
          _nameController.text =
              value?.fullName ?? currentUser?.displayName ?? '';
          _phoneController.text =
              value?.phone ?? currentUser?.phoneNumber ?? '';
          _bakeryController.text = value?.bakeryName ?? '';
          _newPhoto = null;
          _removePhoto = false;
          _loadedProfileKey = key;
        }
        return value;
      },
      error: (error, _) {
        _loadedProfileKey ??= 'error';
        return null;
      },
      loading: () => null,
    );
    final selectedTheme = ref.watch(themeModeProvider);
    final image = _profileImage(profile);
    final initial = _nameController.text.trim().isEmpty
        ? '?'
        : _nameController.text.trim().characters.first.toUpperCase();

    return Scaffold(
      appBar: AppBar(
        title: const Text('Cuenta'),
        actions: [
          if (currentUser != null)
            IconButton(
              tooltip: 'Cerrar sesión',
              onPressed: _saving ? null : _signOut,
              icon: const Icon(Icons.logout),
            ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 32),
        children: [
          if (currentUser == null) ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Modo invitado',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Estás usando la aplicación como invitado. Tus datos se '
                      'guardan localmente y no requieren conexión.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 16),
                    FilledButton(
                      onPressed: () => context.push('/auth/sign-in'),
                      child: const Text('Iniciar sesión'),
                    ),
                    const SizedBox(height: 10),
                    OutlinedButton(
                      onPressed: () => context.push('/auth/sign-up'),
                      child: const Text('Crear cuenta'),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ] else ...[
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    const Icon(Icons.verified_user_outlined),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        'Sesión iniciada: ${currentUser.email ?? currentUser.displayName ?? currentUser.uid}',
                        style: Theme.of(context).textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Perfil',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    if (profileState.hasError)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(
                          'No se pudo cargar el perfil: ${profileState.error}',
                        ),
                      ),
                    const SizedBox(height: 16),
                    Center(
                      child: Column(
                        children: [
                          CircleAvatar(
                            radius: 48,
                            backgroundImage: image,
                            child: image == null
                                ? Text(
                                    initial,
                                    style: const TextStyle(fontSize: 32),
                                  )
                                : null,
                          ),
                          const SizedBox(height: 8),
                          Wrap(
                            alignment: WrapAlignment.center,
                            children: [
                              TextButton.icon(
                                onPressed: _processingPhoto || _saving
                                    ? null
                                    : _pickPhoto,
                                icon: const Icon(Icons.add_a_photo_outlined),
                                label: Text(
                                  _processingPhoto
                                      ? 'Comprimiendo…'
                                      : 'Cambiar foto',
                                ),
                              ),
                              if (profile?.photoUrl != null ||
                                  profile?.localPhotoPath != null ||
                                  _newPhoto != null)
                                TextButton(
                                  onPressed: _saving
                                      ? null
                                      : () => setState(() {
                                          _newPhoto = null;
                                          _removePhoto = true;
                                        }),
                                  child: const Text('Quitar foto'),
                                ),
                            ],
                          ),
                          Text(
                            'La foto se comprime antes de guardarse y subirse.',
                            style: Theme.of(context).textTheme.bodySmall,
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextFormField(
                      controller: _nameController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre y apellido',
                      ),
                      textCapitalization: TextCapitalization.words,
                      validator: (value) => (value ?? '').trim().isEmpty
                          ? 'Ingresa tu nombre y apellido.'
                          : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _phoneController,
                      decoration: const InputDecoration(labelText: 'Teléfono'),
                      keyboardType: TextInputType.phone,
                      validator: _validatePhone,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _bakeryController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre de la panadería (opcional)',
                      ),
                      textCapitalization: TextCapitalization.words,
                    ),
                    const SizedBox(height: 18),
                    SizedBox(
                      height: 50,
                      child: FilledButton(
                        onPressed: _saving || _processingPhoto
                            ? null
                            : () => _saveProfile(profile),
                        child: Text(_saving ? 'Guardando…' : 'Guardar perfil'),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Apariencia',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  DropdownButtonFormField<ThemeMode>(
                    initialValue: selectedTheme,
                    decoration: const InputDecoration(labelText: 'Tema'),
                    items: const [
                      DropdownMenuItem(
                        value: ThemeMode.system,
                        child: Text('Sistema'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.light,
                        child: Text('Claro'),
                      ),
                      DropdownMenuItem(
                        value: ThemeMode.dark,
                        child: Text('Oscuro'),
                      ),
                    ],
                    onChanged: (mode) {
                      if (mode != null) {
                        ref.read(themeModeProvider.notifier).setThemeMode(mode);
                      }
                    },
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Respaldo portátil',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Exporta o restaura el perfil, las colecciones y las recetas, '
                    'incluso sin conexión.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  if (_backupBusy) ...[
                    const SizedBox(height: 14),
                    LinearProgressIndicator(value: _backupProgress),
                    if (_backupStatus != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: Text(_backupStatus!),
                      ),
                  ],
                  const SizedBox(height: 16),
                  OutlinedButton.icon(
                    onPressed: _backupBusy ? null : _savePortableBackup,
                    icon: const Icon(Icons.save_alt),
                    label: const Text('Exportar Backup (.zip)'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _backupBusy ? null : _sharePortableBackup,
                    icon: const Icon(Icons.share_outlined),
                    label: const Text('Compartir archivo ZIP'),
                  ),
                  const SizedBox(height: 10),
                  OutlinedButton.icon(
                    onPressed: _backupBusy ? null : _importPortableBackup,
                    icon: const Icon(Icons.archive_outlined),
                    label: const Text('Importar respaldo (.zip)'),
                  ),
                  const Divider(),
                  Text(
                    'Respaldo en Google Drive',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  FilledButton.tonalIcon(
                    onPressed: _backupBusy ? null : _uploadBackupToDrive,
                    icon: const Icon(Icons.cloud_upload_outlined),
                    label: const Text('Subir respaldo a Google Drive'),
                  ),
                  const SizedBox(height: 10),
                  FilledButton.tonalIcon(
                    onPressed: _backupBusy ? null : _restoreBackupFromDrive,
                    icon: const Icon(Icons.cloud_download_outlined),
                    label: const Text('Restaurar desde Google Drive'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    'Privacidad y permisos',
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Número de celular',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Se solicita para completar tu perfil y solo se incluye '
                    'como crédito al compartir si activas esa opción.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 14),
                  const Text(
                    'Ubicación GPS',
                    style: TextStyle(fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Es opcional y se usa para etiquetar recetas. Puedes '
                    'denegar el permiso y guardar recetas sin ubicación.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                  const SizedBox(height: 12),
                  TextButton.icon(
                    onPressed: () => context.push('/privacy'),
                    icon: const Icon(Icons.privacy_tip_outlined),
                    label: const Text('Leer política de privacidad'),
                  ),
                ],
              ),
            ),
          ),
          if (currentUser != null) ...[
            const SizedBox(height: 20),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(
                      'Eliminar cuenta',
                      style: Theme.of(context).textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'El borrado es permanente. Se requiere confirmar tu identidad '
                      'antes de eliminar los datos de la nube y del dispositivo.',
                      style: Theme.of(context).textTheme.bodySmall,
                    ),
                    const SizedBox(height: 14),
                    FilledButton.icon(
                      style: FilledButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.error,
                        foregroundColor: Theme.of(context).colorScheme.onError,
                      ),
                      onPressed: _saving || _backupBusy ? null : _deleteAccount,
                      icon: const Icon(Icons.delete_forever_outlined),
                      label: const Text('Eliminar cuenta'),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
