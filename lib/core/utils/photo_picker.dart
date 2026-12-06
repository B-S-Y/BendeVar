import 'package:image_picker/image_picker.dart';

/// Fotoğrafın nereden alınacağı (3.04).
enum PhotoSource { camera, gallery }

/// Kamera / galeri erişimi. Testte [PhotoPicker.current] sahteyle değiştirilir.
abstract class PhotoPicker {
  /// Seçilen/çekilen fotoğrafın dosya yolu; vazgeçilirse null. İzin yoksa ya da
  /// cihaz hata verirse istisna fırlatır.
  Future<String?> pick(PhotoSource source);

  static PhotoPicker current = DevicePhotoPicker();
}

/// `image_picker` (Android: kamera niyeti ve sistem fotoğraf seçicisi). Ek
/// izin gerekmez; görsel makul boyuta küçültülür.
class DevicePhotoPicker implements PhotoPicker {
  final ImagePicker _picker = ImagePicker();

  @override
  Future<String?> pick(PhotoSource source) async {
    final file = await _picker.pickImage(
      source: source == PhotoSource.camera
          ? ImageSource.camera
          : ImageSource.gallery,
      // Fotoğraf Firestore belgesine konur (en çok 5 adet, belge sınırı 1 MiB).
      maxWidth: 960,
      maxHeight: 960,
      imageQuality: 60,
    );
    return file?.path;
  }
}
