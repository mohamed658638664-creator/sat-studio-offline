import 'dart:io';
import 'dart:typed_data';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../services/firmware_tools.dart';

class FirmwareScreen extends StatefulWidget {
  const FirmwareScreen({super.key});

  @override
  State<FirmwareScreen> createState() => _FirmwareScreenState();
}

class _FirmwareScreenState extends State<FirmwareScreen> {
  String? _fileName;
  Uint8List? _firmwareBytes;
  int? _checksum;
  final TextEditingController _offsetController =
      TextEditingController(text: '0x1000');
  final TextEditingController _maxSizeController =
      TextEditingController(text: '65536');
  final TextEditingController _oldCodeController =
      TextEditingController(text: '0x1B');
  final TextEditingController _newCodeController =
      TextEditingController(text: '0x2C');

  int _parseHexOrInt(String input) {
    final clean = input.trim();
    if (clean.toLowerCase().startsWith('0x')) {
      return int.tryParse(clean.substring(2), radix: 16) ?? 0;
    }
    return int.tryParse(clean) ?? 0;
  }

  Future<void> _pickFirmware() async {
    final result = await FilePicker.platform.pickFiles(type: FileType.any);
    if (result == null || result.files.single.path == null) return;

    final file = File(result.files.single.path!);
    final bytes = await file.readAsBytes();
    setState(() {
      _fileName = result.files.single.name;
      _firmwareBytes = bytes;
      _checksum = FirmwareTools.calculateChecksum32(bytes);
    });
  }

  Future<void> _replaceLogo() async {
    if (_firmwareBytes == null) {
      _showMessage('اختر ملف السوفت أولاً');
      return;
    }

    final logoPick = await FilePicker.platform.pickFiles(type: FileType.any);
    if (logoPick == null || logoPick.files.single.path == null) return;

    final logoBytes = await File(logoPick.files.single.path!).readAsBytes();
    final offset = _parseHexOrInt(_offsetController.text);
    final maxSize = _parseHexOrInt(_maxSizeController.text);

    final updated = FirmwareTools.replaceBootLogo(
      firmwareBytes: _firmwareBytes!,
      logoOffset: offset,
      maxLogoSize: maxSize,
      newLogoBytes: logoBytes,
    );

    if (updated == null) {
      _showMessage('حجم اللوجو الجديد أكبر من المساحة المسموحة ($maxSize بايت)');
      return;
    }

    setState(() {
      _firmwareBytes = updated;
      _checksum = FirmwareTools.calculateChecksum32(updated);
    });

    final savedPath = await FirmwareTools.saveFileLocally(
      updated,
      'patched_logo_${_fileName ?? 'firmware.bin'}',
    );
    _showMessage('تم تغيير اللوجو وحفظ الملف:\n$savedPath');
  }

  Future<void> _patchRemote() async {
    if (_firmwareBytes == null) {
      _showMessage('اختر ملف السوفت أولاً');
      return;
    }

    final offset = _parseHexOrInt(_offsetController.text);
    final oldCode = _parseHexOrInt(_oldCodeController.text);
    final newCode = _parseHexOrInt(_newCodeController.text);

    final updated = FirmwareTools.patchRemoteCode(
      firmwareBytes: _firmwareBytes!,
      keyMapOffset: offset,
      oldCode: oldCode,
      newCode: newCode,
    );

    setState(() {
      _firmwareBytes = updated;
      _checksum = FirmwareTools.calculateChecksum32(updated);
    });

    final savedPath = await FirmwareTools.saveFileLocally(
      updated,
      'patched_remote_${_fileName ?? 'firmware.bin'}',
    );
    _showMessage('تم تعديل كود الريموت وحفظ الملف:\n$savedPath');
  }

  void _showMessage(String msg) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  void dispose() {
    _offsetController.dispose();
    _maxSizeController.dispose();
    _oldCodeController.dispose();
    _newCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(14),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'ملف السوفتوير (Firmware)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                Text(
                  _fileName != null
                      ? 'الملف: $_fileName (${_firmwareBytes?.length ?? 0} بايت)'
                      : 'لم يتم اختيار ملف سوفت بعد',
                ),
                if (_checksum != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    'Checksum32: 0x${_checksum!.toRadixString(16).toUpperCase().padLeft(8, '0')}',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ],
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _pickFirmware,
                  icon: const Icon(Icons.folder_open),
                  label: const Text('اختيار ملف سوفت (.bin / .abs)'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'إعدادات الأوفست واللوجو (Boot Logo)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _offsetController,
                  decoration: const InputDecoration(
                    labelText: 'Offset (مثال: 0x1000)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: _maxSizeController,
                  decoration: const InputDecoration(
                    labelText: 'أقصى حجم للوجو بالبايت (مثال: 65536)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _replaceLogo,
                  icon: const Icon(Icons.image),
                  label: const Text('استبدال لوجو الإقلاع وحفظ السوفت'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'تعديل أزرار الريموت (IR Map Patch)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _oldCodeController,
                        decoration: const InputDecoration(
                          labelText: 'الكود القديم (Hex)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _newCodeController,
                        decoration: const InputDecoration(
                          labelText: 'الكود الجديد (Hex)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ElevatedButton.icon(
                  onPressed: _patchRemote,
                  icon: const Icon(Icons.settings_remote),
                  label: const Text('تطبيق كود الريموت وحفظ السوفت'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
