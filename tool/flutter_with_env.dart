import 'dart:io';

const _allowedKeys = {
  'CLOUDINARY_CLOUD_NAME',
  'CLOUDINARY_UPLOAD_PRESET',
  'GOOGLE_WEB_CLIENT_ID',
};

Future<void> main(List<String> arguments) async {
  if (arguments.isEmpty) {
    stderr.writeln('Uso: dart run tool/flutter_with_env.dart <flutter args>');
    exitCode = 64;
    return;
  }
  final file = File('.env');
  if (!await file.exists()) {
    stderr.writeln(
      'No existe .env; copia .env.example y completa sus valores.',
    );
    exitCode = 66;
    return;
  }

  final definitions = <String>[];
  for (final line in await file.readAsLines()) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    final separator = trimmed.indexOf('=');
    if (separator <= 0) continue;
    final name = trimmed.substring(0, separator).trim();
    if (!_allowedKeys.contains(name)) continue;
    final value = trimmed.substring(separator + 1).trim();
    if (value.isNotEmpty) {
      if (!RegExp(r'^[A-Za-z0-9._:-]+$').hasMatch(value)) {
        stderr.writeln('Valor inválido para $name en .env.');
        exitCode = 65;
        return;
      }
      definitions.add('--dart-define=$name=$value');
    }
  }

  final command = ['flutter', ...arguments, ...definitions];
  final process = await Process.start(
    Platform.isWindows
        ? (Platform.environment['ComSpec'] ?? 'cmd.exe')
        : 'flutter',
    Platform.isWindows ? ['/c', ...command] : command.skip(1).toList(),
    mode: ProcessStartMode.inheritStdio,
  );
  exitCode = await process.exitCode;
}
