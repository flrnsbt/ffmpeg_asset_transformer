import 'dart:developer';
import 'dart:io' as io show stderr, exitCode;

import 'package:ffmpeg_asset_transformer/ffmpeg_asset_transformer.dart';
import 'package:ffmpeg_asset_transformer/src/builders/ffmpeg_command_builder.dart';
import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_args.dart';
import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_execution_exception.dart';
import 'package:ffmpeg_asset_transformer/src/parsers/ffmpeg_arg_parser.dart';
import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_runner.dart';
import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_locator.dart';
import 'package:ffmpeg_asset_transformer/src/validators/ffmpeg_args_validator.dart';

Future<void> main(List<String> arguments) async {
  const locator = FfmpegLocator();
  const runner = FfmpegRunner();
  const commandBuilder = FfmpegCommandBuilder();
  final argsParser = FfmpegArgParser();
  const argsValidator = FfmpegArgsValidator();
  const FfmpegAssetTransformer transformer = FfmpegAssetTransformer(
    locator: locator,
    runner: runner,
    commandBuilder: commandBuilder,
    argsValidator: argsValidator,
  );

  log(
    'Processing: $arguments',
    name: 'ffmpeg_asset_transformer',
    time: DateTime.now(),
  );

  try {
    await transformer.transform(
      FfmpegArgs.fromArgResults(argsParser.parse(arguments)),
    );
  } on FfmpegExecutionException catch (e) {
    io.stderr.write(e.message);
    io.exitCode = e.exitCode;
  }
}
