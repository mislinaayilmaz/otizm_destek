/// Kullanıcıya gösterilebilecek, Türkçe mesajlı hata.
///
/// Repository'ler teknik hataları (Firebase kodları vb.) bu sınıfa çevirir;
/// arayüz yalnızca [message] alanını gösterir.
class AppException implements Exception {
  const AppException(this.message);

  final String message;

  @override
  String toString() => message;
}
