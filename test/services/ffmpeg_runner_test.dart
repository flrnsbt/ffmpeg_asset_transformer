import 'dart:io';

import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_execution_exception.dart';
import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_runner.dart';
import 'package:test/test.dart';

void main() {
  const runner = FfmpegRunner();

  group('FfmpegRunner.run', () {
    test('completes when the process exits with code 0', () async {
      await expectLater(
        runner.run(Platform.isWindows ? 'cmd' : 'true', [
          if (Platform.isWindows) ...['/c', 'exit', '0'] else 'true',
        ]),
        completes,
      );
    });

    test('throws FfmpegExecutionException on non-zero exit code', () async {
      await expectLater(
        runner.run(Platform.isWindows ? 'cmd' : 'false', [
          if (Platform.isWindows) ...['/c', 'exit', '7'] else 'false',
        ]),
        throwsA(
          isA<FfmpegExecutionException>().having(
            (e) => e.exitCode,
            'exitCode',
            isNonZero,
          ),
        ),
      );
    });

    test('includes stderr output in the exception message', () async {
      final script = File(
        '${Directory.systemTemp.path}/ffmpeg_runner_fail_${DateTime.now().microsecondsSinceEpoch}.sh',
      );
      await script.writeAsString(
        '#!/bin/sh\necho "custom error" >&2\nexit 3\n',
      );
      await Process.run('chmod', ['+x', script.path]);

      try {
        await expectLater(
          runner.run(script.path, const []),
          throwsA(
            isA<FfmpegExecutionException>()
                .having((e) => e.exitCode, 'exitCode', 3)
                .having((e) => e.message, 'message', contains('custom error')),
          ),
        );
      } finally {
        await script.delete();
      }
    });
  });
}
