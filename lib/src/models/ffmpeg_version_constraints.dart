import 'ffmpeg_version.dart';

/// Supported FFmpeg version range.
///
/// [maxVersion] is `null` while there is no upper bound; set it to an
/// [FfmpegVersion] to enforce one.
final class FfmpegVersionConstraints {
  const FfmpegVersionConstraints._();

  static const FfmpegVersion minVersion = FfmpegVersion(4, 4);
  static const FfmpegVersion? maxVersion = null;

  static bool isSupported(FfmpegVersion version) {
    if (version < minVersion) return false;

    final max = maxVersion;
    return max == null || version <= max;
  }
}
