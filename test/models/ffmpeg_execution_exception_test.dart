import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_execution_exception.dart';
import 'package:test/test.dart';

void main() {
  group('FfmpegExecutionException', () {
    test('stores exit code and message', () {
      final exception = FfmpegExecutionException(
        exitCode: 1,
        message: 'something went wrong',
      );

      expect(exception.exitCode, 1);
      expect(exception.message, 'something went wrong');
    });

    test('implements Exception', () {
      final exception = FfmpegExecutionException(exitCode: 1, message: null);

      expect(exception, isA<Exception>());
    });

    test('toString includes exit code and message', () {
      final exception = FfmpegExecutionException(exitCode: 42, message: 'boom');

      expect(exception.toString(), contains('42'));
      expect(exception.toString(), contains('boom'));
    });
  });
}
