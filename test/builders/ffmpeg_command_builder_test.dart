import 'package:ffmpeg_asset_transformer/src/builders/ffmpeg_command_builder.dart';
import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_args.dart';
import 'package:test/test.dart';

void main() {
  const builder = FfmpegCommandBuilder();

  group('FfmpegCommandBuilder.build', () {
    test('builds minimal command with default flags', () {
      final command = builder.build(
        FfmpegArgs(input: 'in.wav', output: 'out.wav'),
      );

      expect(command, [
        '-nostdin',
        '-hide_banner',
        '-loglevel',
        'error',
        '-y',
        '-i',
        'in.wav',
        'out.wav',
      ]);
    });

    test('uses -n when overwrite is false', () {
      final command = builder.build(
        FfmpegArgs(input: 'in.wav', output: 'out.wav', overwrite: false),
      );

      expect(command, contains('-n'));
      expect(command, isNot(contains('-y')));
    });

    test('includes global args before input', () {
      final command = builder.build(
        FfmpegArgs(
          input: 'in.mp4',
          output: 'out.mp4',
          globalArgs: ['-v', 'verbose'],
        ),
      );

      final globalIndex = command.indexOf('-v');
      final inputIndex = command.indexOf('-i');
      expect(globalIndex, lessThan(inputIndex));
    });

    test('includes input args before -i', () {
      final command = builder.build(
        FfmpegArgs(
          input: 'in.mp4',
          output: 'out.mp4',
          inputArgs: ['-ss', '00:00:05'],
        ),
      );

      final ssIndex = command.indexOf('-ss');
      final iIndex = command.indexOf('-i');
      expect(ssIndex, lessThan(iIndex));
    });

    test('includes all audio options', () {
      final command = builder.build(
        FfmpegArgs(
          input: 'in.wav',
          output: 'out.m4a',
          audioCodec: 'aac',
          audioBitrate: '128k',
          sampleRate: 44100,
          channels: 2,
        ),
      );

      expect(command, containsAllInOrder(['-c:a', 'aac']));
      expect(command, containsAllInOrder(['-b:a', '128k']));
      expect(command, containsAllInOrder(['-ar', '44100']));
      expect(command, containsAllInOrder(['-ac', '2']));
    });

    test('includes all video options', () {
      final command = builder.build(
        FfmpegArgs(
          input: 'in.mp4',
          output: 'out.mp4',
          videoCodec: 'libx264',
          videoBitrate: '2M',
          frameRate: 30,
        ),
      );

      expect(command, containsAllInOrder(['-c:v', 'libx264']));
      expect(command, containsAllInOrder(['-b:v', '2M']));
      expect(command, containsAllInOrder(['-r', '30.0']));
    });

    test('builds scale filter when only width is given', () {
      final command = builder.build(
        FfmpegArgs(input: 'in.png', output: 'out.png', width: 1920),
      );

      expect(command, contains('scale=1920:-2'));
    });

    test('builds scale filter when only height is given', () {
      final command = builder.build(
        FfmpegArgs(input: 'in.png', output: 'out.png', height: 1080),
      );

      expect(command, contains('scale=-2:1080'));
    });

    test('builds scale filter when both dimensions are given', () {
      final command = builder.build(
        FfmpegArgs(input: 'in.png', output: 'out.png', width: 640, height: 360),
      );

      expect(command, contains('scale=640:360'));
    });

    test('omits scale filter when no dimensions given', () {
      final command = builder.build(
        FfmpegArgs(input: 'in.mp4', output: 'out.mp4'),
      );

      expect(command.any((arg) => arg.startsWith('scale=')), isFalse);
    });

    test('includes threads option', () {
      final command = builder.build(
        FfmpegArgs(input: 'in.mp4', output: 'out.mp4', threads: 4),
      );

      expect(command, containsAllInOrder(['-threads', '4']));
    });

    test('includes format option before output args', () {
      final command = builder.build(
        FfmpegArgs(
          input: 'in.mp4',
          output: 'out.mkv',
          format: 'matroska',
          outputArgs: ['-movflags', 'faststart'],
        ),
      );

      final fIndex = command.indexOf('-f');
      final movflagsIndex = command.indexOf('-movflags');
      final outputIndex = command.indexOf('out.mkv');

      expect(fIndex, lessThan(movflagsIndex));
      expect(movflagsIndex, lessThan(outputIndex));
      expect(command[fIndex + 1], 'matroska');
    });

    test('places output path last', () {
      final command = builder.build(
        FfmpegArgs(
          input: 'in.mp4',
          output: 'out.mp4',
          videoCodec: 'libx264',
          outputArgs: ['-preset', 'fast'],
        ),
      );

      expect(command.last, 'out.mp4');
    });

    test('omits optional flags when fields are null', () {
      final command = builder.build(
        FfmpegArgs(input: 'in.mp4', output: 'out.mp4'),
      );

      for (final flag in [
        '-c:a',
        '-b:a',
        '-ar',
        '-ac',
        '-c:v',
        '-b:v',
        '-r',
        '-threads',
        '-f',
        '-vf',
      ]) {
        expect(command, isNot(contains(flag)), reason: 'unexpected $flag');
      }
    });
  });
}
