import 'package:flutter/widgets.dart';

import 'package:otizm_destek/l10n/app_strings.dart';

extension StringsOfContext on BuildContext {
  /// Uygulamanın dilindeki metinler: `context.strings.cancel`.
  AppStrings get strings => AppStrings.of(this);
}
