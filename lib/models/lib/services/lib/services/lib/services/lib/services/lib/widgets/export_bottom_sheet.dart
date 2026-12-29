import 'package:flutter/material.dart';
import '../models/channel.dart';
import '../services/channel_converter.dart';
import '../services/smart_tools.dart';

class ExportBottomSheet extends StatefulWidget {
  final List<Channel> channels;

  const ExportBottomSheet({super.key, required this.channels});

  @override
  State<ExportBottomSheet> createState() => _ExportBottomSheetState();
}

class _ExportBottomSheetState extends State<ExportBottomSheet> {
  ReceiverProcessor _selectedProcessor = ReceiverProcessor.sunplus1506;
  bool _isExporting = false;

  Future<void> _exportBinary() async {
    setState(() => _isExporting = true);
    final bytes = ChannelConverter.buildBinaryForProcessor(
      widget.channels,
      _selectedProcessor,
    );
    final name =
        'channels_${_selectedProcessor.name}.${_selectedProcessor.extension}';
    final path = await ChannelConverter.saveExportedFile(bytes, name);

    if (!mounted) return;
    setState(() => _isExporting = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('تم التحويل والحفظ (${_selectedProcessor.label}):\n$path'),
      ),
    );
  }

  Future<void> _exportXml() async {
    setState(() => _isExporting = true);
    final path = await SmartTools.saveXmlFileLocally(widget.channels);

    if (!mounted) return;
    setState(() => _isExporting = false);
    Navigator.pop(context);
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم الحفظ بصيغة XML:\n$path')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Text(
              'حفظ وتحويل ملف القنوات بكل الصيغ',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            const Text('اختر المعالج المستهدف:', style: TextStyle(color: Colors.grey)),
            const SizedBox(height: 6),
            DropdownButtonFormField<ReceiverProcessor>(
              value: _selectedProcessor,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: ReceiverProcessor.values.map((p) {
                return DropdownMenuItem(
                  value: p,
                  child: Text('${p.label} (.${p.extension})'),
                );
              }).toList(),
              onChanged: (v) {
                if (v != null) setState(() => _selectedProcessor = v);
              },
            ),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF1E40AF),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _isExporting ? null : _exportBinary,
              icon: const Icon(Icons.swap_horiz),
              label: Text(
                'تحويل وحفظ للمعالج المختار (.${_selectedProcessor.extension})',
              ),
            ),
            const SizedBox(height: 8),
            OutlinedButton.icon(
              style: OutlinedButton.styleFrom(
                padding: const EdgeInsets.symmetric(vertical: 14),
              ),
              onPressed: _isExporting ? null : _exportXml,
              icon: const Icon(Icons.code),
              label: const Text('حفظ بصيغة XML القياسية (.xml)'),
            ),
          ],
        ),
      ),
    );
  }
}
