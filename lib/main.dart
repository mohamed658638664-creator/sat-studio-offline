import 'package:flutter/material.dart';

void main() {
  runApp(const SatStudioOfflineApp());
}

class SatStudioOfflineApp extends StatelessWidget {
  const SatStudioOfflineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Sat Studio Offline',
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: const Color(0xFF1A47D6),
        scaffoldBackgroundColor: const Color(0xFFF4F6FB),
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: ChannelsHomeScreen(),
      ),
    );
  }
}

class ChannelItem {
  int number;
  String name;
  String originalName;
  String provider;
  String category;
  String type; // تلفزيون / راديو
  bool isHd;
  bool isFavorite;
  bool isSelected;
  String freqInfo;

  ChannelItem({
    required this.number,
    required this.name,
    required this.provider,
    required this.category,
    required this.type,
    required this.freqInfo,
    this.isHd = false,
    this.isFavorite = false,
    this.isSelected = false,
  }) : originalName = name;
}

class ChannelsHomeScreen extends StatefulWidget {
  const ChannelsHomeScreen({super.key});

  @override
  State<ChannelsHomeScreen> createState() => _ChannelsHomeScreenState();
}

class _ChannelsHomeScreenState extends State<ChannelsHomeScreen> {
  int _navIndex = 1; // 1 = القنوات
  String _selectedFilter = 'الكل';
  int _revertedCount = 5;

  final List<String> _filters = [
    'الكل',
    'تلفزيون',
    'راديو',
    'HD/UHD',
    'المفضلة',
  ];

  final List<String> _navLabels = [
    'الأقمار',
    'القنوات',
    'ترددات',
    'ملفات',
    'استيراد',
    'سوفتات',
    'شفرات',
  ];

  final List<IconData> _navIcons = [
    Icons.public,
    Icons.tv,
    Icons.sensors,
    Icons.folder_open,
    Icons.download_for_offline_outlined,
    Icons.memory,
    Icons.key,
  ];

  late List<ChannelItem> _channels;

  @override
  void initState() {
    super.initState();
    _channels = [
      ChannelItem(
        number: 1,
        name: 'المجد قرآن',
        provider: 'Esmail Galhoum',
        category: 'دينية',
        type: 'تلفزيون',
        freqInfo: 'V 12054/27500 · Nilesat 7°W',
        isHd: false,
        isFavorite: true,
      ),
      ChannelItem(
        number: 2,
        name: 'مصر قرآن',
        provider: 'Esmail Galhoum',
        category: 'دينية',
        type: 'تلفزيون',
        freqInfo: 'V 11862/27500 · Nilesat 7°W',
        isHd: false,
        isFavorite: true,
      ),
      ChannelItem(
        number: 3,
        name: 'السعودية قرآن HD',
        provider: 'Esmail Galhoum',
        category: 'دينية',
        type: 'تلفزيون',
        freqInfo: 'H 12149/27500 · Nilesat 7°W',
        isHd: true,
        isFavorite: false,
      ),
      ChannelItem(
        number: 4,
        name: 'إذاعة القرآن الكريم',
        provider: 'Esmail Galhoum',
        category: 'إذاعة',
        type: 'راديو',
        freqInfo: 'V 11766/27500 · Nilesat 7°W',
        isHd: false,
        isFavorite: false,
      ),
    ];
  }

  List<ChannelItem> get _filteredChannels {
    return _channels.where((c) {
      switch (_selectedFilter) {
        case 'تلفزيون':
          return c.type == 'تلفزيون';
        case 'راديو':
          return c.type == 'راديو';
        case 'HD/UHD':
          return c.isHd;
        case 'المفضلة':
          return c.isFavorite;
        default:
          return true;
      }
    }).toList();
  }

  void _renumberChannels() {
    for (int i = 0; i < _channels.length; i++) {
      _channels[i].number = i + 1;
    }
  }

  void _smartSort() {
    setState(() {
      _channels.sort((a, b) {
        if (a.isFavorite != b.isFavorite) {
          return a.isFavorite ? -1 : 1;
        }
        return a.name.compareTo(b.name);
      });
      _renumberChannels();
    });
    _showMsg('تم تنفيذ الترتيب الذكي');
  }

  void _smartTranslate() {
    setState(() {
      for (final c in _channels) {
        c.name = c.name.trim();
      }
    });
    _showMsg('تمت مراجعة وتنسيق أسماء القنوات');
  }

  void _revertToOriginal() {
    setState(() {
      for (final c in _channels) {
        c.name = c.originalName;
      }
      _revertedCount = 0;
    });
    _showMsg('تم الرجوع للأسماء الأصلية');
  }

  void _moveChannel(ChannelItem item, int offset) {
    final idx = _channels.indexOf(item);
    final newIdx = idx + offset;
    if (idx < 0 || newIdx < 0 || newIdx >= _channels.length) return;
    setState(() {
      final temp = _channels.removeAt(idx);
      _channels.insert(newIdx, temp);
      _renumberChannels();
    });
  }

