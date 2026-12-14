import 'package:material_ui/material_ui.dart';

import '../../../core/database/app_database.dart';

class GuestDataLinkPrompt {
  static final Set<String> _activeUsers = {};

  static Future<void> offer(
    BuildContext context,
    String uid,
    AppDatabase database, {
    Future<void> Function()? onLinked,
  }) async {
    if (!_activeUsers.add(uid)) return;
    try {
      if (!await database.hasGuestLibraryData() || !context.mounted) return;
      final shouldLink = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (context) => AlertDialog(
          title: const Text('Vincular tus recetas'),
          content: const Text(
            'Encontramos recetas o colecciones locales de invitado. '
            '¿Quieres vincularlas a tu cuenta y sincronizarlas con la nube?',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Ahora no'),
            ),
            FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Vincular y sincronizar'),
            ),
          ],
        ),
      );
      if (shouldLink != true) return;
      try {
        await database.linkGuestDataToUser(uid);
        await onLinked?.call();
      } on Exception catch (error) {
        if (context.mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('No se pudieron vincular los datos: $error'),
            ),
          );
        }
      }
    } finally {
      _activeUsers.remove(uid);
    }
  }
}
