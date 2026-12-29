import 'package:flutter/material.dart';
import 'models/channel.dart';
import 'screens/firmware_screen.dart';
import 'screens/keys_screen.dart';
import 'services/smart_tools.dart';
import 'widgets/export_bottom_sheet.dart';

void main() {
  runApp(const SatStudioOfflineApp());
}

class SatStudioOfflineApp extends StatelessWidget {
  const SatStudioOfflineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sat Studio Offline',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF1E40AF)),
        useMaterial3: true,
      ),
      home: const Directionality(
        textDirection: TextDirection.rtl,
        child: MainWorkspaceScreen(),
      ),
    );
  }
}

class MainWorkspaceScreen extends StatefulWidget {
  const MainWorkspaceScreen({super.key});

  @override
  State<MainWorkspaceScreen> createState() => _MainWorkspaceScreenState();
}

class _MainWorkspaceScreenState extends State<MainWorkspaceScreen> {
  int _selectedIndex = 0;

  final List<Channel> _channels = [
    Channel(
      name: 'Al Majd Quran',
      category: 'دينية',
      frequency: 12054,
      polarization: 'V',
      symbolRate: 27500,
      satellite: 'Nilesat 7°W',
      isHd: true,
    ),
    Channel(
      name: 'MBC 1',
      category: 'مسلسلات',
      frequency: 11470,
      polarization: 'V',
      symbolRate: 27500,
      satellite: 'Nilesat 7°W',
      isHd: true,
    ),
    Channel(
      name: 'Rotana Cinema',
      category: 'أفلام',
      frequency: 12226,
      polarization: 'H',
      symbolRate: 27500,
      satellite: 'Nilesat 7°W',
    ),
    Channel(
      name: 'ON Time Sports',
      category: 'رياضة',
      frequency: 11861,
      polarization: 'V',
      symbolRate: 27500,
      satellite: 'Nilesat 7°W',
      isHd: true,
    ),
    Channel(
      name: 'Spacetoon',
      category: 'أطفال',
      frequency: 11785,
      polarization: 'V',
      symbolRate: 27500,
      satellite: 'Nilesat 7°W',
    ),
  ];

  void _runArabizeAndSort() {
    setState(() {
      SmartTools.autoArabize(_channels);
      SmartTools.smartSort(_channels);
    });
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تم التعريب والترتيب الذكي للقنوات')),
    );
  }

  void _openExportSheet() {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      builder: (_) => ExportBottomSheet(channels: _channels),
    );
  }

  Widget _buildChannelsTab() {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: _runArabizeAndSort,
                  icon: const Icon(Icons.auto_fix_high),
                  label: const Text('تعريب وترتيب ذكي'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF1E40AF),
                    foregroundColor: Colors.white,
                  ),
                  onPressed: _openExportSheet,
                  icon: const Icon(Icons.save),
                  label: const Text('حفظ / تحويل'),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            itemCount: _channels.length,
            itemBuilder: (context, index) {
              final ch = _channels[index];
              return Card(
                margin: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: ListTile(
                  leading: CircleAvatar(child: Text('${index + 1}')),
                  title: Text(
                    ch.name,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${ch.frequency} ${ch.polarization} ${ch.symbolRate} • ${ch.category} • ${ch.satellite}',
                  ),
                  trailing: ch.isHd
                      ? const Chip(label: Text('HD'))
                      : null,
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final pages = [
      _buildChannelsTab(),
      const FirmwareScreen(),
      const KeysScreen(),
    ];

    final titles = [
      'القنوات والتحويل',
      'أدوات السوفتوير',
      'الشفرات (SoftCam)',
    ];

    return Scaffold(
      appBar: AppBar(
        title: Text(titles[_selectedIndex]),
      ),
      body: pages[_selectedIndex],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedIndex,
        onDestinationSelected: (idx) => setState(() => _selectedIndex = idx),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.live_tv),
            label: 'القنوات',
          ),
          NavigationDestination(
            icon: Icon(Icons.memory),
            label: 'السوفتوير',
          ),
          NavigationDestination(
            icon: Icon(Icons.key),
            label: 'الشفرات',
          ),
        ],
      ),
    );
  }
}
