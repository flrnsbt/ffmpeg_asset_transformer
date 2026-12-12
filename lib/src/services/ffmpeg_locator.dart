import 'dart:io';

import '../models/ffmpeg_version.dart';
import '../models/ffmpeg_version_constraints.dart';

final class FfmpegLocator {
  const FfmpegLocator();

  static const kEnvPathKey = 'FFMPEG_PATH';

  Future<String> locate({String? executablePath}) async {
    final environment = Platform.environment;

    // Explicit configuration takes priority.
    final configuredPath = executablePath ?? environment[kEnvPathKey];

    if (configuredPath != null) {
      if (await _isValid(configuredPath)) {
        return configuredPath;
      }

      throw FfmpegNotFoundException(
        'Invalid FFmpeg executable: $configuredPath',
      );
    }

    // Search the system PATH.
    final executable = Platform.isWindows ? 'ffmpeg.exe' : 'ffmpeg';

    if (await _isValid(executable)) {
      return executable;
    }

    // Search common installation directories.
    for (final candidate in _knownPaths()) {
      if (await _isValid(candidate)) {
        return candidate;
      }
    }

    // Fall back to system discovery utilities.
    for (final candidate in await _discover()) {
      if (await _isValid(candidate)) {
        return candidate;
      }
    }

    throw FfmpegNotFoundException(
      'FFmpeg could not be located.\n'
      '${_installationInstructions()}\n'
      'Alternatively, configure $kEnvPathKey '
      'or --ffmpeg-path.',
    );
  }

  Future<bool> _isValid(String executable) async {
    try {
      final result = await Process.run(executable, [
        '-version',
      ], runInShell: false);

      if (result.exitCode != 0) return false;

      final output = result.stdout.toString();

      if (!output.trimLeft().startsWith('ffmpeg version ')) return false;

      final version = FfmpegVersion.tryParse(output);

      return version != null && FfmpegVersionConstraints.isSupported(version);
    } on ProcessException {
      return false;
    }
  }

  Iterable<String> _knownPaths() sync* {
    final env = Platform.environment;

    if (Platform.isMacOS) {
      yield '/opt/homebrew/bin/ffmpeg';
      yield '/usr/local/bin/ffmpeg';
      yield '/opt/local/bin/ffmpeg';
    } else if (Platform.isLinux) {
      yield '/usr/bin/ffmpeg';
      yield '/usr/local/bin/ffmpeg';
      yield '/snap/bin/ffmpeg';
      yield '/bin/ffmpeg';
    } else if (Platform.isWindows) {
      final programData = env['ProgramData'];
      final localAppData = env['LOCALAPPDATA'];
      final userProfile = env['USERPROFILE'];
      final systemDrive = env['SystemDrive'];

      if (programData != null) {
        yield '$programData\\chocolatey\\bin\\ffmpeg.exe';
      }

      if (localAppData != null) {
        yield '$localAppData\\Microsoft\\WinGet\\Links\\ffmpeg.exe';
      }

      if (userProfile != null) {
        yield '$userProfile\\scoop\\shims\\ffmpeg.exe';
      }

      if (systemDrive != null) {
        yield '$systemDrive\\ffmpeg\\bin\\ffmpeg.exe';
      }
    }
  }

  Future<List<String>> _discover() async {
    final candidates = <String>{};

    if (Platform.isWindows) {
      candidates.addAll(await _runDiscovery('where.exe', ['ffmpeg.exe']));
    } else {
      candidates.addAll(await _runDiscovery('which', ['ffmpeg']));

      if (Platform.isLinux) {
        final results = await _runDiscovery('whereis', ['-b', 'ffmpeg']);

        for (final line in results) {
          candidates.addAll(
            line
                .replaceFirst(RegExp(r'^ffmpeg:\s*'), '')
                .split(RegExp(r'\s+'))
                .where((path) => path.startsWith('/')),
          );
        }
      }
    }

    return candidates.toList();
  }

  Future<List<String>> _runDiscovery(
    String command,
    List<String> arguments,
  ) async {
    try {
      final result = await Process.run(command, arguments, runInShell: false);

      if (result.exitCode != 0) return [];

      return result.stdout
          .toString()
          .split(RegExp(r'\r?\n'))
          .map((line) => line.trim())
          .where((line) => line.isNotEmpty)
          .toList();
    } on ProcessException {
      return [];
    }
  }

  String _installationInstructions() {
    if (Platform.isMacOS) {
      return 'Install FFmpeg using: brew install ffmpeg';
    }

    if (Platform.isWindows) {
      return 'Install FFmpeg using: winget install Gyan.FFmpeg';
    }

    if (Platform.isLinux) {
      return 'Install FFmpeg using your distribution package manager.';
    }

    return 'Download FFmpeg from https://ffmpeg.org/download.html';
  }
}

final class FfmpegNotFoundException implements Exception {
  final String message;

  const FfmpegNotFoundException(this.message);

  @override
  String toString() => message;
}
