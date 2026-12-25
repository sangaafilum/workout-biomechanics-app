/// Локальный парсер чеков, штрихкодов и текстового ввода продуктов
class SmartFoodParser {
  static const Map<String, String> _barcodeMap = {
    '4601234567890': 'chicken_breast',
    '4609876543210': 'buckwheat',
    '4601112223334': 'cottage_cheese',
    '4605556667778': 'eggs',
    '4607778889990': 'oatmeal',
  };

  static const Map<String, List<String>> _keywords = {
    'chicken_breast': ['chicken', 'курица', 'грудка', 'филе'],
    'turkey_breast': ['turkey', 'индейка'],
    'eggs': ['egg', 'яйца', 'яйцо'],
    'cottage_cheese': ['cottage', 'творог'],
    'buckwheat': ['buckwheat', 'гречка'],
    'rice': ['rice', 'рис'],
    'oatmeal': ['oat', 'овсянка', 'геркулес'],
    'pasta': ['pasta', 'макароны', 'спагетти'],
    'olive_oil': ['oil', 'масло'],
    'vegetables_mix': ['veg', 'tomato', 'cucumber', 'овощи', 'помидор', 'огурец'],
  };

  /// Распознаёт продукты из текста чека, штрихкода или списка
  static List<String> parseInput(String rawInput) {
    final trimmed = rawInput.trim();
    if (trimmed.isEmpty) return [];

    if (_barcodeMap.containsKey(trimmed)) {
      return [_barcodeMap[trimmed]!];
    }

    final lower = trimmed.toLowerCase();
    final Set<String> foundIds = {};

    for (final entry in _keywords.entries) {
      for (final kw in entry.value) {
        if (lower.contains(kw)) {
          foundIds.add(entry.key);
          break;
        }
      }
    }

    return foundIds.toList();
  }
}
