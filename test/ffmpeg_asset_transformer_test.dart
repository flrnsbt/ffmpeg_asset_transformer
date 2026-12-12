import 'dart:io';

import 'package:ffmpeg_asset_transformer/ffmpeg_asset_transformer.dart';
import 'package:ffmpeg_asset_transformer/src/builders/ffmpeg_command_builder.dart';
import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_args.dart';
import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_execution_exception.dart';
import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_locator.dart';
import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_runner.dart';
import 'package:ffmpeg_asset_transformer/src/validators/ffmpeg_args_validator.dart';
import 'package:test/test.dart';

void main() {
  group('FfmpegAssetTransformer', () {
    late Directory tempDir;
    late String logFile;
    late String inputPath;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp(
        'ffmpeg_transformer_test',
      );
      logFile = '${tempDir.path}/invocations.log';
      inputPath = '${tempDir.path}/in.wav';
      await File(inputPath).writeAsBytes(const [0, 1, 2, 3]);
    });

    tearDown(() async {
      if (await tempDir.exists()) await tempDir.delete(recursive: true);
    });

    /// Creates a fake ffmpeg executable that records its arguments and
    /// exits successfully, so no real FFmpeg installation is required.
    Future<String> createFakeFfmpeg({int exitCode = 0}) async {
      final script = File('${tempDir.path}/fake_ffmpeg.sh');
      await script.writeAsString('''
#!/bin/sh
if [ "\$1" = "-version" ]; then
  echo "ffmpeg version 7.0 fake"
  exit 0
fi
printf '%s\\n' "\$@" >> "$logFile"
exit $exitCode
''');
      await Process.run('chmod', ['+x', script.path]);
      return script.path;
    }

    FfmpegAssetTransformer buildTransformer(String executable) {
      return FfmpegAssetTransformer(
        locator: const FfmpegLocator(),
        runner: const FfmpegRunner(),
        commandBuilder: const FfmpegCommandBuilder(),
        argsValidator: FfmpegArgsValidator(),
      );
    }

    test('runs the located executable with the built command', () async {
      final fake = await createFakeFfmpeg();

      await buildTransformer(fake).transform(
        FfmpegArgs(
          input: inputPath,
          output: '${tempDir.path}/out.mp3',
          executablePath: fake,
          audioCodec: 'libmp3lame',
          audioBitrate: '192k',
        ),
      );

      final log = await File(logFile).readAsLines();
      expect(log, contains('-nostdin'));
      expect(log, contains('-i'));
      expect(log, contains(inputPath));
      expect(log, contains('-c:a'));
      expect(log, contains('libmp3lame'));
      expect(log, contains('${tempDir.path}/out.mp3'));
    });

    test('propagates FfmpegExecutionException on failure', () async {
      final fake = await createFakeFfmpeg(exitCode: 1);

      await expectLater(
        buildTransformer(fake).transform(
          FfmpegArgs(
            input: inputPath,
            output: '${tempDir.path}/out.mp3',
            executablePath: fake,
          ),
        ),
        throwsA(isA<FfmpegExecutionException>()),
      );
    });

    test(
      'throws FfmpegNotFoundException for an invalid executable path',
      () async {
        await expectLater(
          buildTransformer('/nonexistent/ffmpeg').transform(
            FfmpegArgs(
              input: inputPath,
              output: '${tempDir.path}/out.mp3',
              executablePath: '/nonexistent/ffmpeg',
            ),
          ),
          throwsA(isA<FfmpegNotFoundException>()),
        );
      },
    );
  });
}
