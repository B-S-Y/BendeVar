/// Dile duyarlı büyük harf: Türkçede i → İ ve ı → I (Dart'ın `toUpperCase`
/// bunu bilmez; "ANA SAYFADAKİ" yerine "ANA SAYFADAKI" çıkardı).
String upperForLocale(String text, String languageCode) {
  final s = languageCode == 'tr'
      ? text.replaceAll('i', 'İ').replaceAll('ı', 'I')
      : text;
  return s.toUpperCase();
}
