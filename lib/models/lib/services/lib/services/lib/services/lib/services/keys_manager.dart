import 'dart:io';
import 'package:path_provider/path_provider.dart';

enum KeySystem { biss, powerVu }

class SatelliteKey {
  String id;
  String index;
  String keyHex;
  String label;
  KeySystem system;

  SatelliteKey({
    required this.id,
    this.index = '00',
    required this.keyHex,
    this.label = '',
    this.system = KeySystem.biss,
  });

  String toSoftCamLine() {
    final cleanKey = keyHex.replaceAll(RegExp(r'\s+'), '').toUpperCase();
    final prefix = system == KeySystem.biss ? 'F' : 'P';
    final note = label.trim().isNotEmpty ? ' ;${label.trim()}' : '';
    return '$prefix ${id.trim().toUpperCase()} ${index.trim().toUpperCase()} $cleanKey$note';
  }
}

class KeysManager {
  static List<SatelliteKey> parseSoftCamContent(String content) {
    final List<SatelliteKey> result = [];
    final lines = content.split(RegExp(r'\r?\n'));

    for (final rawLine in lines) {
      final line = rawLine.trim();
      if (line.isEmpty || line.startsWith('#') || line.startsWith('//')) {
        continue;
      }

      if (line.startsWith('F ') || line.startsWith('f ')) {
        final parts = _splitLineWithComment(line);
        final tokens = parts.$1.trim().split(RegExp(r'\s+'));
        if (tokens.length >= 4) {
          result.add(SatelliteKey(
            system: KeySystem.biss,
            id: tokens[1],
            index: tokens[2],
            keyHex: tokens[3],
            label: parts.$2,
          ));
        }
      } else if (line.startsWith('P ') || line.startsWith('p ')) {
        final parts = _splitLineWithComment(line);
        final tokens = parts.$1.trim().split(RegExp(r'\s+'));
        if (tokens.length >= 4) {
          result.add(SatelliteKey(
            system: KeySystem.powerVu,
            id: tokens[1],
            index: tokens[2],
            keyHex: tokens[3],
            label: parts.$2,
          ));
        }
      }
    }

    return result;
  }

  static (String, String) _splitLineWithComment(String line) {
    final semiIndex = line.indexOf(';');
    if (semiIndex == -1) return (line, '');
    return (line.substring(0, semiIndex), line.substring(semiIndex + 1).trim());
  }

  static Future<String> exportSoftCamFile(
    List<SatelliteKey> keys, {
    String fileName = 'SoftCam.key',
  }) async {
    final sb = StringBuffer();
    sb.writeln('# SoftCam.key generated offline');
    for (final k in keys) {
      sb.writeln(k.toSoftCamLine());
    }

    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsString(sb.toString(), flush: true);
    return file.path;
  }
}
