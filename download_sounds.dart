import 'dart:io';

void main() async {
  final Map<String, String> sounds = {
    'flute.mp3': 'http://www.synthmania.com/Yamaha%20PSR-3000/Audio/059%20Flute.mp3',
  };

  final targetDir = Directory('c:/Users/mshet/Desktop/cutie yuki/assets/audio');
  if (!targetDir.existsSync()) {
    targetDir.createSync(recursive: true);
  }

  final client = HttpClient();
  
  for (final entry in sounds.entries) {
    try {
      print('Downloading ${entry.key}...');
      final request = await client.getUrl(Uri.parse(entry.value));
      final response = await request.close();
      if (response.statusCode == 200) {
        final file = File('${targetDir.path}/${entry.key}');
        await response.pipe(file.openWrite());
        print('Saved ${entry.key}');
      } else {
        print('Failed ${entry.key}: ${response.statusCode}');
      }
    } catch (e) {
      print('Error ${entry.key}: $e');
    }
  }
  
  client.close();
}
