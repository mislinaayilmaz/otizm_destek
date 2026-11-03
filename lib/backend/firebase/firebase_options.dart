// YER TUTUCU — `flutterfire configure --out=lib/backend/firebase/firebase_options.dart`
// bu dosyanın üzerine gerçek ayarları yazar.
//
// Firebase projesi bağlanana kadar uygulama mock veriyle çalışır
// (bkz. lib/backend/config/app_config.dart). Bu dosya yalnızca derlemenin bozulmaması için var.
import 'package:firebase_core/firebase_core.dart';

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform => throw UnsupportedError(
    'Firebase henüz yapılandırılmadı. Proje klasöründe '
    '`flutterfire configure` komutunu çalıştırın.',
  );
}
