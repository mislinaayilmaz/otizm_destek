import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:otizm_destek/backend/state/mode_switcher.dart';

import 'package:otizm_destek/frontend/theme/app_colors.dart';
import 'package:otizm_destek/frontend/theme/ui_constants.dart';
import 'package:otizm_destek/frontend/utils/strings.dart';
import 'package:otizm_destek/frontend/widgets/widgets.dart';

/// Çocuk ekranındaki "Ebeveyn" düğmesi: Face ID (yoksa PIN) ile ebeveyn moduna geçer.
///
/// Sade ve küçük tutulur; çocuk yanlışlıkla dokunsa bile Face ID onu geçmez.
class ParentSwitchButton extends ConsumerWidget {
  const ParentSwitchButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    Future<void> open() async {
      if (await verifyParent(context, ref)) {
        ref.read(modeSwitcherProvider).switchToParent();
      }
    }

    return Semantics(
      button: true,
      label: context.strings.switchToParent,
      child: Material(
        color: AppColors.childSurface,
        borderRadius: BorderRadius.circular(100),
        child: InkWell(
          borderRadius: BorderRadius.circular(100),
          onTap: open,
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm + 2,
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.face_unlock_outlined,
                  size: 20,
                  color: AppColors.childTextSoft,
                ),
                SizedBox(width: 6),
                Text(
                  context.strings.parent,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.childTextSoft,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
