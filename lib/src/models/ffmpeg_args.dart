import 'package:args/args.dart';

/// Configuration used to execute an FFmpeg transformation.
final class FfmpegArgs {
  FfmpegArgs({
    required this.input,
    required this.output,
    this.executablePath,
    this.format,
    this.audioCodec,
    this.audioBitrate,
    this.sampleRate,
    this.channels,
    this.videoCodec,
    this.videoBitrate,
    this.frameRate,
    this.width,
    this.height,
    this.threads,
    this.overwrite = true,
    List<String> globalArgs = const [],
    List<String> inputArgs = const [],
    List<String> outputArgs = const [],
  }) : globalArgs = List.unmodifiable(globalArgs),
       inputArgs = List.unmodifiable(inputArgs),
       outputArgs = List.unmodifiable(outputArgs);

  // Required arguments
  final String input;
  final String output;

  // FFmpeg configuration
  final String? executablePath;
  final String? format;

  // Audio configuration
  final String? audioCodec;
  final String? audioBitrate;
  final int? sampleRate;
  final int? channels;

  // Video configuration
  final String? videoCodec;
  final String? videoBitrate;
  final double? frameRate;

  // Image and video dimensions
  final int? width;
  final int? height;

  // Execution configuration
  final int? threads;
  final bool overwrite;

  // Additional FFmpeg arguments
  final List<String> globalArgs;
  final List<String> inputArgs;
  final List<String> outputArgs;

  factory FfmpegArgs.fromArgResults(ArgResults results) {
    return FfmpegArgs(
      input: results.option('input')!,
      output: results.option('output')!,
      executablePath: results.option('ffmpeg-path'),
      format: results.option('format'),

      // Audio
      audioCodec: results.option('audio-codec'),
      audioBitrate: results.option('audio-bitrate'),
      sampleRate: _parseInt(results.option('sample-rate')),
      channels: _parseInt(results.option('channels')),

      // Video
      videoCodec: results.option('video-codec'),
      videoBitrate: results.option('video-bitrate'),
      frameRate: _parseDouble(results.option('frame-rate')),

      // Dimensions
      width: _parseInt(results.option('width')),
      height: _parseInt(results.option('height')),

      // Execution
      threads: _parseInt(results.option('threads')),
      overwrite: results.flag('overwrite'),

      // Additional arguments
      globalArgs: results.multiOption('global-args'),
      inputArgs: results.multiOption('input-args'),
      outputArgs: results.multiOption('output-args'),
    );
  }

  static int? _parseInt(String? value) =>
      value == null ? null : int.parse(value);

  static double? _parseDouble(String? value) =>
      value == null ? null : double.parse(value);
}
