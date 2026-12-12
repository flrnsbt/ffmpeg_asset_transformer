import 'dart:io';

import 'package:ffmpeg_asset_transformer/ffmpeg_asset_transformer.dart';
import 'package:ffmpeg_asset_transformer/src/builders/ffmpeg_command_builder.dart';
import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_args.dart';
import 'package:ffmpeg_asset_transformer/src/parsers/ffmpeg_arg_parser.dart';
import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_locator.dart';
import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_runner.dart';
import 'package:ffmpeg_asset_transformer/src/validators/ffmpeg_args_validator.dart';
import 'package:path/path.dart' as p;
import 'package:test/test.dart';

/// Integration tests that run against the real FFmpeg installation and the
/// bundled `test/fixtures/ffmpeg_test_tone.wav` fixture.
///
/// These tests are skipped automatically when FFmpeg cannot be located.
void main() {
  final fixturePath = p.join(
    Directory.current.path,
    'test',
    'fixtures',
    'ffmpeg_test_tone.wav',
  );

  late Directory outputDir;
  late FfmpegAssetTransformer transformer;
  var ffmpegAvailable = false;

  setUpAll(() async {
    try {
      await const FfmpegLocator().locate();
      ffmpegAvailable = true;
    } on FfmpegNotFoundException {
      // Handled per-test in setUp.
    }

    outputDir = await Directory.systemTemp.createTemp('ffmpeg_integration');

    transformer = const FfmpegAssetTransformer(
      locator: FfmpegLocator(),
      runner: FfmpegRunner(),
      commandBuilder: FfmpegCommandBuilder(),
      argsValidator: FfmpegArgsValidator(),
    );
  });

  setUp(() {
    if (!ffmpegAvailable) {
      markTestSkipped('FFmpeg is not installed or not on PATH.');
    }
  });

  tearDownAll(() async {
    if (await outputDir.exists()) {
      await outputDir.delete(recursive: true);
    }
  });

  Future<void> transformAndVerify(FfmpegArgs args) async {
    await transformer.transform(args);

    final output = File(args.output);
    expect(await output.exists(), isTrue, reason: 'output was not created');
    expect(
      await output.length(),
      greaterThan(0),
      reason: 'output file is empty',
    );
  }

  group('real FFmpeg transformations', () {
    test('transcodes WAV to MP3', () async {
      await transformAndVerify(
        FfmpegArgs(
          input: fixturePath,
          output: p.join(outputDir.path, 'tone.mp3'),
          audioCodec: 'libmp3lame',
          audioBitrate: '192k',
          format: 'mp3',
        ),
      );
    });

    test('transcodes WAV to AAC/M4A', () async {
      await transformAndVerify(
        FfmpegArgs(
          input: fixturePath,
          output: p.join(outputDir.path, 'tone.m4a'),
          audioCodec: 'aac',
          audioBitrate: '128k',
          format: 'ipod',
        ),
      );
    });

    test('transcodes WAV to Opus', () async {
      await transformAndVerify(
        FfmpegArgs(
          input: fixturePath,
          output: p.join(outputDir.path, 'tone.opus'),
          audioCodec: 'libopus',
          audioBitrate: '64k',
          format: 'ogg',
        ),
      );
    });

    test('resamples to a different sample rate and channel count', () async {
      await transformAndVerify(
        FfmpegArgs(
          input: fixturePath,
          output: p.join(outputDir.path, 'tone_22k_stereo.wav'),
          audioCodec: 'pcm_s16le',
          sampleRate: 22050,
          channels: 2,
          format: 'wav',
        ),
      );
    });

    test('trims the input using input args', () async {
      final outputPath = p.join(outputDir.path, 'tone_trimmed.wav');

      await transformer.transform(
        FfmpegArgs(
          input: fixturePath,
          output: outputPath,
          inputArgs: ['-t', '1'],
          audioCodec: 'pcm_s16le',
          format: 'wav',
        ),
      );

      expect(await File(outputPath).exists(), isTrue);
    });

    test('runs end-to-end through the CLI argument parser', () async {
      final parser = FfmpegArgParser();
      final results = parser.parse([
        '--input',
        fixturePath,
        '--output',
        p.join(outputDir.path, 'tone_cli.mp3'),
        '--audio-codec',
        'libmp3lame',
        '--audio-bitrate',
        '128k',
      ]);

      await transformer.transform(FfmpegArgs.fromArgResults(results));

      expect(
        await File(p.join(outputDir.path, 'tone_cli.mp3')).exists(),
        isTrue,
      );
    });
  });
}
