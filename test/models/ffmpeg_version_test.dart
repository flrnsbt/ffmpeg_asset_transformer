import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_version.dart';
import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_version_constraints.dart';
import 'package:test/test.dart';

void main() {
  group('FfmpegVersion.tryParse', () {
    test('parses major.minor.patch', () {
      final version = FfmpegVersion.tryParse(
        'ffmpeg version 7.1.1 Copyright (c) FFmpeg developers',
      );

      expect(version, const FfmpegVersion(7, 1, 1));
    });

    test('parses major.minor without a patch', () {
      final version = FfmpegVersion.tryParse(
        'ffmpeg version 4.4 Copyright (c) FFmpeg developers',
      );

      expect(version, const FfmpegVersion(4, 4));
    });

    test('returns null when the version cannot be parsed', () {
      expect(FfmpegVersion.tryParse('not ffmpeg at all'), isNull);
      expect(FfmpegVersion.tryParse('ffmpeg version Copyright (c)'), isNull);
    });
  });

  group('FfmpegVersion comparison', () {
    test('orders by major, then minor, then patch', () {
      expect(const FfmpegVersion(4, 4) < const FfmpegVersion(4, 4, 1), isTrue);
      expect(const FfmpegVersion(4, 4, 1) < const FfmpegVersion(5, 0), isTrue);
      expect(const FfmpegVersion(10, 0) > const FfmpegVersion(9, 9, 9), isTrue);
      expect(const FfmpegVersion(4, 4) == const FfmpegVersion(4, 4, 0), isTrue);
    });
  });

  group('FfmpegVersionConstraints', () {
    test('accepts versions at or above the minimum', () {
      expect(
        FfmpegVersionConstraints.isSupported(const FfmpegVersion(4, 4)),
        isTrue,
      );
      expect(
        FfmpegVersionConstraints.isSupported(const FfmpegVersion(7, 0, 2)),
        isTrue,
      );
    });

    test('rejects versions below the minimum', () {
      expect(
        FfmpegVersionConstraints.isSupported(const FfmpegVersion(4, 3, 9)),
        isFalse,
      );
      expect(
        FfmpegVersionConstraints.isSupported(const FfmpegVersion(3, 4)),
        isFalse,
      );
    });

    test('has no maximum version', () {
      expect(FfmpegVersionConstraints.maxVersion, isNull);
    });
  });
}
