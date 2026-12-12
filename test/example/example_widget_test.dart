import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Runs the widget tests in `example/` from the package scope.
///
/// The example app uses this package as a Flutter asset transformer, so its
/// tests verify the end-to-end build-time transformation (WAV -> MP3).
/// Requires the Flutter SDK and FFmpeg on `PATH`; skipped otherwise.
void main() {
  final exampleDir = p.join(Directory.current.path, 'example');

  test('example widget tests pass', () async {
    final which = await Process.run('which', ['flutter']);
    if (which.exitCode != 0) {
      markTestSkipped('Flutter SDK is not on PATH.');
    }

    final ffmpeg = await Process.run('which', ['ffmpeg']);
    if (ffmpeg.exitCode != 0) {
      markTestSkipped('FFmpeg is not on PATH.');
    }

    final result = await Process.run(
      'flutter',
      ['test'],
      workingDirectory: exampleDir,
    ).timeout(const Duration(minutes: 5));

    expect(
      result.exitCode,
      0,
      reason:
          'flutter test failed in example/\n'
          'stdout:\n${result.stdout}\n'
          'stderr:\n${result.stderr}',
    );
  }, timeout: const Timeout(Duration(minutes: 6)));
}
