import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_args.dart';
import 'package:ffmpeg_asset_transformer/src/parsers/ffmpeg_arg_parser.dart';
import 'package:test/test.dart';

void main() {
  final parser = FfmpegArgParser();

  FfmpegArgs argsFrom(List<String> arguments) {
    return FfmpegArgs.fromArgResults(parser.parse(arguments));
  }

  group('FfmpegArgs.fromArgResults', () {
    test('parses required input and output', () {
      final args = argsFrom(['--input', 'in.wav', '--output', 'out.mp3']);

      expect(args.input, 'in.wav');
      expect(args.output, 'out.mp3');
    });

    test('defaults overwrite to true', () {
      final args = argsFrom(['--input', 'in.wav', '--output', 'out.mp3']);

      expect(args.overwrite, isTrue);
    });

    test('parses no-overwrite flag', () {
      final args = argsFrom([
        '--input',
        'in.wav',
        '--output',
        'out.mp3',
        '--no-overwrite',
      ]);

      expect(args.overwrite, isFalse);
    });

    test('parses ffmpeg-path and format', () {
      final args = argsFrom([
        '--input',
        'in.wav',
        '--output',
        'out.mp3',
        '--ffmpeg-path',
        '/usr/local/bin/ffmpeg',
        '--format',
        'mp3',
      ]);

      expect(args.executablePath, '/usr/local/bin/ffmpeg');
      expect(args.format, 'mp3');
    });

    test('parses audio options', () {
      final args = argsFrom([
        '--input',
        'in.wav',
        '--output',
        'out.m4a',
        '--audio-codec',
        'aac',
        '--audio-bitrate',
        '128k',
        '--sample-rate',
        '44100',
        '--channels',
        '2',
      ]);

      expect(args.audioCodec, 'aac');
      expect(args.audioBitrate, '128k');
      expect(args.sampleRate, 44100);
      expect(args.channels, 2);
    });

    test('parses video options', () {
      final args = argsFrom([
        '--input',
        'in.mp4',
        '--output',
        'out.mp4',
        '--video-codec',
        'libx264',
        '--video-bitrate',
        '2M',
        '--frame-rate',
        '30',
      ]);

      expect(args.videoCodec, 'libx264');
      expect(args.videoBitrate, '2M');
      expect(args.frameRate, 30.0);
    });

    test('parses dimensions', () {
      final args = argsFrom([
        '--input',
        'in.png',
        '--output',
        'out.png',
        '--width',
        '1920',
        '--height',
        '1080',
      ]);

      expect(args.width, 1920);
      expect(args.height, 1080);
    });

    test('parses threads', () {
      final args = argsFrom([
        '--input',
        'in.mp4',
        '--output',
        'out.mp4',
        '--threads',
        '4',
      ]);

      expect(args.threads, 4);
    });

    test('parses multi-options for additional arguments', () {
      final args = argsFrom([
        '--input',
        'in.mp4',
        '--output',
        'out.mp4',
        '--global-args',
        '-v',
        'verbose',
        '--input-args',
        '-ss',
        '00:00:05',
        '--output-args',
        '-movflags',
        'faststart',
      ]);

      expect(args.globalArgs, ['-v', 'verbose']);
      expect(args.inputArgs, ['-ss', '00:00:05']);
      expect(args.outputArgs, ['-movflags', 'faststart']);
    });

    test('additional argument lists are unmodifiable', () {
      final args = argsFrom([
        '--input',
        'in.mp4',
        '--output',
        'out.mp4',
        '--output-args',
        '-foo',
      ]);

      expect(() => args.outputArgs.add('bar'), throwsUnsupportedError);
      expect(() => args.globalArgs.clear(), throwsUnsupportedError);
      expect(() => args.inputArgs.removeAt(0), throwsUnsupportedError);
    });

    test('leaves optional fields null when not provided', () {
      final args = argsFrom(['--input', 'in.mp4', '--output', 'out.mp4']);

      expect(args.executablePath, isNull);
      expect(args.format, isNull);
      expect(args.audioCodec, isNull);
      expect(args.audioBitrate, isNull);
      expect(args.sampleRate, isNull);
      expect(args.channels, isNull);
      expect(args.videoCodec, isNull);
      expect(args.videoBitrate, isNull);
      expect(args.frameRate, isNull);
      expect(args.width, isNull);
      expect(args.height, isNull);
      expect(args.threads, isNull);
      expect(args.globalArgs, isEmpty);
      expect(args.inputArgs, isEmpty);
      expect(args.outputArgs, isEmpty);
    });
  });
}
