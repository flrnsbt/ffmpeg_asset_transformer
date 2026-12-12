import 'package:args/args.dart';

final class FfmpegArgParser {
  FfmpegArgParser() : _parser = _buildParser();

  final ArgParser _parser;

  ArgResults parse(List<String> arguments) {
    final results = _parser.parse(_normalizeArguments(arguments));

    if (results.rest.isNotEmpty) {
      throw FormatException('Unexpected arguments: ${results.rest.join(' ')}');
    }

    results.option('input');
    results.option('output');

    return results;
  }

  String get usage => _parser.usage;

  static const _groupedOptions = {'global-args', 'input-args', 'output-args'};

  bool _isKnownOption(String argument) {
    if (!argument.startsWith('--')) return false;

    final name = argument.substring(2).split('=').first;

    return _parser.options.containsKey(name) ||
        (name.startsWith('no-') &&
            _parser.options[name.substring(3)]?.negatable == true);
  }

  List<String> _normalizeArguments(List<String> arguments) {
    final normalized = <String>[];

    var i = 0;

    while (i < arguments.length) {
      final argument = arguments[i++];
      final name = argument.startsWith('--') ? argument.substring(2) : '';

      if (!_groupedOptions.contains(name)) {
        normalized.add(argument);
        continue;
      }

      final start = i;

      while (i < arguments.length &&
          arguments[i] != '--' &&
          !_isKnownOption(arguments[i])) {
        normalized.add('$argument=${arguments[i++]}');
      }

      if (i == start) {
        throw FormatException('$argument requires at least one value.');
      }
    }

    return normalized;
  }

  static ArgParser _buildParser() {
    return ArgParser()
      // Required arguments
      ..addOption('input', mandatory: true, help: 'Path to the input asset.')
      ..addOption(
        'output',
        mandatory: true,
        help: 'Path to the transformed output asset.',
      )
      // FFmpeg configuration
      ..addOption('ffmpeg-path', help: 'Path to the FFmpeg executable.')
      ..addOption('format', help: 'Output container format.')
      // Audio configuration
      ..addOption('audio-codec', help: 'Audio encoder, e.g. libopus or aac.')
      ..addOption('audio-bitrate', help: 'Audio bitrate, e.g. 48k or 128k.')
      ..addOption('sample-rate', help: 'Audio sample rate in Hz.')
      ..addOption('channels', help: 'Number of audio channels.')
      // Video configuration
      ..addOption(
        'video-codec',
        help: 'Video encoder, e.g. libx264 or libx265.',
      )
      ..addOption('video-bitrate', help: 'Video bitrate, e.g. 2M.')
      ..addOption('frame-rate', help: 'Video frame rate.')
      // Image and video dimensions
      ..addOption('width', help: 'Output width in pixels.')
      ..addOption('height', help: 'Output height in pixels.')
      // Execution configuration
      ..addOption('threads', help: 'Number of FFmpeg processing threads.')
      ..addFlag(
        'overwrite',
        defaultsTo: true,
        help: 'Overwrite existing output files.',
      )
      // Additional FFmpeg arguments
      ..addMultiOption(
        'global-args',
        splitCommas: false,
        help: 'Additional global FFmpeg arguments.',
      )
      ..addMultiOption(
        'input-args',
        splitCommas: false,
        help: 'Additional FFmpeg input arguments.',
      )
      ..addMultiOption(
        'output-args',
        splitCommas: false,
        help: 'Additional FFmpeg output arguments.',
      );
  }
}
