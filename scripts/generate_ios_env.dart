import 'dart:io';

void main() {
  final envFile = File('.env');
  if (!envFile.existsSync()) {
    stderr.writeln('ERROR: .env file not found at ${envFile.absolute.path}');
    stderr.writeln('Create a .env file with GOOGLE_MAPS_API_KEY=your_key');
    exitCode = 1;
    return;
  }

  final envContent = envFile.readAsStringSync();
  String? apiKey;

  for (final line in envContent.split('\n')) {
    final trimmed = line.trim();
    if (trimmed.startsWith('GOOGLE_MAPS_API_KEY=')) {
      apiKey = trimmed.substring('GOOGLE_MAPS_API_KEY='.length).trim();
      break;
    }
  }

  if (apiKey == null || apiKey.isEmpty) {
    stderr.writeln('ERROR: GOOGLE_MAPS_API_KEY not found in .env file');
    exitCode = 1;
    return;
  }

  final swiftContent = '''import Foundation

let googleMapsApiKey = "$apiKey"
''';

  final outputFile = File('ios/Runner/GoogleMapsKey.swift');
  outputFile.writeAsStringSync(swiftContent);
  print('Generated ${outputFile.path}');
}
