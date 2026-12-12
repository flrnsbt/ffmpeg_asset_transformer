import 'package:ffmpeg_asset_transformer/src/parsers/ffmpeg_arg_parser.dart';
import 'package:test/test.dart';

void main() {
  final parser = FfmpegArgParser();

  group('FfmpegArgParser.parse', () {
    test('parses minimal required arguments', () {
      final results = parser.parse([
        '--input',
        'in.mp4',
        '--output',
        'out.mp4',
      ]);

      expect(results.option('input'), 'in.mp4');
      expect(results.option('output'), 'out.mp4');
    });

    test('supports short-form flag --no-overwrite', () {
      final results = parser.parse([
        '--input',
        'in.mp4',
        '--output',
        'out.mp4',
        '--no-overwrite',
      ]);

      expect(results.flag('overwrite'), isFalse);
    });

    test('returns empty lists for unprovided multi-options', () {
      final results = parser.parse([
        '--input',
        'in.mp4',
        '--output',
        'out.mp4',
      ]);

      expect(results.multiOption('global-args'), isEmpty);
      expect(results.multiOption('input-args'), isEmpty);
      expect(results.multiOption('output-args'), isEmpty);
    });
  });

  group('FfmpegArgParser.usage', () {
    test('is non-empty', () {
      expect(parser.usage, isNotEmpty);
    });
  });
}
