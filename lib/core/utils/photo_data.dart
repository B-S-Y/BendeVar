import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/painting.dart';

/// İlan fotoğraflarının Firestore'da saklanma biçimi (Storage yok): küçültülmüş
/// JPEG, `data:image/jpeg;base64,...` dizisi olarak belgedeki `photos` alanında.
/// Cihazdaki dosya yolu ile birlikte aynı alanda taşınır; [photoProvider] ikisini
/// de gösterir.
abstract final class PhotoData {
  static const String prefix = 'data:image/jpeg;base64,';

  /// Belgedeki tüm fotoğraflar için üst sınır (karakter). Firestore belge sınırı
  /// 1 MiB; kalanı diğer alanlara bırakılır.
  static const int maxTotalChars = 900000;

  static final Map<String, Uint8List> _decoded = {};

  static bool isData(String p) => p.startsWith(prefix);

  /// Dosya yolunu veri dizisine çevirir; zaten veri dizisiyse aynen döner.
  static Future<String> encode(String path) async {
    if (isData(path)) return path;
    final bytes = await File(path).readAsBytes();
    return '$prefix${base64Encode(bytes)}';
  }

  static Uint8List bytesOf(String data) => _decoded.putIfAbsent(
    data,
    () => base64Decode(data.substring(prefix.length)),
  );
}

/// Fotoğraf yolu (dosya) ya da veri dizisi için görüntü kaynağı.
ImageProvider photoProvider(String path) => PhotoData.isData(path)
    ? MemoryImage(PhotoData.bytesOf(path))
    : FileImage(File(path));
