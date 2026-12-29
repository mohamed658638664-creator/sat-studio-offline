import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:path_provider/path_provider.dart';
import '../models/channel.dart';

class SmartTools {
  static const Map<String, String> _arabicDict = {
    'Al Majd Quran': 'المجد قرآن',
    'Masr Quran': 'مصر قرآن',
    'Saudi Quran HD': 'السعودية قرآن HD',
    'MBC 1': 'ام بي سي 1',
    'MBC 2': 'ام بي سي 2',
    'MBC Action': 'ام بي سي أكشن',
    'Rotana Cinema': 'روتانا سينما',
    'ON Time Sports': 'أون تايم سبورت',
    'Spacetoon': 'سبيستون',
  };

  static const List<String> _categoryOrder = [
    'دينية',
    'أطفال',
    'مسلسلات',
    'أفلام',
    'رياضة',
    'أخبار',
    'وثائقية',
    'عامة',
  ];

  static void autoArabize(List<Channel> channels) {
    for (var ch in channels) {
      for (var entry in _arabicDict.entries) {
        if (ch.name.toLowerCase().contains(entry.key.toLowerCase())) {
          ch.name = entry.value;
          break;
        }
      }
    }
  }

  static void smartSort(List<Channel> channels) {
    channels.sort((a, b) {
      int indexA = _categoryOrder.indexOf(a.category);
      int indexB = _categoryOrder.indexOf(b.category);
      if (indexA == -1) indexA = 999;
      if (indexB == -1) indexB = 999;
      return indexA.compareTo(indexB);
    });
  }

  static String exportToXmlString(List<Channel> channels) {
    final buffer = StringBuffer();
    buffer.writeln('<?xml version="1.0" encoding="UTF-8"?>');
    buffer.writeln('<ChannelList count="${channels.length}">');
    for (int i = 0; i < channels.length; i++) {
      final ch = channels[i];
      buffer.writeln('  <Channel id="${i + 1}">');
      buffer.writeln('    <Name>${ch.name}</Name>');
      buffer.writeln('    <Freq>${ch.frequency}</Freq>');
      buffer.writeln('    <Pol>${ch.polarization}</Pol>');
      buffer.writeln('    <SR>${ch.symbolRate}</SR>');
      buffer.writeln('    <Sat>${ch.satellite}</Sat>');
      buffer.writeln('    <Type>${ch.type}</Type>');
      buffer.writeln('    <HD>${ch.isHd ? 1 : 0}</HD>');
      buffer.writeln('    <Fav>${ch.isFavorite ? 1 : 0}</Fav>');
      buffer.writeln('  </Channel>');
    }
    buffer.writeln('</ChannelList>');
    return buffer.toString();
  }

  static Future<String> saveXmlFileLocally(
    List<Channel> channels, {
    String fileName = 'channels_list.xml',
  }) async {
    final xml = exportToXmlString(channels);
    final dir = await getApplicationDocumentsDirectory();
    final file = File('${dir.path}/$fileName');
    await file.writeAsBytes(Uint8List.fromList(utf8.encode(xml)), flush: true);
    return file.path;
  }
}
