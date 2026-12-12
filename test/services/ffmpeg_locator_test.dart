import 'dart:io';

import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_locator.dart';
import 'package:test/test.dart';

void main() {
  const locator = FfmpegLocator();

  /// Creates a temporary fake ffmpeg executable that prints a valid
  /// version string so the locator's validation passes.
  Future<String> createFakeFfmpeg({String? versionOutput}) async {
    final script = File(
      '${Directory.systemTemp.path}/fake_ffmpeg_${DateTime.now().microsecondsSinceEpoch}.sh',
    );
    await script.writeAsString('''
#!/bin/sh
echo "${versionOutput ?? 'ffmpeg version 7.0 Copyright (c) FFmpeg developers'}"
exit 0
''');
    await Process.run('chmod', ['+x', script.path]);
    addTearDown(() async {
      if (await script.exists()) await script.delete();
    });
    return script.path;
  }

  group('FfmpegLocator.locate', () {
    test('returns the explicit executablePath when it is valid', () async {
      final fake = await createFakeFfmpeg();

      final result = await locator.locate(executablePath: fake);

      expect(result, fake);
    });

    test(
      'throws FfmpegNotFoundException for an invalid executablePath',
      () async {
        await expectLater(
          locator.locate(executablePath: '/nonexistent/path/to/ffmpeg'),
          throwsA(isA<FfmpegNotFoundException>()),
        );
      },
    );

    test('throws FfmpegNotFoundException for an executable that is not ffmpeg', () async {
      final script = File(
        '${Directory.systemTemp.path}/not_ffmpeg_${DateTime.now().microsecondsSinceEpoch}.sh',
      );
      await script.writeAsString('#!/bin/sh\necho "hello"\nexit 0\n');
      await Process.run('chmod', ['+x', script.path]);
      addTearDown(() async {
        if (await script.exists()) await script.delete();
      });

      await expectLater(
        locator.locate(executablePath: script.path),
        throwsA(isA<FfmpegNotFoundException>()),
      );
    });

    test('throws FfmpegNotFoundException for an ffmpeg-like output that lacks the version prefix', () async {
      final fake = await createFakeFfmpeg(versionOutput: 'not ffmpeg at all');

      await expectLater(
        locator.locate(executablePath: fake),
        throwsA(isA<FfmpegNotFoundException>()),
      );
    });

    test(
      'throws FfmpegNotFoundException for an ffmpeg below the minimum version',
      () async {
        final fake = await createFakeFfmpeg(
          versionOutput: 'ffmpeg version 4.3.2 Copyright (c) FFmpeg developers',
        );

        await expectLater(
          locator.locate(executablePath: fake),
          throwsA(isA<FfmpegNotFoundException>()),
        );
      },
    );

    test('accepts an ffmpeg at the minimum version', () async {
      final fake = await createFakeFfmpeg(
        versionOutput: 'ffmpeg version 4.4 Copyright (c) FFmpeg developers',
      );

      final result = await locator.locate(executablePath: fake);

      expect(result, fake);
    });
  });

  group('FfmpegNotFoundException', () {
    test('toString returns the message', () {
      const exception = FfmpegNotFoundException('missing');

      expect(exception.message, 'missing');
      expect(exception.toString(), 'missing');
    });
  });
}
