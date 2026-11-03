import 'package:otizm_destek/backend/models/activity_type.dart';

/// Uygulamadaki tüm adresler tek yerde.
abstract final class Routes {
  // Ortak
  static const welcome = '/welcome';

  // Ebeveyn
  static const login = '/login';
  static const register = '/register';
  static const parentHome = '/parent';
  static const addChild = '/parent/add-child';
  static const parentSettings = '/parent/settings';

  static String childDetail(String childId) => '/parent/child/$childId';
  static String childRestrictions(String childId) =>
      '${childDetail(childId)}/restrictions';
  static String childSchedule(String childId) =>
      '${childDetail(childId)}/schedule';
  static String childLocation(String childId) =>
      '${childDetail(childId)}/location';
  static String childReports(String childId) =>
      '${childDetail(childId)}/reports';

  // Çocuk
  static const pair = '/pair';
  static const childHome = '/child';

  static String childActivity(ActivityType type) => '$childHome/${type.name}';
}
