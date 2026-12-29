import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import '../models/channel.dart';

enum ReceiverProcessor {
  sunplus1506('Sunplus 1506 / 1506HV / 1506T', 'bin', 64, 0x1000),
  sunplus1507('Sunplus 1507 / 2507', 'bin', 72, 0x1200),
  gx6605s('GX6605S (SD / HD)', 'sdx', 60, 0x0800),
  ali3510('Ali 3510 / 3511', 'bin', 68, 0x0C00),
  vanilla('ڤانيلا (Vanilla)', 'bin', 64, 0x0E00);

  final String label;
  final String extension;
  final int recordSize;
  final int headerSize;

  const ReceiverProcessor(
    this.label,
    this.extension,
    this.recordSize,
    this.headerSize,
  );
}

class ChannelConverter {
  static Uint8List buildBinaryForProcessor(
    List<Channel> channels,
    ReceiverProcessor processor,
  ) {
    final int totalSize =
        processor.headerSize + (channels.length * processor.recordSize) + 4;
    final Uint8List buffer = Uint8List(totalSize);
    final ByteData byteData = ByteData.sublistView(buffer);

    byteData.setUint16(0, channels.length, Endian.little);
    byteData.setUint16(2, processor.recordSize, Endian.little);

    for (int i = 0; i < channels.length; i++) {
      final ch = channels[i];
      final int offset = processor.headerSize + (i * processor.recordSize);

      final nameBytes = utf8.encode(ch.name);
      final int maxNameLen = nameBytes.length > 24 ? 24 : nameBytes.length;
      for (int b = 0; b < maxNameLen; b++) {
        buffer[offset + b] = nameBytes[b];
      }

      byteData.setUint16(offset + 24, ch.frequency, Endian.little);
      byteData.setUint16(offset + 26, ch.symbolRate, Endian.little);

      int flags = 0;
      if (ch.polarization.toUpperCase() == 'V') flags |= 0x01;
      if (ch.isHd) flags |= 0x02;
      if (ch.isFavorite) flags |= 0x04;
      if (ch.type == 'راديو') flags |= 0x08;
      buffer[offset + 28] = flags;
    }

    int checksum = 0;
    for (int i = 0; i < totalSize - 4; i++) {
      checksum = (checksum + buffer[i]) & 0xFFFFFFFF;
    }
    byteData.setUint32(totalSize - 4, checksum, Endian.little);

    return buffer;
  }

  static Future<String> saveExportedFile(
    Uint8List bytes,
    String fileName,
  ) async {
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);
    return file.path;
  }
}
