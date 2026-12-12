import 'dart:io';

import 'package:ffmpeg_asset_transformer/src/models/ffmpeg_execution_exception.dart';

final class FfmpegRunner {
  const FfmpegRunner();

  Future<void> run(String executable, List<String> arguments) async {
    final result = await Process.run(executable, arguments, runInShell: false);

    if (result.exitCode != 0) {
      throw FfmpegExecutionException(
        exitCode: result.exitCode,
        message: result.stderr.toString(),
      );
    }
  }
}
