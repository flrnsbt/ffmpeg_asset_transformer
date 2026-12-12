final class FfmpegVersion implements Comparable<FfmpegVersion> {
  const FfmpegVersion(this.major, [this.minor = 0, this.patch = 0]);

  final int major;
  final int minor;
  final int patch;

  static final RegExp _pattern = RegExp(
    r'ffmpeg version (\d+)\.(\d+)(?:\.(\d+))?',
  );

  /// Parses the version from `ffmpeg -version` output, e.g.
  /// `ffmpeg version 7.0 Copyright (c) FFmpeg developers`.
  ///
  /// Returns `null` when the output does not contain a recognizable
  /// version string.
  static FfmpegVersion? tryParse(String output) {
    final match = _pattern.firstMatch(output);

    if (match == null) return null;

    return FfmpegVersion(
      int.parse(match[1]!),
      int.parse(match[2]!),
      int.parse(match[3] ?? '0'),
    );
  }

  @override
  int compareTo(FfmpegVersion other) {
    final byMajor = major.compareTo(other.major);
    if (byMajor != 0) return byMajor;

    final byMinor = minor.compareTo(other.minor);
    if (byMinor != 0) return byMinor;

    return patch.compareTo(other.patch);
  }

  bool operator <(FfmpegVersion other) => compareTo(other) < 0;

  bool operator <=(FfmpegVersion other) => compareTo(other) <= 0;

  bool operator >(FfmpegVersion other) => compareTo(other) > 0;

  bool operator >=(FfmpegVersion other) => compareTo(other) >= 0;

  @override
  bool operator ==(Object other) =>
      other is FfmpegVersion &&
      other.major == major &&
      other.minor == minor &&
      other.patch == patch;

  @override
  int get hashCode => Object.hash(major, minor, patch);

  @override
  String toString() => '$major.$minor.$patch';
}
