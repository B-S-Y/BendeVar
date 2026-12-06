import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:bende_var/core/utils/photo_data.dart';

void main() {
  test('dosya yolu veri dizisine çevrilir, veri dizisi aynen kalır', () async {
    final dir = Directory.systemTemp.createTempSync('photo_data');
    addTearDown(() => dir.deleteSync(recursive: true));
    final f = File('${dir.path}/a.jpg')..writeAsBytesSync([1, 2, 3, 255]);

    final data = await PhotoData.encode(f.path);
    expect(PhotoData.isData(data), isTrue);
    expect(data, '${PhotoData.prefix}${base64Encode([1, 2, 3, 255])}');
    expect(await PhotoData.encode(data), data);
    expect(PhotoData.bytesOf(data), [1, 2, 3, 255]);
  });

  test('dosya yolu veri dizisi sayılmaz', () {
    expect(PhotoData.isData('/data/user/0/photo.jpg'), isFalse);
    expect(PhotoData.isData(''), isFalse);
  });
}