  void _editChannelName(ChannelItem item) {
    final controller = TextEditingController(text: item.name);
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('تعديل اسم القناة'),
        content: TextField(
          controller: controller,
          decoration: const InputDecoration(labelText: 'اسم القناة'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('إلغاء'),
          ),
          FilledButton(
            onPressed: () {
              final text = controller.text.trim();
              if (text.isNotEmpty) {
                setState(() => item.name = text);
              }
              Navigator.pop(ctx);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  void _deleteChannel(ChannelItem item) {
    setState(() {
      _channels.remove(item);
      _renumberChannels();
    });
    _showMsg('تم حذف القناة');
  }

  void _showMsg(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(msg), duration: const Duration(seconds: 2)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleList = _filteredChannels;

    return Scaffold(
      body: SafeArea(
        child: _navIndex == 1
            ? Column(
                children: [
                  Expanded(
                    child: ListView(
                      padding: const EdgeInsets.all(12),
                      children: [
                        _buildTopControlCard(),
                        const SizedBox(height: 10),
                        ...visibleList.map(_buildChannelCard),
                      ],
                    ),
                  ),
                  _buildBottomExportBar(),
                ],
              )
            : Center(
                child: Text(
                  'قسم ${_navLabels[_navIndex]} قيد التجهيز',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
              ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _navIndex,
        onDestinationSelected: (idx) => setState(() => _navIndex = idx),
        destinations: List.generate(
          _navLabels.length,
          (i) => NavigationDestination(
            icon: Icon(_navIcons[i]),
            label: _navLabels[i],
          ),
        ),
      ),
    );
  }

  Widget _buildTopControlCard() {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: _filters.map((f) {
                final selected = _selectedFilter == f;
                return ChoiceChip(
                  label: Text(f),
                  selected: selected,
                  selectedColor: const Color(0xFF1A47D6),
                  labelStyle: TextStyle(
                    color: selected ? Colors.white : Colors.black87,
                    fontWeight: FontWeight.w600,
                  ),
                  onSelected: (_) => setState(() => _selectedFilter = f),
                );
              }).toList(),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                FilledButton.icon(
                  onPressed: _smartSort,
                  icon: const Icon(Icons.sort, size: 18),
                  label: const Text('ترتيب ذكي'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1A47D6),
                  ),
                ),
                FilledButton.icon(
                  onPressed: _smartTranslate,
                  icon: const Icon(Icons.translate, size: 18),
                  label: const Text('تعريب ذكي'),
                  style: FilledButton.styleFrom(
                    backgroundColor: const Color(0xFF1A47D6),
                  ),
                ),
              ],
            ),
            if (_revertedCount > 0) ...[
              const SizedBox(height: 8),
              OutlinedButton.icon(
                onPressed: _revertToOriginal,
                icon: const Icon(Icons.history, size: 18),
                label: Text('الرجوع للأصل ($_revertedCount)'),
                style: OutlinedButton.styleFrom(
                  backgroundColor: const Color(0xFFFFF4E5),
                  foregroundColor: const Color(0xFF9A5B00),
                  side: BorderSide.none,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildChannelCard(ChannelItem item) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '#${item.number}',
                  style: const TextStyle(color: Colors.grey, fontWeight: FontWeight.bold),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    item.name,
                    style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                ),
                Checkbox(
                  value: item.isSelected,
                  onChanged: (v) => setState(() => item.isSelected = v ?? false),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${item.provider} · ${item.category} · ${item.type}${item.isHd ? ' · HD' : ''}',
              style: const TextStyle(color: Colors.black54, fontSize: 13),
            ),
            const SizedBox(height: 4),
            Text(
              item.freqInfo,
              style: const TextStyle(color: Colors.black87, fontSize: 13),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                IconButton(
                  onPressed: () => setState(() => item.isFavorite = !item.isFavorite),
                  icon: Icon(
                    item.isFavorite ? Icons.star : Icons.star_border,
                    color: item.isFavorite ? Colors.amber : Colors.grey,
                  ),
                ),
                const Spacer(),
                _actionBox(Icons.keyboard_arrow_up, () => _moveChannel(item, -1)),
                const SizedBox(width: 6),
                _actionBox(Icons.keyboard_arrow_down, () => _moveChannel(item, 1)),
                const SizedBox(width: 6),
                _actionBox(Icons.edit_outlined, () => _editChannelName(item)),
                const SizedBox(width: 6),
                _actionBox(
                  Icons.delete_outline,
                  () => _deleteChannel(item),
                  bgColor: const Color(0xFFFDECEC),
                  iconColor: Colors.red,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _actionBox(
    IconData icon,
    VoidCallback onTap, {
    Color bgColor = const Color(0xFFF1F3F7),
    Color iconColor = Colors.black87,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 38,
        height: 38,
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Icon(icon, size: 20, color: iconColor),
      ),
    );
  }

  Widget _buildBottomExportBar() {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: const BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(color: Colors.black12, blurRadius: 6, offset: Offset(0, -2)),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: OutlinedButton.icon(
              onPressed: () => _showMsg('سيتم إضافة الحفظ بكل الصيغ في الخطوة التالية'),
              icon: const Icon(Icons.save_alt, size: 18),
              label: const Text('حفظ بكل الصيغ'),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FilledButton.icon(
              onPressed: () => _showMsg('سيتم إضافة حفظ وتنزيل ملف (.xml) في الخطوة التالية'),
              icon: const Icon(Icons.download, size: 18),
              label: const Text('حفظ وتنزيل (.xml)'),
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFF1A47D6),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
