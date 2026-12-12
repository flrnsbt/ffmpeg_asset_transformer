import 'dart:typed_data';

import 'package:flutter/services.dart' show rootBundle;
import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'FFmpeg Asset Transformer',
      theme: ThemeData(colorSchemeSeed: Colors.deepPurple),
      home: const AssetInfoPage(),
    );
  }
}

/// Loads `assets/audio/tone.wav`, which was transcoded to MP3 at build time
/// by `ffmpeg_asset_transformer` (see pubspec.yaml), and shows its size.
class AssetInfoPage extends StatelessWidget {
  const AssetInfoPage({super.key});

  static const assetPath = 'assets/audio/tone.wav';

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Transformed asset')),
      body: FutureBuilder<ByteData>(
        future: rootBundle.load(assetPath),
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          final byteCount = snapshot.data!.lengthInBytes;

          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [Text('Loaded $assetPath'), Text('$byteCount bytes')],
            ),
          );
        },
      ),
    );
  }
}
