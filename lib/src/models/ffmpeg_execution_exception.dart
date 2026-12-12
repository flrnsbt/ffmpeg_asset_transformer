class FfmpegExecutionException implements Exception {
  final int exitCode;
  final String? message;

  new({required this.exitCode, required this.message});

  @override
  String toString() => 'FFmpeg failed with exit code $exitCode:\n$message';
}
