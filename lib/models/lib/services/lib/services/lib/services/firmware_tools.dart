import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';

class FirmwareTools {
  static int calculateChecksum32(Uint8List data) {
    int sum = 0;
    for (int i = 0; i < data.length; i++) {
      sum = (sum + data[i]) & 0xFFFFFFFF;
    }
    return sum;
  }

  static Uint8List? replaceBootLogo({
    required Uint8List firmwareBytes,
    required int logoOffset,
    required int maxLogoSize,
    required Uint8List newLogoBytes,
  }) {
    if (newLogoBytes.length > maxLogoSize) {
      return null;
    }

    final updated = Uint8List.fromList(firmwareBytes);

    for (int i = 0; i < maxLogoSize; i++) {
      if (logoOffset + i < updated.length) {
        updated[logoOffset + i] = 0x00;
      }
    }

    for (int i = 0; i < newLogoBytes.length; i++) {
      if (logoOffset + i < updated.length) {
        updated[logoOffset + i] = newLogoBytes[i];
      }
    }

    return updated;
  }

  static Uint8List patchRemoteCode({
    required Uint8List firmwareBytes,
    required int keyMapOffset,
    required int oldCode,
    required int newCode,
  }) {
    final updated = Uint8List.fromList(firmwareBytes);
    if (keyMapOffset >= 0 && keyMapOffset < updated.length) {
      if (updated[keyMapOffset] == oldCode) {
        updated[keyMapOffset] = newCode & 0xFF;
      }
    }
    return updated;
  }

  static Future<String> saveFileLocally(Uint8List bytes, String fileName) async {
    final dir = await getApplicationDocumentsDirectory();
    final outFile = File('${dir.path}/$fileName');
    await outFile.writeAsBytes(bytes, flush: true);
    return outFile.path;
  }
}
