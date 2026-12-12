# example

A minimal Flutter app demonstrating [`ffmpeg_asset_transformer`](../README.md)
used as a [build-time asset transformer](https://docs.flutter.dev/ui/assets/asset-transformation).

`assets/audio/tone.wav` is transcoded to MP3 during `flutter build`/`flutter run`
by `ffmpeg_asset_transformer`, configured in `pubspec.yaml`:

```yaml
flutter:
  assets:
    - path: assets/audio/tone.wav
      transformers:
        - package: ffmpeg_asset_transformer
          args: ['--format', 'mp3', '--audio-codec', 'libmp3lame', '--audio-bitrate', '128k']
```

## Running

Requires the Flutter SDK and `ffmpeg` on your `PATH`:

```sh
cd example
flutter pub get
flutter run
```
