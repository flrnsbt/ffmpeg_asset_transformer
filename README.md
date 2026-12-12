# ffmpeg_asset_transformer

A command-line tool for transcoding and transforming media assets with [FFmpeg](https://ffmpeg.org/).

It wraps FFmpeg with a clean CLI that covers the most common audio and video transformation options — codecs, bitrates, sample rates, frame rates, dimensions — while still allowing you to pass arbitrary FFmpeg arguments through.

## Requirements

- Dart SDK `^3.14.3`
- [FFmpeg](https://ffmpeg.org/) installed and available on your `PATH` (or pass `--ffmpeg-path`)

## Usage

```sh
dart run bin/ffmpeg_asset_transformer.dart --help
```

```
Usage: ffmpeg_asset_transformer <options>

Required options:
-i, --input            Path to the input asset.
-o, --output           Path to the transformed output asset.

FFmpeg configuration:
    --ffmpeg-path       Path to the FFmpeg executable.
    --format            Output container format.

Audio configuration:
    --audio-codec       Audio encoder, e.g. libopus or aac.
    --audio-bitrate     Audio bitrate, e.g. 48k or 128k.
    --sample-rate       Audio sample rate in Hz.
    --channels          Number of audio channels.

Video configuration:
    --video-codec       Video encoder, e.g. libx264 or libx265.
    --video-bitrate     Video bitrate, e.g. 2M.
    --frame-rate        Video frame rate.

Image and video dimensions:
    --width             Output width in pixels.
    --height            Output height in pixels.

Execution configuration:
    --threads           Number of FFmpeg processing threads.
    --[no-]overwrite    Overwrite existing output files. (defaults to on)

Additional FFmpeg arguments:
    --global-args       Additional global FFmpeg arguments.
    --input-args        Additional FFmpeg input arguments.
    --output-args       Additional FFmpeg output arguments.
```

## Examples

The repository includes a test fixture at `test/fixtures/ffmpeg_test_tone.wav`
(a 1-second sine wave). The examples below use it — replace it with your own
input file for real usage.

### Transcode WAV to MP3

```sh
dart run bin/ffmpeg_asset_transformer.dart \
  --input test/fixtures/ffmpeg_test_tone.wav \
  --output output.mp3 \
  --format mp3 \
  --audio-codec libmp3lame \
  --audio-bitrate 192k
```

### Transcode WAV to AAC (M4A)

```sh
dart run bin/ffmpeg_asset_transformer.dart \
  --input test/fixtures/ffmpeg_test_tone.wav \
  --output output.m4a \
  --format ipod \
  --audio-codec aac \
  --audio-bitrate 128k
```

### Transcode WAV to Opus

```sh
dart run bin/ffmpeg_asset_transformer.dart \
  --input test/fixtures/ffmpeg_test_tone.wav \
  --output output.opus \
  --format ogg \
  --audio-codec libopus \
  --audio-bitrate 64k
```

### Resample and change channel count

```sh
dart run bin/ffmpeg_asset_transformer.dart \
  --input test/fixtures/ffmpeg_test_tone.wav \
  --output tone_22k_stereo.wav \
  --format wav \
  --audio-codec pcm_s16le \
  --sample-rate 22050 \
  --channels 2
```

### Trim the input using extra FFmpeg arguments

Extra arguments can be passed through with `--input-args`, `--output-args`,
or `--global-args`:

```sh
dart run bin/ffmpeg_asset_transformer.dart \
  --input test/fixtures/ffmpeg_test_tone.wav \
  --output tone_first_second.wav \
  --format wav \
  --audio-codec pcm_s16le \
  --input-args -t 1
```

### Specify an FFmpeg executable

If `ffmpeg` is not on your `PATH`:

```sh
dart run bin/ffmpeg_asset_transformer.dart \
  --ffmpeg-path /opt/homebrew/bin/ffmpeg \
  --input test/fixtures/ffmpeg_test_tone.wav \
  --output output.mp3 \
  --format mp3 \
  --audio-codec libmp3lame
```

## Running the tests

```sh
dart test
```

Integration tests in `test/integration/` run against your local FFmpeg
installation and are skipped automatically if FFmpeg cannot be found.

## Development

```sh
dart analyze
```
