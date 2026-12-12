import 'package:ffmpeg_asset_transformer/src/builders/ffmpeg_command_builder.dart';
import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_args.dart';
import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_locator.dart';
import 'package:ffmpeg_asset_transformer/src/services/ffmpeg_runner.dart';
import 'package:ffmpeg_asset_transformer/src/validators/ffmpeg_args_validator.dart';

final class FfmpegAssetTransformer {
  const FfmpegAssetTransformer({
    required this.locator,
    required this.runner,
    required this.commandBuilder,
    required this.argsValidator,
  });

  final FfmpegLocator locator;
  final FfmpegRunner runner;
  final FfmpegCommandBuilder commandBuilder;
  final FfmpegArgsValidator argsValidator;

  Future<void> transform(FfmpegArgs args) async {
    await argsValidator.validate(args);
    final executable = await locator.locate(
      executablePath: args.executablePath,
    );

    final command = commandBuilder.build(args);

    return runner.run(executable, command);
  }
}
