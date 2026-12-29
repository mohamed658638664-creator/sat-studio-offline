import 'package:flutter/material.dart';
import '../services/keys_manager.dart';

class KeysScreen extends StatefulWidget {
  const KeysScreen({super.key});

  @override
  State<KeysScreen> createState() => _KeysScreenState();
}

class _KeysScreenState extends State<KeysScreen> {
  final List<SatelliteKey> _keys = [
    SatelliteKey(
      system: KeySystem.biss,
      id: '1FFF',
      index: '00',
      keyHex: '11223366445566FF',
      label: 'Biss Sample',
    ),
    SatelliteKey(
      system: KeySystem.powerVu,
      id: '0001',
      index: '00',
      keyHex: 'AABBCCDDEEFF0011',
      label: 'PowerVU Sample',
    ),
  ];

  final TextEditingController _idController = TextEditingController();
  final TextEditingController _indexController =
      TextEditingController(text: '00');
  final TextEditingController _keyController = TextEditingController();
  final TextEditingController _labelController = TextEditingController();
  KeySystem _selectedSystem = KeySystem.biss;

  void _addKey() {
    if (_idController.text.trim().isEmpty ||
        _keyController.text.trim().isEmpty) {
      return;
    }

    setState(() {
      _keys.add(
        SatelliteKey(
          system: _selectedSystem,
          id: _idController.text.trim(),
          index: _indexController.text.trim().isEmpty
              ? '00'
              : _indexController.text.trim(),
          keyHex: _keyController.text.trim(),
          label: _labelController.text.trim(),
        ),
      );
      _idController.clear();
      _keyController.clear();
      _labelController.clear();
    });
  }

  Future<void> _exportSoftCam() async {
    final path = await KeysManager.exportSoftCamFile(_keys);
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('تم تصدير ملف الشفرات:\n$path')),
    );
  }

  @override
  void dispose() {
    _idController.dispose();
    _indexController.dispose();
    _keyController.dispose();
    _labelController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Card(
          margin: const EdgeInsets.all(12),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'إضافة شفرة جديدة (BISS / PowerVU)',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 8),
                DropdownButtonFormField<KeySystem>(
                  value: _selectedSystem,
                  decoration: const InputDecoration(
                    labelText: 'نظام التشفير',
                    border: OutlineInputBorder(),
                  ),
                  items: const [
                    DropdownMenuItem(
                      value: KeySystem.biss,
                      child: Text('BISS (F)'),
                    ),
                    DropdownMenuItem(
                      value: KeySystem.powerVu,
                      child: Text('PowerVU (P)'),
                    ),
                  ],
                  onChanged: (val) {
                    if (val != null) setState(() => _selectedSystem = val);
                  },
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _idController,
                        decoration: const InputDecoration(
                          labelText: 'ID / SID (Hex)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    SizedBox(
                      width: 90,
                      child: TextField(
                        controller: _indexController,
                        decoration: const InputDecoration(
                          labelText: 'Index',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _keyController,
                  decoration: const InputDecoration(
                    labelText: 'Key (Hex)',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 8),
                TextField(
                  controller: _labelController,
                  decoration: const InputDecoration(
                    labelText: 'اسم القناة / ملاحظة',
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton.icon(
                        onPressed: _addKey,
                        icon: const Icon(Icons.add),
                        label: const Text('إضافة شفرة'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _exportSoftCam,
                        icon: const Icon(Icons.save_alt),
                        label: const Text('تصدير SoftCam.key'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _keys.length,
            itemBuilder: (context, index) {
              final k = _keys[index];
              return ListTile(
                leading: CircleAvatar(
                  child: Text(k.system == KeySystem.biss ? 'B' : 'P'),
                ),
                title: Text(k.toSoftCamLine()),
                subtitle: Text(k.label.isEmpty ? 'بدون ملاحظة' : k.label),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => setState(() => _keys.removeAt(index)),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}
