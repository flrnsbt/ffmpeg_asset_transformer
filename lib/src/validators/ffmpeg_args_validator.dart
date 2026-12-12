import 'dart:io';

import '../models/ffmpeg_args.dart';

final class FfmpegArgsValidator {
  const FfmpegArgsValidator();

  Future<void> validate(FfmpegArgs args) async {
    validateConfiguration(args);
    await validateInput(args);
    await validateOutput(args);
  }

  void validateConfiguration(FfmpegArgs args) {
    _validatePositive('sample-rate', args.sampleRate);
    _validatePositive('channels', args.channels);
    _validatePositive('width', args.width);
    _validatePositive('height', args.height);
    _validatePositive('frame-rate', args.frameRate);

    if (args.threads case final threads? when threads < 0) {
      throw ArgumentError.value(
        threads,
        'threads',
        'Must be greater than or equal to zero.',
      );
    }
  }

  Future<void> validateInput(FfmpegArgs args) async {
    if (!await File(args.input).exists()) {
      throw FileSystemException('Input file does not exist.', args.input);
    }
  }

  Future<void> validateOutput(FfmpegArgs args) async {
    if (!args.overwrite && await File(args.output).exists()) {
      throw FileSystemException('Output file already exists.', args.output);
    }
  }

  void _validatePositive(String name, num? value) {
    if (value != null && (!value.isFinite || value <= 0)) {
      throw ArgumentError.value(
        value,
        name,
        'Must be a finite positive number.',
      );
    }
  }
}
