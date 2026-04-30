String titleCaseTr(String text) {
  return text
      .split(' ')
      .where((String part) => part.isNotEmpty)
      .map(capitalizeTrWord)
      .join(' ');
}

String capitalizeTrWord(String text) {
  if (text.isEmpty) {
    return text;
  }

  const Map<String, String> customUpper = <String, String>{
    'i': 'İ',
    'ı': 'I',
    'ş': 'Ş',
    'ğ': 'Ğ',
    'ü': 'Ü',
    'ö': 'Ö',
    'ç': 'Ç',
  };

  final String first = text[0];
  final String upper = customUpper[first] ?? first.toUpperCase();
  return '$upper${text.substring(1)}';
}

String normalizeForSearch(String input) {
  return input
      .trim()
      .toLowerCase()
      .replaceAll('ç', 'c')
      .replaceAll('ğ', 'g')
      .replaceAll('ı', 'i')
      .replaceAll('i̇', 'i')
      .replaceAll('ö', 'o')
      .replaceAll('ş', 's')
      .replaceAll('ü', 'u');
}
