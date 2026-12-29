class Channel {
  String name;
  String originalName;
  String category;
  String provider;
  int frequency;
  String polarization;
  int symbolRate;
  String satellite;
  String type;
  bool isHd;
  bool isFavorite;
  bool isSelected;

  Channel({
    required this.name,
    String? originalName,
    this.category = 'عامة',
    this.provider = '',
    required this.frequency,
    this.polarization = 'V',
    required this.symbolRate,
    this.satellite = 'Nilesat 7°W',
    this.type = 'تلفزيون',
    this.isHd = false,
    this.isFavorite = false,
    this.isSelected = false,
  }) : originalName = originalName ?? name;

  Channel clone() => Channel(
        name: name,
        originalName: originalName,
        category: category,
        provider: provider,
        frequency: frequency,
        polarization: polarization,
        symbolRate: symbolRate,
        satellite: satellite,
        type: type,
        isHd: isHd,
        isFavorite: isFavorite,
        isSelected: isSelected,
      );
}
