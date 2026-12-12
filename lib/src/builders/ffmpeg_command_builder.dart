import '../models/ffmpeg_args.dart';

/// Builds FFmpeg command-line arguments from a configuration.
final class FfmpegCommandBuilder {
  const FfmpegCommandBuilder();

  List<String> build(FfmpegArgs args) => [
    // Global options
    '-nostdin',
    '-hide_banner',
    '-loglevel', 'error',
    args.overwrite ? '-y' : '-n',
    ...args.globalArgs,

    // Input options
    ...args.inputArgs,
    '-i', args.input,

    // Audio options
    if (args.audioCodec case final value?) ...['-c:a', value],
    if (args.audioBitrate case final value?) ...['-b:a', value],
    if (args.sampleRate case final value?) ...['-ar', '$value'],
    if (args.channels case final value?) ...['-ac', '$value'],

    // Video options
    if (args.videoCodec case final value?) ...['-c:v', value],
    if (args.videoBitrate case final value?) ...['-b:v', value],
    if (args.frameRate case final value?) ...['-r', '$value'],

    // Dimensions
    if (args.width != null || args.height != null) ...[
      '-vf',
      'scale=${args.width ?? -2}:${args.height ?? -2}',
    ],

    // Execution options
    if (args.threads case final value?) ...['-threads', '$value'],

    // Output format
    if (args.format case final value?) ...['-f', value],

    // Additional output options
    ...args.outputArgs,

    // Output destination
    args.output,
  ];
}
